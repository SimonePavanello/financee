import 'dart:math' as math;

import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../l10n/l10n.dart';
import 'debts.dart';

extension RecurrenceFrequencyInfo on RecurrenceFrequency {
  /// Etichetta per l'elenco delle scelte ("Ogni mese").
  String get label => switch (this) {
    RecurrenceFrequency.weekly => l10n.everyWeek,
    RecurrenceFrequency.monthly => l10n.everyMonth,
    RecurrenceFrequency.bimonthly => l10n.every2Months,
    RecurrenceFrequency.quarterly => l10n.every3Months,
    RecurrenceFrequency.semiannual => l10n.every6Months,
    RecurrenceFrequency.yearly => l10n.everyYear,
  };

  /// Etichetta breve ("Mensile").
  String get shortLabel => switch (this) {
    RecurrenceFrequency.weekly => l10n.weekly,
    RecurrenceFrequency.monthly => l10n.monthly,
    RecurrenceFrequency.bimonthly => l10n.bimonthly,
    RecurrenceFrequency.quarterly => l10n.quarterly,
    RecurrenceFrequency.semiannual => l10n.semiannual,
    RecurrenceFrequency.yearly => l10n.yearly,
  };

  /// Mesi tra due scadenze (0 per la frequenza settimanale).
  int get months => switch (this) {
    RecurrenceFrequency.weekly => 0,
    RecurrenceFrequency.monthly => 1,
    RecurrenceFrequency.bimonthly => 2,
    RecurrenceFrequency.quarterly => 3,
    RecurrenceFrequency.semiannual => 6,
    RecurrenceFrequency.yearly => 12,
  };

  /// Quante scadenze cadono in media in un mese.
  double get perMonth =>
      this == RecurrenceFrequency.weekly ? 52 / 12 : 1 / months;
}

/// Anticipi tra cui scegliere per la notifica (giorni prima della scadenza).
const kReminderOptions = [0, 1, 3, 7];

/// "Il giorno stesso", "1 giorno prima", "Una settimana prima"…
String reminderLabel(int daysBefore) => switch (daysBefore) {
  0 => l10n.sameDay,
  1 => l10n.oneDayBefore,
  7 => l10n.oneWeekBefore,
  _ => l10n.daysBefore(daysBefore),
};

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Quando cadono le scadenze: dalla data di inizio, ogni [frequency], fino
/// all'eventuale [end] compreso. Con i mesi si resta sul giorno della data
/// di inizio (o sull'ultimo del mese, se il mese è più corto: il 31 diventa
/// il 30 aprile e il 28 o 29 febbraio).
class RecurrenceRule {
  RecurrenceRule({
    required DateTime start,
    required this.frequency,
    DateTime? end,
  }) : start = _day(start),
       end = end == null ? null : _day(end);

  RecurrenceRule.of(RecurringExpenseEntity e)
    : this(start: e.startDate, frequency: e.frequency, end: e.endDate);

  final DateTime start;
  final RecurrenceFrequency frequency;
  final DateTime? end;

  /// La scadenza numero [n] (0 = la data di inizio), senza contare la fine.
  DateTime occurrence(int n) {
    if (frequency == RecurrenceFrequency.weekly) {
      return DateTime(start.year, start.month, start.day + 7 * n);
    }
    final month = start.month + frequency.months * n;
    final lastDay = DateTime(start.year, month + 1, 0).day;
    return DateTime(start.year, month, math.min(start.day, lastDay));
  }

  /// Scadenze dal giorno [from] al giorno [to], compresi.
  Iterable<DateTime> between(DateTime from, DateTime to) sync* {
    final first = _day(from);
    var last = _day(to);
    if (end != null && end!.isBefore(last)) last = end!;
    if (last.isBefore(start) || last.isBefore(first)) return;
    // Si parte poco prima di [from] invece che dalla prima scadenza.
    var n = 0;
    if (first.isAfter(start)) {
      if (frequency == RecurrenceFrequency.weekly) {
        final days = DateTime.utc(
          first.year,
          first.month,
          first.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
        n = math.max(0, days ~/ 7 - 1);
      } else {
        final months =
            (first.year - start.year) * 12 + first.month - start.month;
        n = math.max(0, months ~/ frequency.months - 1);
      }
    }
    for (; ; n++) {
      final d = occurrence(n);
      if (d.isAfter(last)) return;
      if (!d.isBefore(first)) yield d;
    }
  }

  /// Prima scadenza dal giorno [day] compreso; `null` se è già finita.
  DateTime? firstOnOrAfter(DateTime day) {
    final from = _day(day);
    // Basta guardare poco più di un anno avanti (la frequenza più lunga).
    return between(
      from,
      DateTime(from.year + 1, from.month, from.day + 7),
    ).firstOrNull;
  }
}

/// Stato di una scadenza.
enum OccurrenceStatus {
  /// Registrata: c'è la spesa generata.
  recorded,

  /// Passata senza spesa: saltata, o precedente alla creazione.
  notRecorded,

  /// Arrivata e non ancora registrata: da confermare (o da registrare in
  /// automatico alla prossima apertura dell'app).
  pending,

  /// Futura.
  upcoming,
}

/// Come una spesa collegata a un debito arriva a saldarlo: l'ultima
/// scadenza ([end]) e il suo importo ([lastCents], il residuo).
typedef _DebtPlan = ({DateTime? end, DateTime? lastDate, int? lastCents});

/// Una spesa ricorrente con categoria, conto e spese già generate.
class RecurringExpenseItem {
  factory RecurringExpenseItem({
    required RecurringExpenseEntity expense,
    required CategoryEntity category,
    required AccountEntity account,
    Map<DateTime, int> recordedAmounts = const {},
    DebtSummary? debt,
  }) {
    final plan = _debtPlan(expense, debt);
    return RecurringExpenseItem._(
      plan.lastDate,
      plan.lastCents,
      expense: expense,
      category: category,
      account: account,
      recordedAmounts: recordedAmounts,
      debt: debt,
      rule: RecurrenceRule(
        start: expense.startDate,
        frequency: expense.frequency,
        end: plan.end,
      ),
    );
  }

  RecurringExpenseItem._(
    this._lastDebtDate,
    this._lastDebtCents, {
    required this.expense,
    required this.category,
    required this.account,
    required this.recordedAmounts,
    required this.debt,
    required this.rule,
  });

  final RecurringExpenseEntity expense;
  final CategoryEntity category;
  final AccountEntity account;

  /// Spese generate da questa spesa ricorrente: giorno -> importo pagato.
  final Map<DateTime, int> recordedAmounts;

  /// Debito collegato, con i suoi pagamenti (`null` se non è collegata).
  final DebtSummary? debt;

  /// Le scadenze: con un debito collegato finiscono quando è saldato.
  final RecurrenceRule rule;

  /// Ultima scadenza prima che il debito sia saldato e suo importo (il
  /// residuo, se minore dell'importo previsto).
  final DateTime? _lastDebtDate;
  final int? _lastDebtCents;

  int get id => expense.id;

  /// Con un debito collegato e non saldato: la scadenza che lo salderà,
  /// pagando l'importo previsto (`null` se la spesa finisce prima).
  DateTime? get debtPayoffDate => _lastDebtDate;

  /// `true` se il debito collegato è saldato: niente più scadenze.
  bool get endedByDebt => debt?.isPaidOff ?? false;

  /// Fine delle scadenze per un debito collegato: quando è già saldato,
  /// l'ultimo pagamento; altrimenti la scadenza che lo salderà, pagando
  /// l'importo previsto da qui in avanti (quella prima della fine scelta, se
  /// la fine arriva prima).
  static _DebtPlan _debtPlan(RecurringExpenseEntity e, DebtSummary? debt) {
    final base = RecurrenceRule.of(e);
    if (debt == null) return (end: base.end, lastDate: null, lastCents: null);
    if (debt.isPaidOff) {
      final last = debt.lastPaymentDate;
      final stop = last == null
          ? DateTime(base.start.year, base.start.month, base.start.day - 1)
          : _day(last);
      final end = base.end != null && base.end!.isBefore(stop)
          ? base.end
          : stop;
      return (end: end, lastDate: null, lastCents: null);
    }
    if (e.amountCents <= 0) {
      return (end: base.end, lastDate: null, lastCents: null);
    }
    final remaining = debt.remainingCents;
    final count = (remaining + e.amountCents - 1) ~/ e.amountCents;
    final last = e.lastHandledDate;
    final from = last == null
        ? base.start
        : DateTime(last.year, last.month, last.day + 1);
    final dates = base.between(from, DateTime(9999)).take(count).toList();
    if (dates.length < count) {
      return (end: base.end, lastDate: null, lastCents: null);
    }
    return (
      end: dates.last,
      lastDate: dates.last,
      lastCents: remaining - (count - 1) * e.amountCents,
    );
  }

  /// Giorno da cui le scadenze non sono ancora state gestite.
  DateTime get _firstUnhandled {
    final last = expense.lastHandledDate;
    return last == null
        ? rule.start
        : DateTime(last.year, last.month, last.day + 1);
  }

  bool _handled(DateTime day) {
    final last = expense.lastHandledDate;
    return last != null && !day.isAfter(_day(last));
  }

  /// Scadenze arrivate (fino a [today] compreso) e non ancora gestite.
  List<DateTime> pendingDates(DateTime today) =>
      endedByDebt ? const [] : rule.between(_firstUnhandled, today).toList();

  /// Prossima scadenza da gestire da [today] in poi (`null` se finita).
  DateTime? nextDue(DateTime today) {
    if (endedByDebt) return null;
    final from = _day(today).isAfter(_firstUnhandled)
        ? _day(today)
        : _firstUnhandled;
    return rule.firstOnOrAfter(from);
  }

  /// `true` se non ci sono più scadenze né da confermare né future.
  bool isEnded(DateTime today) =>
      nextDue(today) == null && pendingDates(today).isEmpty;

  OccurrenceStatus statusOf(DateTime date, DateTime today) {
    final day = _day(date);
    if (recordedAmounts.containsKey(day)) return OccurrenceStatus.recorded;
    if (_handled(day) || endedByDebt) return OccurrenceStatus.notRecorded;
    return day.isAfter(_day(today))
        ? OccurrenceStatus.upcoming
        : OccurrenceStatus.pending;
  }

  /// Importo della scadenza [date]: quello pagato se è registrata,
  /// altrimenti quello previsto (per l'ultima rata di un debito, quanto
  /// resta da restituire).
  int amountOn(DateTime date) {
    final day = _day(date);
    if (recordedAmounts[day] case final paid?) return paid;
    if (_lastDebtCents != null && day == _lastDebtDate) return _lastDebtCents;
    return expense.amountCents;
  }

  /// Costo medio al mese, in centesimi.
  int get monthlyCents =>
      (expense.amountCents * expense.frequency.perMonth).round();

  /// Unisce spese ricorrenti, categorie, conti e spese generate (quelle
  /// senza categoria o conto vengono scartate). Ordinate per prossima
  /// scadenza, quelle finite in fondo.
  static List<RecurringExpenseItem> combine({
    required List<RecurringExpenseEntity> expenses,
    required List<CategoryEntity> categories,
    required List<AccountEntity> accounts,
    Map<int, Map<DateTime, int>> recordedAmounts = const {},
    List<DebtSummary> debts = const [],
    required DateTime today,
  }) {
    final cats = {for (final c in categories) c.id: c};
    final accs = {for (final a in accounts) a.id: a};
    final debtById = {for (final d in debts) d.id: d};
    final items = [
      for (final e in expenses)
        if (cats[e.categoryId] case final category?)
          if (accs[e.accountId] case final account?)
            RecurringExpenseItem(
              expense: e,
              category: category,
              account: account,
              recordedAmounts: {
                for (final MapEntry(:key, :value)
                    in (recordedAmounts[e.id] ?? const <DateTime, int>{})
                        .entries)
                  _day(key): value,
              },
              debt: debtById[e.debtId],
            ),
    ];
    DateTime key(RecurringExpenseItem i) =>
        i.pendingDates(today).firstOrNull ?? i.nextDue(today) ?? DateTime(9999);
    items.sort((a, b) {
      final c = key(a).compareTo(key(b));
      return c != 0 ? c : a.expense.name.compareTo(b.expense.name);
    });
    return items;
  }
}

/// Una scadenza di una spesa ricorrente.
class RecurringOccurrence {
  const RecurringOccurrence(this.item, this.date, this.status);

  final RecurringExpenseItem item;
  final DateTime date;
  final OccurrenceStatus status;

  /// Importo pagato se registrata, altrimenti quello previsto.
  int get amountCents => item.amountOn(date);
}

/// Scadenze di tutte le spese dal giorno [from] al giorno [to] compresi,
/// in ordine di data.
List<RecurringOccurrence> occurrencesBetween(
  List<RecurringExpenseItem> items,
  DateTime from,
  DateTime to, {
  required DateTime today,
}) {
  final result = [
    for (final i in items)
      for (final d in i.rule.between(from, to))
        RecurringOccurrence(i, d, i.statusOf(d, today)),
  ];
  result.sort((a, b) {
    final c = a.date.compareTo(b.date);
    return c != 0 ? c : a.item.expense.name.compareTo(b.item.expense.name);
  });
  return result;
}

/// Scadenze del mese di [month], giorno per giorno (solo i giorni con
/// almeno una scadenza).
Map<DateTime, List<RecurringOccurrence>> calendarMonth(
  List<RecurringExpenseItem> items,
  DateTime month, {
  required DateTime today,
}) {
  final result = <DateTime, List<RecurringOccurrence>>{};
  for (final o in occurrencesBetween(
    items,
    DateTime(month.year, month.month),
    DateTime(month.year, month.month + 1, 0),
    today: today,
  )) {
    (result[o.date] ??= []).add(o);
  }
  return result;
}

/// Scadenze arrivate e non ancora registrate, dalla più vecchia.
List<RecurringOccurrence> pendingOccurrences(
  List<RecurringExpenseItem> items,
  DateTime today,
) {
  final result = [
    for (final i in items)
      for (final d in i.pendingDates(today))
        RecurringOccurrence(i, d, OccurrenceStatus.pending),
  ];
  result.sort((a, b) => a.date.compareTo(b.date));
  return result;
}

/// Scadenze future da domani a [days] giorni da [today].
List<RecurringOccurrence> upcomingOccurrences(
  List<RecurringExpenseItem> items,
  DateTime today, {
  int days = 30,
}) {
  final from = DateTime(today.year, today.month, today.day + 1);
  return occurrencesBetween(
    items,
    from,
    DateTime(today.year, today.month, today.day + days),
    today: today,
  ).where((o) => o.status == OccurrenceStatus.upcoming).toList();
}

/// Costo medio al mese delle spese ricorrenti ancora attive, in centesimi.
int monthlyRecurringCents(List<RecurringExpenseItem> items, DateTime today) =>
    items
        .where((i) => !i.isEnded(today))
        .fold(0, (sum, i) => sum + i.monthlyCents);

/// "oggi", "domani", "tra 3 giorni" rispetto a [today].
String dueLabel(DateTime date, DateTime today) {
  final days = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (days) {
    0 => l10n.todayLower,
    1 => l10n.tomorrowLower,
    -1 => l10n.yesterdayLower,
    > 1 => l10n.inDays(days),
    _ => l10n.daysAgo(-days),
  };
}

// -----------------------------------------------------------------------------
// Promemoria
// -----------------------------------------------------------------------------

/// Ora del giorno in cui arrivano i promemoria.
const kReminderHour = 9;

/// Id delle notifiche dei promemoria: da qui in su (lontano da quelli dei
/// budget).
const kReminderIdBase = 1000000;

/// Una notifica da programmare per una scadenza.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.when,
    required this.dueDate,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime when;
  final DateTime dueDate;
  final String title;
  final String body;
}

/// Testo di un promemoria, senza importi (le notifiche si vedono anche a
/// telefono bloccato).
String reminderMessage(String name, DateTime dueDate, int daysBefore) {
  final when = switch (daysBefore) {
    0 => l10n.dueToday,
    1 => l10n.dueTomorrow,
    _ => l10n.dueInDays(daysBefore),
  };
  return '$name: $when (${formatWeekday(dueDate)} ${formatShortDate(dueDate)}).';
}

/// Notifiche da programmare dopo [now]: per ogni spesa con il promemoria,
/// le prossime [perExpense] scadenze non ancora gestite; in tutto al massimo
/// [max] (le più vicine), perché iOS ne tiene in coda solo 64.
List<PlannedReminder> planReminders(
  List<RecurringExpenseItem> items,
  DateTime now, {
  int perExpense = 2,
  int max = 40,
}) {
  final today = _day(now);
  final result = <PlannedReminder>[];
  for (final i in items) {
    final daysBefore = i.expense.reminderDaysBefore;
    if (daysBefore == null) continue;
    var k = 0;
    for (final d in i.rule.between(
      today,
      DateTime(today.year + 1, today.month, today.day + daysBefore + 7),
    )) {
      if (k >= perExpense) break;
      if (i.statusOf(d, today) != OccurrenceStatus.upcoming &&
          i.statusOf(d, today) != OccurrenceStatus.pending) {
        continue;
      }
      final when = DateTime(d.year, d.month, d.day - daysBefore, kReminderHour);
      if (!when.isAfter(now)) continue;
      result.add(
        PlannedReminder(
          id: kReminderIdBase + i.id * 10 + k,
          when: when,
          dueDate: d,
          title: l10n.recurringExpenseComing,
          body: reminderMessage(i.expense.name, d, daysBefore),
        ),
      );
      k++;
    }
  }
  result.sort((a, b) => a.when.compareTo(b.when));
  return result.take(max).toList();
}

// -----------------------------------------------------------------------------
// Registrazione automatica
// -----------------------------------------------------------------------------

/// Registra le scadenze arrivate (fino a [today]) delle spese ricorrenti con
/// la registrazione automatica. Restituisce quante spese ha registrato.
/// Per quelle collegate a un debito si ferma quando il debito è saldato, e
/// l'ultima rata è solo quanto resta da restituire.
Future<int> recordDueRecurringExpenses(AppDatabase db, DateTime today) =>
    // Tutto in una transazione: due chiamate ravvicinate (avvio e ritorno
    // in primo piano) non registrano due volte la stessa scadenza.
    db.transaction(() async {
      var count = 0;
      final debts = {
        for (final d in DebtSummary.combine(
          await db.getDebts(),
          await db.getDebtPayments(),
        ))
          d.id: d,
      };
      for (final e in await db.getRecurringExpenses()) {
        if (!e.autoRecord) continue;
        final last = e.lastHandledDate;
        final from = last == null
            ? e.startDate
            : DateTime(last.year, last.month, last.day + 1);
        var remaining = debts[e.debtId]?.remainingCents;
        for (final d in RecurrenceRule.of(e).between(from, today)) {
          if (remaining != null && remaining <= 0) break;
          final amount = remaining != null && remaining < e.amountCents
              ? remaining
              : e.amountCents;
          await db.recordRecurringOccurrence(e, d, amountCents: amount);
          if (remaining != null) remaining -= amount;
          count++;
        }
      }
      return count;
    });

// -----------------------------------------------------------------------------
// Riepilogo per Siri
// -----------------------------------------------------------------------------

/// Mesi coperti dal riepilogo per Siri, a partire da quello in corso: se
/// l'app non viene aperta per un po', Siri ha comunque i dati del mese dopo.
const kSiriSummaryMonths = 3;

/// Riepilogo delle scadenze letto dal comando Siri "spese previste"
/// (`ios/Runner/ExpenseIntents.swift`), che non può leggere il database.
/// Contiene tutte le scadenze dal primo giorno del mese di [today] per
/// [kSiriSummaryMonths] mesi. Lo stato è quello di [today]: Siri considera
/// "da pagare" le scadenze `pending` e `upcoming`, anche quando nel
/// frattempo la data è passata.
Map<String, Object?> siriSummaryJson(
  List<RecurringExpenseItem> items,
  DateTime today,
) {
  String date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final occurrences = occurrencesBetween(
    items,
    DateTime(today.year, today.month),
    DateTime(today.year, today.month + kSiriSummaryMonths, 0),
    today: today,
  );
  return {
    'version': 1,
    'generated_at': today.toIso8601String(),
    'items': [
      for (final o in occurrences)
        {
          'date': date(o.date),
          'name': o.item.expense.name,
          'amount_cents': o.amountCents,
          'status': o.status.name,
        },
    ],
  };
}
