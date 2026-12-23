import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/recurring_expenses.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import 'recurring_editor_sheet.dart';
import 'recurring_widgets.dart';

DateTime _todayDate() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Spese ricorrenti: elenco (con le scadenze da confermare) e calendario.
class RecurringExpensesScreen extends ConsumerWidget {
  const RecurringExpensesScreen({super.key, this.initialTab = 0});

  /// 0 = elenco, 1 = calendario.
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(recurringExpensesProvider);
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.recurringExpenses),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.list, icon: Icon(Icons.view_list_rounded)),
              Tab(text: l10n.calendar, icon: Icon(Icons.calendar_month_rounded)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'add-recurring',
          onPressed: () => showRecurringExpenseEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.newFeminine),
        ),
        body: async.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(error: e),
          data: (items) => TabBarView(
            children: [
              _RecurringList(items: items),
              _RecurringCalendar(items: items),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Elenco
// -----------------------------------------------------------------------------

class _RecurringList extends StatelessWidget {
  const _RecurringList({required this.items});

  final List<RecurringExpenseItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.event_repeat_rounded,
            title: l10n.noRecurringExpenses,
            message:
                l10n.recurringEmptyMessage,
            actions: [
              FilledButton.icon(
                onPressed: () => showRecurringExpenseEditor(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addRecurringExpense),
              ),
            ],
          ),
        ),
      );
    }
    final today = _todayDate();
    final pending = pendingOccurrences(items, today);
    final active = items.where((i) => !i.isEnded(today)).toList();
    final ended = items.where((i) => i.isEnded(today)).toList();
    final monthly = monthlyRecurringCents(items, today);
    final anomalies = recentAnomalies(items, today);
    const gap = SizedBox(height: 20);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: plural(active.length, l10n.activeExpenseOne, l10n.activeExpenseMany),
                subtitle: l10n.aboutPerMonth(formatMoney(monthly)),
                hiddenSubtitle: l10n.aboutPerMonth(kHiddenAmount),
                trailing: const PrivacyToggleButton(size: 20),
              ),
              const SizedBox(height: 12),
              const FixedMonthSummary(),
              if (pending.isNotEmpty) ...[
                gap,
                AppCard(
                  color: AppColors.warning.withValues(alpha: 0.06),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: l10n.toConfirm,
                        subtitle: pending.length == 1
                            ? l10n.oneDueArrived
                            : l10n.duesArrived(pending.length),
                      ),
                      const SizedBox(height: 4),
                      for (final (i, o) in pending.indexed) ...[
                        if (i > 0) const Divider(indent: 58),
                        RecurringOccurrenceTile(occurrence: o),
                      ],
                    ],
                  ),
                ),
              ],
              if (anomalies.isNotEmpty) ...[
                gap,
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: l10n.unusualAmounts,
                        subtitle: l10n.unusualAmountsSubtitle,
                      ),
                      const SizedBox(height: 4),
                      for (final (i, a) in anomalies.indexed) ...[
                        if (i > 0) const Divider(indent: 58),
                        RecurringAnomalyTile(anomaly: a),
                      ],
                    ],
                  ),
                ),
              ],
              if (active.isNotEmpty) ...[
                gap,
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: _ExpenseList(items: active, today: today),
                ),
              ],
              if (ended.isNotEmpty) ...[
                gap,
                SectionHeader(
                  title: l10n.ended,
                  subtitle: l10n.noMoreDues,
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: _ExpenseList(items: ended, today: today),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpenseList extends StatelessWidget {
  const _ExpenseList({required this.items, required this.today});

  final List<RecurringExpenseItem> items;
  final DateTime today;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, item) in items.indexed) ...[
        if (i > 0) const Divider(indent: 62),
        RecurringExpenseTile(item: item, today: today),
      ],
    ],
  );
}

/// Riga di una spesa ricorrente: frequenza, prossima scadenza, importo e
/// le icone di registrazione automatica e promemoria.
class RecurringExpenseTile extends ConsumerWidget {
  const RecurringExpenseTile({
    super.key,
    required this.item,
    required this.today,
  });

  final RecurringExpenseItem item;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(balancesHiddenProvider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final e = item.expense;
    final next = item.nextDue(today);
    final details = [
      e.frequency.shortLabel,
      if (next != null)
        l10n.nextDue(formatShortDate(next), dueLabel(next, today))
      else if (item.endedByDebt)
        l10n.debtPaidOff
      else if (e.endDate != null)
        l10n.endedOn(formatShortDate(e.endDate!)),
    ].join(' · ');
    final reminder = e.reminderDaysBefore;
    final debt = item.debt;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showRecurringExpenseEditor(context, existing: e),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            CategoryAvatar.of(item.category, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    children: [
                      _Badge(
                        icon: e.autoRecord
                            ? Icons.bolt_rounded
                            : Icons.touch_app_rounded,
                        text: e.autoRecord ? l10n.automatic : l10n.withConfirmation,
                      ),
                      if (reminder != null)
                        _Badge(
                          icon: Icons.notifications_active_outlined,
                          text: reminderLabel(reminder),
                        ),
                      if (debt != null)
                        _Badge(
                          icon: Icons.account_balance_outlined,
                          text: debt.isPaidOff
                              ? debt.debt.name
                              : l10n.debtRemaining(debt.debt.name, hidden ? kHiddenAmount : formatMoney(debt.remainingCents)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatMoney(e.amountCents),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(text, style: theme.textTheme.labelSmall?.copyWith(color: color)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Calendario
// -----------------------------------------------------------------------------

class _RecurringCalendar extends StatefulWidget {
  const _RecurringCalendar({required this.items});

  final List<RecurringExpenseItem> items;

  @override
  State<_RecurringCalendar> createState() => _RecurringCalendarState();
}

class _RecurringCalendarState extends State<_RecurringCalendar> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final today = _todayDate();
    _month = DateTime(today.year, today.month);
    _selected = today;
  }

  void _goTo(DateTime month) => setState(() {
    _month = DateTime(month.year, month.month);
    final today = _todayDate();
    // Nel mese in corso si parte da oggi, negli altri dal primo giorno.
    _selected = today.year == _month.year && today.month == _month.month
        ? today
        : _month;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = _todayDate();
    final days = calendarMonth(widget.items, _month, today: today);
    final selected = days[_selected] ?? const <RecurringOccurrence>[];
    final monthTotal = days.values
        .expand((l) => l)
        .fold(0, (sum, o) => sum + o.amountCents);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: PeriodNavigator(
                  label: formatMonthYear(_month),
                  onPrevious: () =>
                      _goTo(DateTime(_month.year, _month.month - 1)),
                  onNext: () => _goTo(DateTime(_month.year, _month.month + 1)),
                  onTapLabel: () => _goTo(today),
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                child: _MonthGrid(
                  month: _month,
                  today: today,
                  selected: _selected,
                  days: days,
                  onSelect: (d) => setState(() => _selected = d),
                ),
              ),
              const SizedBox(height: 8),
              SensitiveText(
                visibleText: days.isEmpty
                    ? l10n.noDuesThisMonth
                    : l10n.monthDuesTotal(formatMoney(monthTotal), plural(days.values.expand((l) => l).length, l10n.dueOne, l10n.dueMany)),
                hiddenText: days.isEmpty
                    ? l10n.noDuesThisMonth
                    : l10n.inTotal(kHiddenAmount),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                formatDayHeader(_selected, now: today),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (selected.isEmpty)
                Text(
                  l10n.noRecurringThisDay,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      for (final (i, o) in selected.indexed) ...[
                        if (i > 0) const Divider(indent: 58),
                        RecurringOccurrenceTile(occurrence: o, showDate: false),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Griglia di un mese (da lunedì): ogni giorno con un pallino per scadenza,
/// del colore della categoria.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.days,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selected;
  final Map<DateTime, List<RecurringOccurrence>> days;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final first = DateTime(month.year, month.month);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - DateTime.monday;
    final cells = ((offset + count + 6) ~/ 7) * 7;
    // Iniziali dei giorni della settimana, da lunedì.
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat.E('it_IT').format(DateTime(2024, 1, 1 + i)),
    ];

    return Column(
      children: [
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Center(
                  child: Text(
                    capitalize(w.substring(0, 3)),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < cells ~/ 7; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final n = row * 7 + col - offset + 1;
                      if (n < 1 || n > count) {
                        return const SizedBox(height: 52);
                      }
                      final day = DateTime(month.year, month.month, n);
                      return _DayCell(
                        day: day,
                        isToday: day == today,
                        isSelected: day == selected,
                        occurrences: days[day] ?? const [],
                        onTap: () => onSelect(day),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.occurrences,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final List<RecurringOccurrence> occurrences;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final n = occurrences.length;
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${formatDayHeader(day)}'
          '${n == 0 ? '' : ', ${plural(n, l10n.dueOne, l10n.dueMany)}'}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected
                ? scheme.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? scheme.primary
                  : isToday
                  ? scheme.outline
                  : Colors.transparent,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isToday || isSelected
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: isToday ? scheme.primary : null,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final o in occurrences.take(3))
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: o.status == OccurrenceStatus.pending
                                ? AppColors.warning
                                : Color(o.item.category.color),
                          ),
                        ),
                      if (n > 3)
                        Icon(
                          Icons.add_rounded,
                          size: 6,
                          color: scheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
