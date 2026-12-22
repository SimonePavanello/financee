import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/pending_expenses.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../transactions/transaction_form_screen.dart';
import 'pending_expense_import.dart';

/// Riepilogo delle spese arrivate da Siri, dall'assistente Google o da un
/// collegamento: si possono correggere, eliminare o completare.
Future<void> showImportedExpensesSheet(
  BuildContext context,
  ExpenseImportResult result,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => ImportedExpensesSheet(result: result),
);

class ImportedExpensesSheet extends ConsumerStatefulWidget {
  const ImportedExpensesSheet({super.key, required this.result});

  final ExpenseImportResult result;

  @override
  ConsumerState<ImportedExpensesSheet> createState() =>
      _ImportedExpensesSheetState();
}

class _ImportedExpensesSheetState extends ConsumerState<ImportedExpensesSheet> {
  final _removed = <int>{};
  final _completed = <ExpenseDraft>{};

  Future<void> _edit(ImportedExpense e) async {
    final tx = await ref
        .read(databaseProvider)
        .getTransactionWithCategory(e.id);
    if (!mounted) return;
    if (tx == null) {
      setState(() => _removed.add(e.id));
      return;
    }
    await openTransactionForm(context, existing: tx);
  }

  Future<void> _remove(ImportedExpense e) async {
    await ref.read(pendingExpenseImportProvider.notifier).undo(e.id);
    if (mounted) setState(() => _removed.add(e.id));
  }

  Future<void> _complete(ExpenseDraft d) async {
    final saved = await openTransactionForm(context, draft: d);
    if (saved == true && mounted) setState(() => _completed.add(d));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final result = widget.result;

    Widget tile(ExpenseDraft d, {required Widget trailing, bool done = false}) {
      final title = d.note.isEmpty ? (d.category?.name ?? l10n.expenseKind) : d.note;
      final details = [
        if (d.note.isNotEmpty) d.category?.name,
        d.account?.name,
        formatDayHeader(d.date),
      ].whereType<String>().join(' · ');
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: d.category == null
            ? const CircleAvatar(child: Icon(Icons.receipt_long_rounded))
            : CategoryAvatar.of(d.category!, size: 40),
        title: Text(
          d.amountCents == null
              ? title
              : '$title · ${formatMoney(d.amountCents!)}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(details, style: TextStyle(color: muted)),
        trailing: trailing,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            capitalize(result.message),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.checkAmountCategoryAccount,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 12),
          for (final e in result.added)
            _removed.contains(e.id)
                ? tile(
                    e.draft,
                    done: true,
                    trailing: Text(l10n.deletedFeminine, style: TextStyle(color: muted)),
                  )
                : tile(
                    e.draft,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.fix,
                          onPressed: () => _edit(e),
                          icon: const Icon(Icons.edit_rounded),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          onPressed: () => _remove(e),
                          color: AppColors.expense,
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                  ),
          if (result.incomplete.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.amountMissing,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final d in result.incomplete)
              tile(
                d,
                done: _completed.contains(d),
                trailing: _completed.contains(d)
                    ? const Icon(Icons.check_rounded, color: AppColors.income)
                    : FilledButton.tonal(
                        onPressed: () => _complete(d),
                        child: Text(l10n.complete),
                      ),
              ),
          ],
        ],
      ),
    );
  }
}
