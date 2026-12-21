import '../data/app_database.dart';
import '../data/models.dart';

extension ContractTypeInfo on ContractType {
  String get label => switch (this) {
    ContractType.permanent => 'Tempo indeterminato',
    ContractType.fixedTerm => 'Tempo determinato',
    ContractType.apprenticeship => 'Apprendistato',
    ContractType.other => 'Altro',
  };
}

extension SalaryItemKindInfo on SalaryItemKind {
  /// Nome della voce.
  String get label => switch (this) {
    SalaryItemKind.basePay => 'Paga base',
    SalaryItemKind.contingency => 'Contingenza',
    SalaryItemKind.superminimum => 'Superminimo',
    SalaryItemKind.seniority => 'Scatti di anzianità',
    SalaryItemKind.otherFixed => 'Altra voce fissa',
    SalaryItemKind.bonus => 'Bonus',
    SalaryItemKind.performanceBonus => 'Premio di risultato',
    SalaryItemKind.mealVouchers => 'Buoni pasto',
    SalaryItemKind.welfare => 'Welfare aziendale',
    SalaryItemKind.fringeBenefit => 'Fringe benefit',
    SalaryItemKind.companyCar => 'Auto aziendale',
    SalaryItemKind.pensionFund => 'Fondo pensione (azienda)',
    SalaryItemKind.insurance => 'Assicurazioni',
    SalaryItemKind.overtime => 'Straordinari medi',
    SalaryItemKind.otherBenefit => 'Altro',
  };

  /// Spiegazione breve, mostrata scegliendo la voce.
  String get hint => switch (this) {
    SalaryItemKind.basePay => 'Minimo tabellare del CCNL per il tuo livello.',
    SalaryItemKind.contingency => 'Indennità di contingenza ed EDR.',
    SalaryItemKind.superminimum =>
      'Parte concordata con l\'azienda oltre il minimo del contratto.',
    SalaryItemKind.seniority => 'Gli aumenti maturati con l\'anzianità.',
    SalaryItemKind.otherFixed =>
      'Altre voci fisse in busta paga (indennità di funzione…).',
    SalaryItemKind.bonus => 'Bonus e una tantum, al lordo.',
    SalaryItemKind.performanceBonus =>
      'Premio di produttività, spesso detassato.',
    SalaryItemKind.mealVouchers =>
      'Valore dei buoni pasto ricevuti in un anno.',
    SalaryItemKind.welfare =>
      'Credito welfare da spendere in servizi e rimborsi.',
    SalaryItemKind.fringeBenefit =>
      'Beni e servizi pagati dall\'azienda (bollette, affitto…).',
    SalaryItemKind.companyCar => 'Valore dell\'auto aziendale a uso promiscuo.',
    SalaryItemKind.pensionFund => 'Contributo dell\'azienda al fondo pensione.',
    SalaryItemKind.insurance => 'Polizze sanitarie, vita o infortuni.',
    SalaryItemKind.overtime => 'Quanto prendi in media di straordinari.',
    SalaryItemKind.otherBenefit => 'Qualsiasi altro beneficio.',
  };

  /// `true` per le voci fisse che formano la RAL; le altre si aggiungono
  /// per la RAT.
  bool get isFixed => index <= SalaryItemKind.otherFixed.index;

  /// Frequenza proposta aggiungendo la voce.
  SalaryItemFrequency get defaultFrequency => isFixed
      ? SalaryItemFrequency.perPayment
      : this == SalaryItemKind.overtime
      ? SalaryItemFrequency.monthly
      : SalaryItemFrequency.yearly;
}

extension SalaryItemFrequencyInfo on SalaryItemFrequency {
  String get label => switch (this) {
    SalaryItemFrequency.perPayment => 'A mensilità',
    SalaryItemFrequency.monthly => 'Al mese',
    SalaryItemFrequency.yearly => 'All\'anno',
  };

  /// Suffisso per l'importo: "a mensilità", "al mese", "all'anno".
  String get suffix => switch (this) {
    SalaryItemFrequency.perPayment => 'a mensilità',
    SalaryItemFrequency.monthly => 'al mese',
    SalaryItemFrequency.yearly => 'all\'anno',
  };
}

/// Mensilità tra cui scegliere.
const kMonthlyPaymentOptions = [12, 13, 14, 15, 16];

/// Importo annuo di una voce, con [monthlyPayments] mensilità.
int annualCents(SalaryItemEntity item, int monthlyPayments) =>
    switch (item.frequency) {
      SalaryItemFrequency.perPayment => item.amountCents * monthlyPayments,
      SalaryItemFrequency.monthly => item.amountCents * 12,
      SalaryItemFrequency.yearly => item.amountCents,
    };

/// Una voce con il suo valore annuo e la quota sulla RAT.
class SalaryItemTotal {
  const SalaryItemTotal({
    required this.item,
    required this.annualCents,
    required this.share,
  });

  final SalaryItemEntity item;
  final int annualCents;

  /// Quota sulla RAT (0..1).
  final double share;

  SalaryItemKind get kind => item.kind;

  /// Descrizione scelta o, se manca, il nome della voce.
  String get title =>
      item.label.trim().isEmpty ? item.kind.label : item.label.trim();
}

/// Un profilo contrattuale con le sue voci e i totali: RAL (retribuzione
/// annua lorda, le voci fisse) e RAT (retribuzione annua totale: la RAL più
/// voci variabili e benefit).
class SalarySummary {
  SalarySummary({required this.profile, required List<SalaryItemEntity> items})
    : items = List.unmodifiable(items) {
    final payments = profile.monthlyPayments;
    var ral = 0, extras = 0;
    for (final i in items) {
      final cents = annualCents(i, payments);
      if (i.kind.isFixed) {
        ral += cents;
      } else {
        extras += cents;
      }
    }
    ralCents = ral;
    extrasCents = extras;
  }

  final SalaryProfileEntity profile;

  /// Voci nell'ordine scelto.
  final List<SalaryItemEntity> items;

  late final int ralCents;

  /// Voci variabili e benefit, all'anno.
  late final int extrasCents;

  int get id => profile.id;
  DateTime get validFrom => profile.validFrom;
  int get ratCents => ralCents + extrasCents;

  /// Lordo di una mensilità (le voci fisse pagate a ogni mensilità e quelle
  /// mensili).
  int get monthlyGrossCents => items
      .where((i) => i.kind.isFixed)
      .fold(
        0,
        (s, i) =>
            s +
            switch (i.frequency) {
              SalaryItemFrequency.perPayment ||
              SalaryItemFrequency.monthly => i.amountCents,
              SalaryItemFrequency.yearly => 0,
            },
      );

  bool get isPartTime =>
      profile.partTimePercent > 0 && profile.partTimePercent < 100;

  /// RAL riportata al tempo pieno (uguale alla RAL se non è part-time).
  int get fullTimeRalCents => isPartTime
      ? (ralCents * 100 / profile.partTimePercent).round()
      : ralCents;

  /// Titolo: il datore di lavoro, o il CCNL e il livello.
  String get title {
    final employer = profile.employer.trim();
    if (employer.isNotEmpty) return employer;
    final parts = [
      if (profile.ccnl.trim().isNotEmpty) 'CCNL ${profile.ccnl.trim()}',
      if (profile.level.trim().isNotEmpty) 'livello ${profile.level.trim()}',
    ];
    return parts.isEmpty ? 'Il mio contratto' : parts.join(', ');
  }

  List<SalaryItemTotal> _totals(bool fixed) {
    final rat = ratCents;
    return [
      for (final i in items)
        if (i.kind.isFixed == fixed)
          () {
            final cents = annualCents(i, profile.monthlyPayments);
            return SalaryItemTotal(
              item: i,
              annualCents: cents,
              share: rat == 0 ? 0 : cents / rat,
            );
          }(),
    ];
  }

  /// Voci della RAL, nell'ordine scelto.
  List<SalaryItemTotal> get fixedItems => _totals(true);

  /// Voci variabili e benefit, nell'ordine scelto.
  List<SalaryItemTotal> get extraItems => _totals(false);

  /// Tutte le voci per la ripartizione della RAT, dalla più grande.
  List<SalaryItemTotal> get breakdown =>
      [...fixedItems, ...extraItems].where((t) => t.annualCents > 0).toList()
        ..sort((a, b) => b.annualCents.compareTo(a.annualCents));

  /// Anni interi di anzianità a [today] (`null` senza data di assunzione).
  int? seniorityYears(DateTime today) {
    final hired = profile.hireDate;
    if (hired == null || hired.isAfter(today)) return null;
    var years = today.year - hired.year;
    if (today.month < hired.month ||
        (today.month == hired.month && today.day < hired.day)) {
      years--;
    }
    return years;
  }

  /// Unisce profili e voci, dal profilo più recente.
  static List<SalarySummary> combine(
    List<SalaryProfileEntity> profiles,
    List<SalaryItemEntity> items,
  ) {
    final byProfile = <int, List<SalaryItemEntity>>{};
    for (final i in items) {
      (byProfile[i.profileId] ??= []).add(i);
    }
    final result = [
      for (final p in profiles)
        SalarySummary(profile: p, items: byProfile[p.id] ?? const []),
    ];
    result.sort((a, b) {
      final c = b.validFrom.compareTo(a.validFrom);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
    return result;
  }
}

/// Profilo in vigore a [today]: il più recente già iniziato o, se sono tutti
/// futuri, il primo che inizierà. [history] è dal più recente.
SalarySummary? currentSalary(List<SalarySummary> history, DateTime today) {
  if (history.isEmpty) return null;
  final day = DateTime(today.year, today.month, today.day);
  return history.where((s) => !s.validFrom.isAfter(day)).firstOrNull ??
      history.last;
}

/// Il profilo prima di [summary] nello storico (dal più recente), `null`
/// se è il primo.
SalarySummary? previousSalary(
  List<SalarySummary> history,
  SalarySummary summary,
) {
  final i = history.indexWhere((s) => s.id == summary.id);
  return i < 0 || i + 1 >= history.length ? null : history[i + 1];
}

/// Variazione percentuale da [before] ad [after]; `null` se [before] è 0.
double? changeRatio(int before, int after) =>
    before == 0 ? null : (after - before) / before;

/// `true` per le categorie di entrata in cui si registra lo stipendio
/// ("Stipendio", "Salario", "Busta paga"…).
bool isSalaryCategory(CategoryEntity c) {
  if (c.type != TxType.income) return false;
  final name = c.name.toLowerCase();
  return name.contains('stipend') ||
      name.contains('salari') ||
      name.contains('busta paga');
}

/// Stipendi registrati in un mese.
class ReceivedSalaryMonth {
  const ReceivedSalaryMonth(this.month, this.cents);

  /// Primo giorno del mese.
  final DateTime month;
  final int cents;
}

/// Stipendi registrati negli ultimi [months] mesi (mese in corso compreso),
/// dal più vecchio, sommando le entrate delle categorie dello stipendio
/// (vedi [isSalaryCategory]).
List<ReceivedSalaryMonth> receivedSalaryByMonth(
  List<TransactionWithCategory> transactions,
  DateTime today, {
  int months = 12,
}) {
  final first = DateTime(today.year, today.month - months + 1);
  final totals = <DateTime, int>{};
  for (final t in transactions) {
    if (!isSalaryCategory(t.category)) continue;
    final m = DateTime(t.tx.date.year, t.tx.date.month);
    if (m.isBefore(first) || m.isAfter(today)) continue;
    totals[m] = (totals[m] ?? 0) + t.tx.amountCents;
  }
  return [
    for (var i = 0; i < months; i++)
      () {
        final m = DateTime(first.year, first.month + i);
        return ReceivedSalaryMonth(m, totals[m] ?? 0);
      }(),
  ];
}
