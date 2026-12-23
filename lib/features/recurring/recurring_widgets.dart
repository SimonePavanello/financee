import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/recurring_expenses.dart';
import '../../l10n/l10n.dart';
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
      SnackBar(content: Text(l10n.expenseRecorded(o.item.expense.name))),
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
          l10n.dueSkipped(o.item.expense.name, formatShortDate(o.date)),
        ),
        action: SnackBarAction(
          label: l10n.undo,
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
      setState(() => _error = l10n.enterAmountAboveZero);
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
                        l10n.dueOnAccount(formatWeekday(o.date).toLowerCase(), formatDate(o.date), item.account.name) +
                            (item.debt == null ? '' : l10n.debtPaymentRemaining(item.debt!.debt.name, ref.watch(balancesHiddenProvider) ? kHiddenAmount : formatMoney(item.debt!.remainingCents))),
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
                labelText: l10n.amountPaid,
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
              label: l10n.recordExpense,
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _record,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : _skip,
              child: Text(l10n.skipThisDue),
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
  OccurrenceStatus.recorded => (l10n.recorded, AppColors.income),
  OccurrenceStatus.notRecorded => (l10n.notRecorded, scheme.onSurfaceVariant),
  OccurrenceStatus.pending => (l10n.toConfirm, AppColors.warning),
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
    final anomaly = o.status == OccurrenceStatus.recorded
        ? item.anomalyOn(o.date)
        : null;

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
                                  ? l10n.recordsItself
                                  : status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (anomaly != null)
                              TextSpan(
                                text: ' · ${anomalyChangeLabel(anomaly)}',
                                style: const TextStyle(
                                  color: AppColors.warning,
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
                      label: Text(l10n.record),
                    ),
                    OutlinedButton(
                      onPressed: () => showConfirmOccurrenceSheet(context, o),
                      child: Text(l10n.otherAmount),
                    ),
                    TextButton(
                      onPressed: () => skipOccurrence(context, ref, o),
                      child: Text(l10n.skip),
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
                    l10n.recurringExpenses,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.recurringCardEmpty,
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
    final anomalies = recentAnomalies(items, today);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.recurringExpenses,
            subtitle: l10n.aboutPerMonth(formatMoney(monthly)),
            hiddenSubtitle: l10n.aboutPerMonth(kHiddenAmount),
            trailing: TextButton(
              onPressed: () => openRecurringExpenses(ref),
              child: Text(l10n.viewAllFeminine),
            ),
          ),
          const SizedBox(height: 12),
          const FixedMonthSummary(),
          if (anomalies.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final a in anomalies.take(2)) RecurringAnomalyTile(anomaly: a),
            const Divider(indent: 58),
          ],
          const SizedBox(height: 4),
          for (final (i, o) in pending.take(3).indexed) ...[
            if (i > 0) const Divider(indent: 58),
            RecurringOccurrenceTile(occurrence: o),
          ],
          if (pending.length > 3)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                l10n.andMoreToConfirm(pending.length - 3),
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
                l10n.noDuesNext14Days,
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

/// "+58%" o "−20%" rispetto all'importo abituale.
String anomalyChangeLabel(AmountAnomaly a) =>
    '${a.isHigher ? '+' : '−'}${formatPercent(a.change.abs())}';

/// "+58% rispetto al solito (60,00 €)".
String anomalyChangeText(AmountAnomaly a) =>
    l10n.changeFromUsual(anomalyChangeLabel(a), formatMoney(a.usualCents));

/// Riga di un pagamento diverso dal solito: spesa, giorno e importi.
class RecurringAnomalyTile extends StatelessWidget {
  const RecurringAnomalyTile({super.key, required this.anomaly});

  final RecurringAnomaly anomaly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = anomaly.anomaly;
    final item = anomaly.item;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showRecurringExpenseEditor(context, existing: item.expense),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            CategoryAvatar.icon(
              icon: a.isHigher
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: AppColors.warning,
              size: 42,
            ),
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
                  SensitiveText(
                    visibleText:
                        '${formatShortDate(anomaly.date)} · '
                        '${l10n.amountInsteadOf(formatMoney(a.paidCents), formatMoney(a.usualCents))}',
                    hiddenText:
                        '${formatShortDate(anomaly.date)} · '
                        '${a.isHigher ? l10n.higherThanUsual : l10n.lowerThanUsual}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              anomalyChangeLabel(a),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Spese fisse del mese rispetto alle entrate: entrate previste, spese
/// fisse (pagate e da pagare), quanto resta di spendibile e, tolte le altre
/// spese, quanto resta da spendere.
class FixedMonthSummary extends ConsumerWidget {
  const FixedMonthSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(fixedExpensesMonthProvider).asData?.value;
    if (m == null || (m.fixedCents == 0 && !m.hasIncome)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;

    Widget row(
      String label,
      int cents, {
      String? note,
      String? hiddenNote,
      bool strong = false,
      bool negative = false,
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      (strong
                              ? theme.textTheme.bodyMedium
                              : theme.textTheme.bodySmall)
                          ?.copyWith(
                            fontWeight: strong
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                ),
                if (note != null)
                  SensitiveText(
                    visibleText: note,
                    hiddenText: hiddenNote ?? note,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SensitiveText(
            visibleText: negative
                ? '−${formatMoney(cents)}'
                : formatMoney(cents),
            hiddenText: kHiddenAmount,
            style:
                (strong
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.bodyMedium)
                    ?.copyWith(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );

    final fixedNote = m.fixedDueCents > 0
        ? l10n.fixedStillDue(formatMoney(m.fixedDueCents))
        : l10n.fixedAllPaid;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.thisMonthCapital} · ${capitalize(formatMonthYear(m.month))}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          if (m.hasIncome)
            row(
              l10n.expectedIncome,
              m.expectedIncomeCents,
              note: m.incomeFromAverage
                  ? l10n.incomeAverageNote
                  : l10n.incomeReceivedNote,
              color: AppColors.income,
            ),
          row(
            l10n.fixedExpensesLabel,
            m.fixedCents,
            note: fixedNote,
            hiddenNote: m.fixedDueCents > 0
                ? l10n.budgetFixedDueHidden
                : l10n.fixedAllPaid,
            negative: true,
          ),
          if (m.hasIncome) ...[
            const Divider(height: 12),
            row(l10n.spendableLabel, m.spendableCents, strong: true),
            row(l10n.otherExpensesSoFar, m.variableSpentCents, negative: true),
            row(
              l10n.leftToSpend,
              m.leftCents.abs(),
              strong: true,
              negative: m.leftCents < 0,
              color: m.leftCents < 0 ? AppColors.expense : AppColors.income,
            ),
          ],
        ],
      ),
    );
  }
}
