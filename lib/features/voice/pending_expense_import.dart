import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../domain/pending_expenses.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../assistant/assistant_providers.dart';
import '../assistant/expense_text_reader.dart';
import 'expense_queue.dart';

final expenseQueueProvider = Provider<ExpenseQueue>(
  (ref) => createExpenseQueue(),
);

/// Spesa importata dalla coda e salvata nel database.
class ImportedExpense {
  const ImportedExpense({required this.id, required this.draft});

  final int id;
  final ExpenseDraft draft;
}

/// Esito di un import: spese salvate e spese da completare (senza importo).
class ExpenseImportResult {
  const ExpenseImportResult({
    this.added = const [],
    this.incomplete = const [],
  });

  final List<ImportedExpense> added;
  final List<ExpenseDraft> incomplete;

  bool get isEmpty => added.isEmpty && incomplete.isEmpty;

  /// "2 spese aggiunte da Siri", "1 spesa da completare"…
  String get message {
    final sources = {
      for (final e in added) e.draft.source,
      for (final d in incomplete) d.source,
    };
    final from = sources.length == 1 ? ' ${sources.single.label}' : '';
    final parts = [
      if (added.isNotEmpty)
        added.length == 1
            ? l10n.oneExpenseAdded(from)
            : l10n.expensesAdded(added.length, from),
      if (incomplete.isNotEmpty)
        incomplete.length == 1
            ? l10n.oneExpenseToComplete
            : l10n.expensesToComplete(incomplete.length),
    ];
    return parts.join(', ');
  }
}

/// Trasforma una voce della coda in una spesa: se c'è solo il testo lo fa
/// interpretare all'AI collegata, altrimenti (o se l'AI non risponde) usa
/// [QuickExpenseParser]. Categoria e conto mancanti prendono i valori
/// predefiniti.
Future<ExpenseDraft> resolvePendingExpense(
  Ref ref,
  PendingExpense e, {
  required List<CategoryEntity> categories,
  required List<AccountEntity> accounts,
  DateTime? now,
}) async {
  final today = now ?? DateTime.now();
  final day = DateTime(today.year, today.month, today.day);
  final names = [
    for (final c in categories)
      if (c.type == TxType.expense) c.name,
  ];

  var amount = e.amountCents;
  var description = e.description;
  var category = e.category;
  var date = e.date;

  final text = e.text?.trim();
  if (text != null && text.isNotEmpty && amount == null) {
    ParsedExpense? read;
    if (ref.read(assistantConnectedProvider)) {
      try {
        final r = await ref
            .read(expenseTextReaderProvider)
            .read(text, categories: names, now: today);
        read = (
          amountCents: r.amountCents,
          description: r.description,
          category: r.category,
          date: r.date,
        );
      } catch (_) {
        // Senza rete o con l'AI non disponibile si usa il parser semplice.
      }
    }
    read ??= QuickExpenseParser.parse(text, categories: names, today: today);
    amount = read.amountCents;
    description ??= read.description;
    category ??= read.category;
    date ??= read.date;
  } else if (category == null && (description ?? text) != null) {
    // C'è l'importo ma non la categoria: la si deduce dalle parole.
    category = QuickExpenseParser.parse(
      description ?? text!,
      categories: names,
      today: today,
    ).category;
  }

  // Niente date future o troppo vecchie.
  if (date != null &&
      (date.isAfter(day) || date.isBefore(DateTime(day.year - 5)))) {
    date = null;
  }
  var note = description ?? '';
  if (note.length > 80) note = note.substring(0, 80).trim();

  return ExpenseDraft(
    amountCents: amount,
    note: note,
    category: pickExpenseCategory(categories, category),
    account: pickAccount(accounts, e.account),
    date: date ?? day,
    source: e.source,
  );
}

/// Importa le spese in coda. L'ultimo esito resta nello stato, così la Home
/// può mostrare l'avviso ("2 spese aggiunte da Siri") con la revisione.
class PendingExpenseImporter extends Notifier<ExpenseImportResult?> {
  /// Id delle ultime voci importate (per scartare i doppioni).
  static const importedIdsKey = 'voice_imported_ids';
  static const maxRememberedIds = 100;

  Future<ExpenseImportResult>? _running;

  @override
  ExpenseImportResult? build() => null;

  /// Importa la coda; se un import è già in corso aspetta quello.
  Future<ExpenseImportResult> run({DateTime? now}) =>
      _running ??= _run(now).whenComplete(() => _running = null);

  Future<ExpenseImportResult> _run(DateTime? now) async {
    final queue = ref.read(expenseQueueProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final seen = prefs.getStringList(importedIdsKey) ?? const <String>[];
    // Le voci con un id già importato si scartano: se Siri scrive la coda
    // proprio mentre l'app la legge, una voce potrebbe arrivare due volte.
    final items = [
      for (final e in await queue.take())
        if (e.id == null || !seen.contains(e.id)) e,
    ];
    if (items.isEmpty) {
      await queue.commit();
      return const ExpenseImportResult();
    }

    final db = ref.read(databaseProvider);
    final categories = await db.getCategories();
    final accounts = await db.getAccounts();
    final added = <ImportedExpense>[];
    final incomplete = <ExpenseDraft>[];
    for (final item in items) {
      final draft = await resolvePendingExpense(
        ref,
        item,
        categories: categories,
        accounts: accounts,
        now: now,
      );
      if (!draft.isComplete) {
        incomplete.add(draft);
        continue;
      }
      final id = await db.addTransaction(
        type: TxType.expense,
        amountCents: draft.amountCents!,
        categoryId: draft.category!.id,
        accountId: draft.account!.id,
        date: draft.date,
        note: draft.note,
      );
      added.add(ImportedExpense(id: id, draft: draft));
    }
    final ids = [
      ...seen,
      for (final e in items)
        if (e.id != null) e.id!,
    ];
    await prefs.setStringList(
      importedIdsKey,
      ids.length > maxRememberedIds
          ? ids.sublist(ids.length - maxRememberedIds)
          : ids,
    );
    await queue.commit();

    final result = ExpenseImportResult(added: added, incomplete: incomplete);
    if (ref.mounted && !result.isEmpty) state = result;
    return result;
  }

  /// Mette una spesa in coda e la importa subito.
  Future<ExpenseImportResult> addAndImport(PendingExpense expense) async {
    // Un import già partito ha preso la coda prima di questa spesa.
    await _running;
    await ref.read(expenseQueueProvider).add(expense);
    return run();
  }

  /// La spesa da proporre nel modulo per [expense] (senza salvarla).
  Future<ExpenseDraft> draftFor(PendingExpense expense) async {
    final db = ref.read(databaseProvider);
    return resolvePendingExpense(
      ref,
      expense,
      categories: await db.getCategories(),
      accounts: await db.getAccounts(),
    );
  }

  /// Elimina una spesa importata (dal riepilogo, se era sbagliata).
  Future<void> undo(int id) => ref.read(databaseProvider).deleteTransaction(id);
}

final pendingExpenseImportProvider =
    NotifierProvider<PendingExpenseImporter, ExpenseImportResult?>(
      PendingExpenseImporter.new,
    );
