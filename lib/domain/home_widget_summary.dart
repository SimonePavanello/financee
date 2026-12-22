import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'analytics.dart';
import 'budgets.dart';
import 'recurring_expenses.dart';

/// Budget mostrati nel widget: i più vicini al limite.
const kWidgetBudgets = 2;

/// Prossime spese ricorrenti mostrate nel widget.
const kWidgetUpcoming = 3;

/// Giorni in avanti in cui cercare le prossime spese ricorrenti.
const kWidgetUpcomingDays = 31;

/// Collegamento del pulsante "Aggiungi spesa" del widget.
const kWidgetAddExpenseUrl = 'financee://spesa/nuova';

/// Riepilogo letto dai widget della schermata Home (iOS e Android), che non
/// possono leggere il database. Tutti i testi sono già formattati nella
/// lingua dell'app, etichette comprese (`labels`); con [hidden] gli importi sono sostituiti da [hiddenAmount], come
/// nell'app con «Nascondi i saldi all'apertura».
Map<String, Object?> homeWidgetJson({
  required DateTime now,
  required List<AccountEntity> accounts,
  required Map<int, int> balances,
  required List<TransactionWithCategory> monthTransactions,
  List<BudgetStatus> budgets = const [],
  List<RecurringExpenseItem> recurring = const [],
  required bool hidden,
  required String hiddenAmount,
}) {
  final today = DateTime(now.year, now.month, now.day);
  String money(int cents) => hidden ? hiddenAmount : formatMoney(cents);

  final total = accounts.fold<int>(
    0,
    (s, a) => s + (balances[a.id] ?? a.initialBalanceCents),
  );
  final month = PeriodSummary.from(
    monthTransactions.where(
      (t) => t.tx.date.year == today.year && t.tx.date.month == today.month,
    ),
  );

  final shownBudgets = [...budgets]..sort((a, b) => b.ratio.compareTo(a.ratio));

  final pending = pendingOccurrences(recurring, today);
  final upcoming = upcomingOccurrences(
    recurring,
    today,
    days: kWidgetUpcomingDays,
  );

  return {
    'version': 1,
    'updated_at': now.toIso8601String(),
    'hidden': hidden,
    'month': capitalize(formatMonthName(today)),
    'balance': money(total),
    'balance_negative': !hidden && total < 0,
    'month_expense': money(month.expenseCents),
    'month_income': money(month.incomeCents),
    'budgets': [
      for (final b in shownBudgets.take(kWidgetBudgets))
        {
          'name': b.category.name,
          'spent': money(b.spentCents),
          'limit': money(b.limitCents),
          'ratio': double.parse(b.ratio.clamp(0, 9.99).toStringAsFixed(3)),
          'level': b.level.name,
        },
    ],
    'upcoming': [
      for (final o in [...pending, ...upcoming].take(kWidgetUpcoming))
        {
          'name': o.item.expense.name,
          'when': o.status == OccurrenceStatus.pending
              ? l10n.toConfirm
              : formatShortDate(o.date),
          'amount': money(o.amountCents),
          'pending': o.status == OccurrenceStatus.pending,
        },
    ],
    'add_url': kWidgetAddExpenseUrl,
    'labels': {
      'total_balance': l10n.widgetTotalBalance,
      'expenses': l10n.expensesPlural,
      'income': l10n.incomePlural,
      'budgets': l10n.widgetBudgets,
      'upcoming': l10n.widgetUpcoming,
      'add': l10n.widgetAddExpense,
    },
  };
}
