import 'dart:math' as math;

import '../core/utils/formatters.dart';
import '../data/app_database.dart';

extension RecurrenceFrequencyInfo on RecurrenceFrequency {
  /// Etichetta per l'elenco delle scelte ("Ogni mese").
  String get label => switch (this) {
    RecurrenceFrequency.weekly => 'Ogni settimana',
    RecurrenceFrequency.monthly => 'Ogni mese',
    RecurrenceFrequency.bimonthly => 'Ogni 2 mesi',
    RecurrenceFrequency.quarterly => 'Ogni 3 mesi',
    RecurrenceFrequency.semiannual => 'Ogni 6 mesi',
    RecurrenceFrequency.yearly => 'Ogni anno',
  };

  /// Etichetta breve ("Mensile").
  String get shortLabel => switch (this) {
    RecurrenceFrequency.weekly => 'Settimanale',
    RecurrenceFrequency.monthly => 'Mensile',
    RecurrenceFrequency.bimonthly => 'Bimestrale',
    RecurrenceFrequency.quarterly => 'Trimestrale',
    RecurrenceFrequency.semiannual => 'Semestrale',
    RecurrenceFrequency.yearly => 'Annuale',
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
  0 => 'Il giorno stesso',
  1 => '1 giorno prima',
  7 => 'Una settimana prima',
  _ => '$daysBefore giorni prima',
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

/// Una spesa ricorrente con categoria, conto e spese già generate.
class RecurringExpenseItem {
  RecurringExpenseItem({
    required this.expense,
    required this.category,
    required this.account,
    this.recordedAmounts = const {},
  }) : rule = RecurrenceRule.of(expense);

  final RecurringExpenseEntity expense;
  final CategoryEntity category;
  final AccountEntity account;

  /// Spese generate da questa spesa ricorrente: giorno -> importo pagato.
  final Map<DateTime, int> recordedAmounts;
  final RecurrenceRule rule;

  int get id => expense.id;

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
      rule.between(_firstUnhandled, today).toList();

  /// Prossima scadenza da gestire da [today] in poi (`null` se finita).
  DateTime? nextDue(DateTime today) {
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
    if (_handled(day)) return OccurrenceStatus.notRecorded;
    return day.isAfter(_day(today))
        ? OccurrenceStatus.upcoming
        : OccurrenceStatus.pending;
  }

  /// Importo della scadenza [date]: quello pagato se è registrata,
  /// altrimenti quello previsto.
  int amountOn(DateTime date) =>
      recordedAmounts[_day(date)] ?? expense.amountCents;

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
    required DateTime today,
  }) {
    final cats = {for (final c in categories) c.id: c};
    final accs = {for (final a in accounts) a.id: a};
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
    0 => 'oggi',
    1 => 'domani',
    -1 => 'ieri',
    > 1 => 'tra $days giorni',
    _ => '${-days} giorni fa',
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
    0 => 'scade oggi',
    1 => 'scade domani',
    _ => 'scade tra $daysBefore giorni',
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
          title: 'Spesa ricorrente in arrivo',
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
Future<int> recordDueRecurringExpenses(AppDatabase db, DateTime today) =>
    // Tutto in una transazione: due chiamate ravvicinate (avvio e ritorno
    // in primo piano) non registrano due volte la stessa scadenza.
    db.transaction(() async {
      var count = 0;
      for (final e in await db.getRecurringExpenses()) {
        if (!e.autoRecord) continue;
        final last = e.lastHandledDate;
        final from = last == null
            ? e.startDate
            : DateTime(last.year, last.month, last.day + 1);
        for (final d in RecurrenceRule.of(e).between(from, today)) {
          await db.recordRecurringOccurrence(e, d);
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
