import '../data/app_database.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'recurring_expenses.dart';

/// Mesi interi, prima di quello in corso, su cui si calcolano le medie di
/// entrate, spese variabili e trasferimenti.
const kForecastHistoryMonths = 3;

/// Mesi di previsione dopo quello in corso.
const kForecastMonths = 12;

/// Mesi di saldo reale mostrati prima della previsione.
const kForecastPastMonths = 6;

/// Orizzonti proposti: tra quanti mesi (0 = fine del mese in corso).
const kForecastHorizons = [0, 3, 6, 12];

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Ultimo giorno del mese [offset] mesi dopo quello di [d].
DateTime _monthEnd(DateTime d, int offset) =>
    DateTime(d.year, d.month + offset + 1, 0);

/// Media al mese di una categoria (tutti i conti insieme), senza le spese
/// generate dalle spese ricorrenti.
class ForecastFlow {
  const ForecastFlow({required this.category, required this.monthlyCents});

  final CategoryEntity category;
  final int monthlyCents;

  bool get isIncome => category.type == TxType.income;
}

/// Un movimento già noto nel futuro: una scadenza ricorrente (anche arrivata
/// e non ancora registrata) o un movimento con data futura.
class ForecastEvent {
  const ForecastEvent({
    required this.date,
    required this.accountId,
    required this.cents,
    required this.label,
  });

  final DateTime date;
  final int accountId;

  /// Effetto sul saldo del conto, con segno.
  final int cents;
  final String label;
}

/// Previsione di un conto.
class AccountForecast {
  const AccountForecast({
    required this.account,
    required this.currentCents,
    required this.monthEnds,
    required this.pastMonthEnds,
  });

  final AccountEntity account;

  /// Saldo a fine giornata di oggi.
  final int currentCents;

  /// Saldo previsto a fine mese: `[0]` il mese in corso, `[k]` tra k mesi.
  final List<int> monthEnds;

  /// Saldo reale a fine mese nei [kForecastPastMonths] mesi passati, dal
  /// più vecchio.
  final List<int> pastMonthEnds;

  /// Primo mese (come indice di [monthEnds]) in cui il saldo previsto va
  /// sotto zero; `null` se non succede o se è già negativo oggi.
  int? get firstNegativeMonth {
    if (currentCents < 0) return null;
    for (final (i, cents) in monthEnds.indexed) {
      if (cents < 0) return i;
    }
    return null;
  }

  /// Saldo previsto più basso nell'orizzonte.
  int get lowestCents => monthEnds.reduce((a, b) => a < b ? a : b);
}

/// Previsione del saldo dei conti nei prossimi mesi: il saldo di oggi più
/// le scadenze delle spese ricorrenti (che per i debiti collegati si fermano
/// quando sono saldati), i movimenti già registrati con data futura e, per
/// tutto il resto, la media degli ultimi mesi interi di entrate, spese
/// variabili per categoria e trasferimenti tra conti (es. i versamenti sui
/// conti degli obiettivi).
///
/// Nel mese in corso di ogni voce media si conta solo la parte che manca:
/// se lo stipendio è già arrivato non si aggiunge di nuovo.
class BalanceForecast {
  const BalanceForecast({
    required this.today,
    required this.accounts,
    required this.monthsAveraged,
    required this.flows,
    required this.events,
    required this.recurringMonthlyCents,
  });

  final DateTime today;
  final List<AccountForecast> accounts;

  /// Mesi interi usati per le medie (0: nessuno storico, si contano solo le
  /// scadenze note).
  final int monthsAveraged;

  /// Entrate e spese variabili medie al mese per categoria, dalla più alta.
  final List<ForecastFlow> flows;

  /// Scadenze e movimenti futuri, in ordine di data.
  final List<ForecastEvent> events;

  /// Costo medio al mese delle spese ricorrenti attive.
  final int recurringMonthlyCents;

  /// Ultimo giorno del mese [offset] mesi dopo quello in corso.
  DateTime monthEnd(int offset) => _monthEnd(today, offset);

  /// Ultimo giorno dei mesi passati nel grafico, dal più vecchio.
  List<DateTime> get pastMonthEndDates => [
    for (var i = kForecastPastMonths; i >= 1; i--) _monthEnd(today, -i),
  ];

  bool get isEmpty => accounts.isEmpty;

  /// Previsione di un conto (`null` se non esiste).
  AccountForecast? account(int accountId) =>
      accounts.where((a) => a.account.id == accountId).firstOrNull;

  int get currentCents => _sum((a) => a.currentCents);

  /// Saldo previsto di tutti i conti a fine mese, tra [offset] mesi.
  int totalAt(int offset) => _sum((a) => a.monthEnds[offset]);

  List<int> get totalMonthEnds => [
    for (var i = 0; i <= kForecastMonths; i++) totalAt(i),
  ];

  List<int> get totalPastMonthEnds => [
    for (var i = 0; i < kForecastPastMonths; i++)
      _sum((a) => a.pastMonthEnds[i]),
  ];

  int _sum(int Function(AccountForecast) f) =>
      accounts.fold(0, (s, a) => s + f(a));

  /// Conti che vanno sotto zero, dal primo che ci arriva.
  List<AccountForecast> get goingNegative =>
      accounts.where((a) => a.firstNegativeMonth != null).toList()..sort(
        (a, b) => a.firstNegativeMonth!.compareTo(b.firstNegativeMonth!),
      );

  List<ForecastFlow> get incomeFlows => flows.where((f) => f.isIncome).toList();

  List<ForecastFlow> get expenseFlows =>
      flows.where((f) => !f.isIncome).toList();

  int get monthlyIncomeCents =>
      incomeFlows.fold(0, (s, f) => s + f.monthlyCents);

  int get monthlyVariableExpenseCents =>
      expenseFlows.fold(0, (s, f) => s + f.monthlyCents);

  /// Quanto cambia in media il saldo totale in un mese.
  int get monthlyNetCents =>
      monthlyIncomeCents - monthlyVariableExpenseCents - recurringMonthlyCents;

  /// [transactions] e [transfers] devono coprire almeno dal primo giorno di
  /// [kForecastPastMonths] mesi fa in poi, compresi quelli con data futura;
  /// [balances] è il saldo dei conti a fine giornata di [today] (senza i
  /// movimenti con data futura).
  factory BalanceForecast.compute({
    required DateTime today,
    required List<AccountEntity> accounts,
    required Map<int, int> balances,
    required List<TransactionWithCategory> transactions,
    List<TransferWithAccounts> transfers = const [],
    List<RecurringExpenseItem> recurring = const [],
  }) {
    final day = _day(today);
    final monthStart = DateTime(day.year, day.month);
    final ids = {for (final a in accounts) a.id};

    // Mesi interi per le medie: solo quelli con almeno un movimento.
    final windowStart = DateTime(day.year, day.month - kForecastHistoryMonths);
    final activeMonths = <DateTime>{
      for (final t in transactions)
        if (!t.tx.date.isBefore(windowStart) && t.tx.date.isBefore(monthStart))
          DateTime(t.tx.date.year, t.tx.date.month),
      for (final t in transfers)
        if (!t.date.isBefore(windowStart) && t.date.isBefore(monthStart))
          DateTime(t.date.year, t.date.month),
    };
    final months = activeMonths.length;
    bool averaged(DateTime d) =>
        activeMonths.contains(DateTime(d.year, d.month));
    bool thisMonthSoFar(DateTime d) =>
        !d.isBefore(monthStart) && !_day(d).isAfter(day);

    // Voci medie: (conto, categoria) per entrate e spese, (da, a) per i
    // trasferimenti. Le spese delle ricorrenti sono già nelle scadenze.
    final totals = <(int, int), int>{};
    final doneNow = <(int, int), int>{};
    final categories = <int, CategoryEntity>{};
    final transferTotals = <(int, int), int>{};
    final transferNow = <(int, int), int>{};
    for (final t in transactions) {
      if (t.tx.recurringExpenseId != null) continue;
      final date = t.tx.date;
      final target = averaged(date)
          ? totals
          : thisMonthSoFar(date)
          ? doneNow
          : null;
      if (target == null) continue;
      categories[t.category.id] = t.category;
      for (final accountId in [t.account.id, ?t.voucherAccount?.id]) {
        final cents = t.centsFor(accountId);
        if (cents == 0) continue;
        final key = (accountId, t.category.id);
        target[key] = (target[key] ?? 0) + cents;
      }
    }
    for (final t in transfers) {
      final target = averaged(t.date)
          ? transferTotals
          : thisMonthSoFar(t.date)
          ? transferNow
          : null;
      if (target == null) continue;
      final key = (t.from.id, t.to.id);
      target[key] = (target[key] ?? 0) + t.amountCents;
    }

    // Effetto medio al mese su ogni conto, e quanto manca nel mese in corso.
    final monthly = <int, int>{};
    final restOfMonth = <int, int>{};
    void add(Map<int, int> map, int accountId, int cents) {
      if (!ids.contains(accountId)) return;
      map[accountId] = (map[accountId] ?? 0) + cents;
    }

    final byCategory = <int, int>{};
    if (months > 0) {
      for (final MapEntry(key: (accountId, categoryId), :value)
          in totals.entries) {
        final avg = (value / months).round();
        final sign = categories[categoryId]!.type == TxType.income ? 1 : -1;
        final left = avg - (doneNow[(accountId, categoryId)] ?? 0);
        add(monthly, accountId, sign * avg);
        if (left > 0) add(restOfMonth, accountId, sign * left);
        byCategory[categoryId] = (byCategory[categoryId] ?? 0) + avg;
      }
      for (final MapEntry(key: (from, to), :value) in transferTotals.entries) {
        final avg = (value / months).round();
        final left = avg - (transferNow[(from, to)] ?? 0);
        add(monthly, from, -avg);
        add(monthly, to, avg);
        if (left > 0) {
          add(restOfMonth, from, -left);
          add(restOfMonth, to, left);
        }
      }
    }

    // Movimenti noti nel futuro.
    final horizon = _monthEnd(day, kForecastMonths);
    final events = <ForecastEvent>[
      for (final o in pendingOccurrences(recurring, day))
        ForecastEvent(
          date: day,
          accountId: o.item.account.id,
          cents: -o.amountCents,
          label: o.item.expense.name,
        ),
      for (final o in occurrencesBetween(
        recurring,
        day.add(const Duration(days: 1)),
        horizon,
        today: day,
      ))
        if (o.status == OccurrenceStatus.upcoming)
          ForecastEvent(
            date: o.date,
            accountId: o.item.account.id,
            cents: -o.amountCents,
            label: o.item.expense.name,
          ),
      for (final t in transactions)
        if (_day(t.tx.date).isAfter(day) && !_day(t.tx.date).isAfter(horizon))
          for (final accountId in [t.account.id, ?t.voucherAccount?.id])
            if (t.signedCentsFor(accountId) != 0)
              ForecastEvent(
                date: _day(t.tx.date),
                accountId: accountId,
                cents: t.signedCentsFor(accountId),
                label: t.title,
              ),
      for (final t in transfers)
        if (_day(t.date).isAfter(day) && !_day(t.date).isAfter(horizon))
          for (final accountId in [t.from.id, t.to.id])
            ForecastEvent(
              date: _day(t.date),
              accountId: accountId,
              cents: t.signedCentsFor(accountId),
              label: t.title,
            ),
    ]..sort((a, b) => a.date.compareTo(b.date));

    int monthIndex(DateTime d) =>
        (d.year - day.year) * 12 + d.month - day.month;
    final eventsByMonth = <int, Map<int, int>>{};
    for (final e in events) {
      final i = monthIndex(e.date);
      final map = eventsByMonth[i] ??= {};
      map[e.accountId] = (map[e.accountId] ?? 0) + e.cents;
    }

    // Saldo reale a fine dei mesi passati: si parte da oggi e si tolgono i
    // movimenti venuti dopo.
    final pastEnds = [
      for (var i = kForecastPastMonths; i >= 1; i--) _monthEnd(day, -i),
    ];
    final after = <int, List<int>>{
      for (final id in ids) id: List.filled(kForecastPastMonths, 0),
    };
    void undo(int accountId, DateTime date, int cents) {
      final list = after[accountId];
      if (list == null || _day(date).isAfter(day)) return;
      for (final (i, end) in pastEnds.indexed) {
        if (_day(date).isAfter(end)) list[i] += cents;
      }
    }

    for (final t in transactions) {
      for (final accountId in [t.account.id, ?t.voucherAccount?.id]) {
        undo(accountId, t.tx.date, t.signedCentsFor(accountId));
      }
    }
    for (final t in transfers) {
      undo(t.from.id, t.date, -t.amountCents);
      undo(t.to.id, t.date, t.amountCents);
    }

    final result = [
      for (final a in accounts)
        () {
          final current = balances[a.id] ?? a.initialBalanceCents;
          var balance = current;
          final ends = <int>[];
          for (var i = 0; i <= kForecastMonths; i++) {
            balance +=
                (i == 0 ? restOfMonth[a.id] ?? 0 : monthly[a.id] ?? 0) +
                (eventsByMonth[i]?[a.id] ?? 0);
            ends.add(balance);
          }
          return AccountForecast(
            account: a,
            currentCents: current,
            monthEnds: ends,
            pastMonthEnds: [for (final c in after[a.id]!) current - c],
          );
        }(),
    ];

    return BalanceForecast(
      today: day,
      accounts: result,
      monthsAveraged: months,
      flows: [
        for (final MapEntry(:key, :value) in byCategory.entries)
          if (value > 0)
            ForecastFlow(category: categories[key]!, monthlyCents: value),
      ]..sort((a, b) => b.monthlyCents.compareTo(a.monthlyCents)),
      events: events,
      recurringMonthlyCents: monthlyRecurringCents(recurring, day),
    );
  }
}

/// "a fine mese", "tra 3 mesi"…
String forecastHorizonLabel(int offset) => switch (offset) {
  0 => l10n.endOfMonth,
  1 => l10n.inOneMonth,
  _ => l10n.inMonths(offset),
};
