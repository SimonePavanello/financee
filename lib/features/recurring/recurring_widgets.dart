import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/recurring_expenses.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import 'recurring_editor_sheet.dart';
import '../shell/nav_tabs.dart';

/// Apre la scheda delle spese ricorrenti nella barra.
void openRecurringExpenses(WidgetRef ref) =>
    ref.read(currentTabProvider.notifier).select(AppTab.recurring);

DateTime _todayDate() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Registra subito una scadenza con l'importo previsto.
Future<void> recordOccurrence(
  BuildContext context,
  WidgetRef ref,
  RecurringOccurrence o, {
  int? amountCents,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  await ref
      .read(databaseProvider)
      .recordRecurringOccurrence(
        o.item.expense,
        o.date,
        // L'importo previsto: per l'ultima rata di un debito, il residuo.
        amountCents: amountCents ?? o.amountCents,
      );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('${o.item.expense.name}: spesa registrata')),
    );
}

/// Salta una scadenza: non viene registrata.
Future<void> skipOccurrence(
  BuildContext context,
  WidgetRef ref,
  RecurringOccurrence o,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final db = ref.read(databaseProvider);
  final previous = o.item.expense.lastHandledDate;
  await db.skipRecurringOccurrence(o.item.id, o.date);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          '${o.item.expense.name}: scadenza del ${formatShortDate(o.date)} '
          'saltata',
        ),
        action: SnackBarAction(
          label: 'Annulla',
          onPressed: () async {
            final e = await db.getRecurringExpense(o.item.id);
            if (e == null) return;
            await db.updateRecurringExpense(
              e.copyWith(lastHandledDate: Value(previous)),
            );
          },
        ),
      ),
    );
}

/// Foglio per confermare una scadenza, cambiando l'importo se serve, o
/// saltarla.
Future<void> showConfirmOccurrenceSheet(
  BuildContext context,
  RecurringOccurrence o,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => _ConfirmOccurrenceSheet(occurrence: o),
);

class _ConfirmOccurrenceSheet extends ConsumerStatefulWidget {
  const _ConfirmOccurrenceSheet({required this.occurrence});

  final RecurringOccurrence occurrence;

  @override
  ConsumerState<_ConfirmOccurrenceSheet> createState() =>
      _ConfirmOccurrenceSheetState();
}

class _ConfirmOccurrenceSheetState
    extends ConsumerState<_ConfirmOccurrenceSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: centsToInput(widget.occurrence.amountCents),
  );
  String? _error;
  bool _saving = false;

  static final _moneyFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        RegExp(r'^\d{0,9}([.,]\d{0,2})?$').hasMatch(newValue.text)
        ? newValue
        : oldValue,
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _record() async {
    final cents = parseAmountToCents(_amount.text);
    if (cents == null || cents <= 0) {
      setState(() => _error = 'Inserisci un importo maggiore di zero');
      return;
    }
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    await recordOccurrence(context, ref, widget.occurrence, amountCents: cents);
    navigator.pop();
  }

  Future<void> _skip() async {
    final navigator = Navigator.of(context);
    await skipOccurrence(context, ref, widget.occurrence);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = widget.occurrence;
    final item = o.item;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CategoryAvatar.of(item.category, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.expense.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Scadenza di ${formatWeekday(o.date).toLowerCase()} '
                        '${formatDate(o.date)} · ${item.account.name}'
                        '${item.debt == null ? '' : '\nPagamento di '
                                  '${item.debt!.debt.name}: restano '
                                  '${ref.watch(balancesHiddenProvider) ? kHiddenAmount : formatMoney(item.debt!.remainingCents)}'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [_moneyFormatter],
              decoration: InputDecoration(
                labelText: 'Importo pagato',
                prefixText: '$currencySymbol ',
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _record(),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Registra spesa',
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _record,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : _skip,
              child: const Text('Salta questa scadenza'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etichetta e colore dello stato di una scadenza.
(String, Color?) occurrenceStatusLabel(
  RecurringOccurrence o,
  DateTime today,
  ColorScheme scheme,
) => switch (o.status) {
  OccurrenceStatus.recorded => ('Registrata', AppColors.income),
  OccurrenceStatus.notRecorded => ('Non registrata', scheme.onSurfaceVariant),
  OccurrenceStatus.pending => ('Da confermare', AppColors.warning),
  OccurrenceStatus.upcoming => (
    capitalize(dueLabel(o.date, today)),
    scheme.onSurfaceVariant,
  ),
};

/// Riga di una scadenza: categoria, descrizione, data o stato, importo. Le
/// scadenze da confermare hanno i pulsanti per registrarle o saltarle.
class RecurringOccurrenceTile extends ConsumerWidget {
  const RecurringOccurrenceTile({
    super.key,
    required this.occurrence,
    this.showDate = true,
  });

  final RecurringOccurrence occurrence;

  /// Mostra il giorno della scadenza (no nel calendario, dove è già scelto).
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final o = occurrence;
    final item = o.item;
    final today = _todayDate();
    final (status, statusColor) = occurrenceStatusLabel(o, today, scheme);
    final pending = o.status == OccurrenceStatus.pending;
    final willAutoRecord = pending && item.expense.autoRecord;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => pending
          ? showConfirmOccurrenceSheet(context, o)
          : showRecurringExpenseEditor(context, existing: item.expense),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CategoryAvatar.of(item.category, size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.expense.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            if (showDate)
                              TextSpan(
                                text:
                                    '${formatWeekday(o.date)} '
                                    '${formatShortDate(o.date)} · ',
                              ),
                            TextSpan(
                              text: willAutoRecord
                                  ? 'Si registra da sola'
                                  : status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatMoney(o.amountCents),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: o.status == OccurrenceStatus.notRecorded
                        ? scheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ],
            ),
            if (pending && !willAutoRecord)
              Padding(
                padding: const EdgeInsets.only(left: 56, top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => recordOccurrence(context, ref, o),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Registra'),
                    ),
                    OutlinedButton(
                      onPressed: () => showConfirmOccurrenceSheet(context, o),
                      child: const Text('Altro importo'),
                    ),
                    TextButton(
                      onPressed: () => skipOccurrence(context, ref, o),
                      child: const Text('Salta'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card della dashboard: scadenze da confermare e prossime uscite.
class RecurringOverviewCard extends ConsumerWidget {
  const RecurringOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final items = ref.watch(recurringExpensesProvider).asData?.value;
    if (items == null) return const SizedBox.shrink();
    final today = _todayDate();

    if (items.isEmpty) {
      return AppCard(
        onTap: () => openRecurringExpenses(ref),
        child: Row(
          children: [
            const CategoryAvatar.icon(
              icon: Icons.event_repeat_rounded,
              color: AppColors.indigo,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spese ricorrenti',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Affitto, bollette, abbonamenti: aggiungili una volta e '
                    'si registrano alle scadenze, con un promemoria.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      );
    }

    final pending = pendingOccurrences(items, today);
    final upcoming = upcomingOccurrences(items, today, days: 14);
    final shownUpcoming = upcoming.take(pending.isEmpty ? 4 : 2).toList();
    final monthly = monthlyRecurringCents(items, today);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Spese ricorrenti',
            subtitle: 'Circa ${formatMoney(monthly)} al mese',
            hiddenSubtitle: 'Circa $kHiddenAmount al mese',
            trailing: TextButton(
              onPressed: () => openRecurringExpenses(ref),
              child: const Text('Vedi tutte'),
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, o) in pending.take(3).indexed) ...[
            if (i > 0) const Divider(indent: 58),
            RecurringOccurrenceTile(occurrence: o),
          ],
          if (pending.length > 3)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'e altre ${pending.length - 3} da confermare',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (pending.isNotEmpty && shownUpcoming.isNotEmpty)
            const Divider(indent: 58),
          for (final (i, o) in shownUpcoming.indexed) ...[
            if (i > 0) const Divider(indent: 58),
            RecurringOccurrenceTile(occurrence: o),
          ],
          if (pending.isEmpty && shownUpcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
              child: Text(
                'Nessuna scadenza nei prossimi 14 giorni.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
