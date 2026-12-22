import 'dart:math' as math;

import '../data/app_database.dart';
import '../l10n/l10n.dart';
import 'salary.dart';

/// Stima del netto in busta paga di un lavoratore dipendente del settore
/// privato, con le regole fiscali del [kTaxRulesYear].
///
/// Il calcolo segue la busta paga a regime, su un anno intero di lavoro:
/// contributi INPS a carico del dipendente, IRPEF con le detrazioni per
/// lavoro dipendente e per i familiari a carico, le misure del cuneo
/// fiscale (somma esente fino a 20.000 €, detrazione aggiuntiva fino a
/// 40.000 €), il trattamento integrativo, le addizionali regionale e
/// comunale e l'imposta sostitutiva sul premio di risultato.
///
/// Le regole cambiano ogni anno con la legge di bilancio: quando
/// cambiano, vanno aggiornate le costanti qui sotto e le tabelle in
/// [ItalianRegion].
///
/// Fonti (anno d'imposta 2026): L. 199/2025 (legge di bilancio 2026),
/// L. 207/2024 art. 1 c. 4-9 (cuneo fiscale), TUIR artt. 11, 12, 13 e 51,
/// circolare INPS 6/2026 (fascia pensionabile e massimale), tabelle delle
/// addizionali regionali del Dipartimento delle Finanze.
const kTaxRulesYear = 2026;

/// Scaglioni IRPEF: (limite superiore, aliquota).
const _irpefBrackets = [
  (28000.0, 0.23),
  (50000.0, 0.33),
  (double.infinity, 0.43),
];

/// Contributi INPS a carico del dipendente, in centesimi di punto
/// percentuale (919 = 9,19%).
const kDefaultInpsRate = 919;
const kApprenticeInpsRate = 584;

/// Oltre la prima fascia di retribuzione pensionabile si paga un punto in
/// più (circolare INPS 6/2026).
const _inpsFirstBand = 56224.0;

/// Massimale contributivo 2026 (per chi ha iniziato a lavorare dal 1996).
const _inpsCap = 122295.0;

/// Fringe benefit esenti all'anno: oltre la soglia è tassato tutto.
const _fringeThreshold = 1000.0;
const _fringeThresholdWithChildren = 2000.0;

/// Premio di risultato: imposta sostitutiva e importo massimo agevolato.
const _performanceBonusRate = 0.01;
const _performanceBonusCap = 5000.0;
const _performanceBonusIncomeLimit = 80000.0;

/// Addizionale regionale quando la regione non è indicata: l'aliquota base.
const _baseRegionalRate = 0.0123;

extension ItalianRegionInfo on ItalianRegion {
  String get label => switch (this) {
    ItalianRegion.abruzzo => 'Abruzzo',
    ItalianRegion.basilicata => 'Basilicata',
    ItalianRegion.bolzano => l10n.regionBolzano,
    ItalianRegion.calabria => 'Calabria',
    ItalianRegion.campania => 'Campania',
    ItalianRegion.emiliaRomagna => 'Emilia-Romagna',
    ItalianRegion.friuliVeneziaGiulia => 'Friuli-Venezia Giulia',
    ItalianRegion.lazio => 'Lazio',
    ItalianRegion.liguria => 'Liguria',
    ItalianRegion.lombardia => l10n.regionLombardia,
    ItalianRegion.marche => 'Marche',
    ItalianRegion.molise => 'Molise',
    ItalianRegion.piemonte => l10n.regionPiemonte,
    ItalianRegion.puglia => l10n.regionPuglia,
    ItalianRegion.sardegna => l10n.regionSardegna,
    ItalianRegion.sicilia => l10n.regionSicilia,
    ItalianRegion.toscana => l10n.regionToscana,
    ItalianRegion.trento => l10n.regionTrento,
    ItalianRegion.umbria => 'Umbria',
    ItalianRegion.valleAosta => l10n.regionAosta,
    ItalianRegion.veneto => 'Veneto',
  };
}

/// Le regioni in ordine alfabetico, per i menu.
List<ItalianRegion> get sortedRegions =>
    [...ItalianRegion.values]..sort((a, b) => a.label.compareTo(b.label));

/// Imposta progressiva per scaglioni: [brackets] sono (limite superiore,
/// aliquota).
double _progressive(double income, List<(double, double)> brackets) {
  var tax = 0.0, lower = 0.0;
  for (final (upper, rate) in brackets) {
    if (income <= lower) break;
    tax += (math.min(income, upper) - lower) * rate;
    lower = upper;
  }
  return tax;
}

List<(double, double)> _fourBrackets(double a, double b, double c, double d) =>
    [
      (15000, a / 100),
      (28000, b / 100),
      (50000, c / 100),
      (double.infinity, d / 100),
    ];

/// Addizionale regionale annua su [income] (lo stesso imponibile
/// dell'IRPEF). [children] sono i figli a carico, per le detrazioni di
/// alcune regioni. Senza regione si usa l'aliquota base.
double regionalSurtax(
  ItalianRegion? region,
  double income, {
  int children = 0,
}) {
  if (income <= 0) return 0;
  double flat(double rate) => income * rate / 100;
  double prog(double a, double b, double c, double d) =>
      _progressive(income, _fourBrackets(a, b, c, d));
  final tax = switch (region) {
    null => income * _baseRegionalRate,
    ItalianRegion.abruzzo => prog(1.67, 1.67, 2.87, 3.33),
    ItalianRegion.basilicata => _progressive(income, const [
      (55000, 0.0123),
      (75000, 0.0173),
      (double.infinity, 0.0233),
    ]),
    // Deduzione di 430,50 € (niente addizionale fino a 35.000 €) e di 340 €
    // per figlio a carico, fino a 90.000 €.
    ItalianRegion.bolzano =>
      prog(1.23, 1.23, 1.23, 1.73) -
          (income <= 90000 ? 430.50 + 340 * children : 0),
    ItalianRegion.calabria => flat(1.73),
    ItalianRegion.campania => prog(1.73, 2.96, 3.20, 3.33),
    ItalianRegion.emiliaRomagna => prog(1.33, 1.93, 2.78, 3.33),
    // 0,70% fino a 15.000 €; oltre, 1,23% su tutto il reddito.
    ItalianRegion.friuliVeneziaGiulia => flat(income <= 15000 ? 0.70 : 1.23),
    // Fino a 28.000 € si paga l'1,73%; tra 28.000 e 30.000 € c'è una
    // detrazione di 60 €.
    ItalianRegion.lazio =>
      income <= 28000
          ? flat(1.73)
          : prog(1.73, 3.33, 3.33, 3.33) - (income <= 30000 ? 60 : 0),
    ItalianRegion.liguria => prog(1.23, 1.23, 3.18, 3.23),
    ItalianRegion.lombardia => prog(1.23, 1.58, 1.72, 1.73),
    ItalianRegion.marche => prog(1.23, 1.53, 1.70, 1.73),
    ItalianRegion.molise => prog(2.03, 2.23, 3.63, 3.63),
    ItalianRegion.piemonte => prog(1.62, 2.68, 3.31, 3.33),
    ItalianRegion.puglia => prog(1.33, 2.13, 3.23, 3.33),
    ItalianRegion.sardegna => flat(1.23),
    ItalianRegion.sicilia => flat(1.23),
    ItalianRegion.toscana => prog(1.42, 1.43, 3.32, 3.33),
    // Niente addizionale fino a 30.000 €; detrazione di 246 € per figlio a
    // carico fino a 50.000 €.
    ItalianRegion.trento =>
      income <= 30000
          ? 0.0
          : prog(1.23, 1.23, 1.23, 1.73) -
                (income <= 50000 ? 246 * children : 0),
    ItalianRegion.umbria =>
      prog(1.73, 3.02, 3.12, 3.33) -
          (income > 28000 && income <= 50000 ? 150 : 0),
    ItalianRegion.valleAosta => income <= 15000 ? 0.0 : flat(1.23),
    ItalianRegion.veneto => flat(1.23),
  };
  return math.max(0, tax);
}

/// La situazione fiscale presa dal profilo contrattuale.
class TaxSituation {
  const TaxSituation({
    this.region,
    this.municipalRate = 80,
    this.municipalExemptionCents = 0,
    this.inpsRate = kDefaultInpsRate,
    this.fixedTerm = false,
    this.spouseDependent = false,
    this.childrenUnder21 = 0,
    this.childrenOver21 = 0,
    this.otherDependents = 0,
    this.performanceBonusSubstitute = true,
  });

  factory TaxSituation.fromProfile(SalaryProfileEntity p) => TaxSituation(
    region: p.taxRegion,
    municipalRate: p.municipalRate,
    municipalExemptionCents: p.municipalExemptionCents,
    inpsRate: p.employeeInpsRate ?? defaultInpsRate(p.contractType),
    fixedTerm: p.contractType == ContractType.fixedTerm,
    spouseDependent: p.spouseDependent,
    childrenUnder21: p.childrenUnder21,
    childrenOver21: p.childrenOver21,
    otherDependents: p.otherDependents,
    performanceBonusSubstitute: p.performanceBonusSubstitute,
  );

  final ItalianRegion? region;

  /// Addizionale comunale in centesimi di punto (80 = 0,80%).
  final int municipalRate;

  /// Reddito sotto cui il comune non applica l'addizionale (0 = nessuna
  /// esenzione).
  final int municipalExemptionCents;

  /// Contributi INPS del dipendente in centesimi di punto (919 = 9,19%).
  final int inpsRate;

  /// Tempo determinato: detrazione minima più alta.
  final bool fixedTerm;
  final bool spouseDependent;

  /// Figli a carico sotto i 21 anni: niente detrazione IRPEF (c'è
  /// l'assegno unico), ma contano per la soglia dei fringe benefit e per
  /// alcune addizionali regionali.
  final int childrenUnder21;

  /// Figli a carico dai 21 ai 29 anni: hanno la detrazione IRPEF.
  final int childrenOver21;

  /// Altri familiari a carico (genitori e nonni conviventi).
  final int otherDependents;

  /// Premio di risultato con l'imposta sostitutiva (serve l'accordo
  /// aziendale o territoriale).
  final bool performanceBonusSubstitute;

  int get children => childrenUnder21 + childrenOver21;
}

/// Contributi INPS proposti per il tipo di contratto.
int defaultInpsRate(ContractType type) => type == ContractType.apprenticeship
    ? kApprenticeInpsRate
    : kDefaultInpsRate;

/// Una riga della stima, dal lordo al netto.
enum NetLine {
  gross,
  inps,
  irpef,
  regional,
  municipal,
  substitute,
  cuneo,
  integrativo;

  String get label => switch (this) {
    NetLine.gross => l10n.netGross,
    NetLine.inps => l10n.netInps,
    NetLine.irpef => l10n.netIrpef,
    NetLine.regional => l10n.netRegional,
    NetLine.municipal => l10n.netMunicipal,
    NetLine.substitute => l10n.netSubstitute,
    NetLine.cuneo => l10n.netCuneo,
    NetLine.integrativo => l10n.netIntegrativo,
  };
}

/// Risultato della stima, in centesimi all'anno.
class NetSalaryEstimate {
  NetSalaryEstimate._({
    required this.grossCashCents,
    required this.inpsCents,
    required this.taxableIncomeCents,
    required this.grossIrpefCents,
    required this.employmentDeductionCents,
    required this.familyDeductionCents,
    required this.cuneoDeductionCents,
    required this.irpefCents,
    required this.regionalCents,
    required this.municipalCents,
    required this.substituteTaxCents,
    required this.cuneoBonusCents,
    required this.integrativoCents,
    required this.taxableFringeCents,
    required this.exemptBenefitsCents,
    required this.marginalRate,
    required this.payments,
    required this.fixedNetCents,
  });

  /// Retribuzione pagata in denaro: RAL, bonus, premi e straordinari.
  final int grossCashCents;
  final int inpsCents;

  /// Reddito imponibile IRPEF (lordo meno contributi, con i fringe benefit
  /// oltre la soglia e senza il premio detassato).
  final int taxableIncomeCents;
  final int grossIrpefCents;
  final int employmentDeductionCents;
  final int familyDeductionCents;

  /// Detrazione aggiuntiva del cuneo fiscale (redditi 20.000-40.000 €).
  final int cuneoDeductionCents;

  /// IRPEF dovuta, dopo le detrazioni.
  final int irpefCents;
  final int regionalCents;
  final int municipalCents;

  /// Imposta sostitutiva sul premio di risultato.
  final int substituteTaxCents;

  /// Somma esente del cuneo fiscale (redditi fino a 20.000 €).
  final int cuneoBonusCents;

  /// Trattamento integrativo (ex bonus 100 €).
  final int integrativoCents;

  /// Fringe benefit e auto aziendale tassati perché oltre la soglia.
  final int taxableFringeCents;

  /// Benefit esenti che non arrivano in denaro: buoni pasto, welfare,
  /// fondo pensione, assicurazioni, fringe benefit entro la soglia.
  final int exemptBenefitsCents;

  /// Aliquota IRPEF marginale.
  final double marginalRate;
  final int payments;

  /// Netto annuo delle sole voci fisse, per il netto di una mensilità.
  final int fixedNetCents;

  /// Tasse e contributi trattenuti in tutto.
  int get withheldCents =>
      inpsCents +
      irpefCents +
      regionalCents +
      municipalCents +
      substituteTaxCents;

  /// Netto annuo in denaro.
  int get netCents =>
      grossCashCents - withheldCents + cuneoBonusCents + integrativoCents;

  /// Netto di una mensilità con le sole voci fisse (media: in realtà la
  /// tredicesima ha meno detrazioni e le addizionali sono trattenute da
  /// marzo a novembre).
  int get netPerPaymentCents => (fixedNetCents / payments).round();

  /// Netto in un mese: le mensilità in più, bonus e premi spalmati su 12.
  int get netMonthlyCents => (netCents / 12).round();

  /// Quota del lordo in denaro che resta in tasca.
  double get netRatio => grossCashCents == 0 ? 0 : netCents / grossCashCents;

  /// Le righe dal lordo al netto (positive o negative), senza quelle a zero.
  List<(NetLine, int)> get lines => [
    (NetLine.gross, grossCashCents),
    (NetLine.inps, -inpsCents),
    (NetLine.irpef, -irpefCents),
    (NetLine.regional, -regionalCents),
    (NetLine.municipal, -municipalCents),
    (NetLine.substitute, -substituteTaxCents),
    (NetLine.cuneo, cuneoBonusCents),
    (NetLine.integrativo, integrativoCents),
  ].where((l) => l.$1 == NetLine.gross || l.$2 != 0).toList();

  /// Stima il netto di [summary] con la situazione [tax].
  static NetSalaryEstimate compute(SalarySummary summary, TaxSituation tax) {
    final payments = summary.profile.monthlyPayments;
    final all = _NetCalculation.run(summary.items, payments, tax);
    final fixed = _NetCalculation.run(
      [
        for (final i in summary.items)
          if (i.kind.isFixed) i,
      ],
      payments,
      tax,
    );
    int c(double euros) => (euros * 100).round();
    return NetSalaryEstimate._(
      grossCashCents: c(all.grossCash),
      inpsCents: c(all.inps),
      taxableIncomeCents: c(all.income),
      grossIrpefCents: c(all.grossIrpef),
      employmentDeductionCents: c(all.workDeduction),
      familyDeductionCents: c(all.familyDeduction),
      cuneoDeductionCents: c(all.cuneoExtraDeduction),
      irpefCents: c(all.irpef),
      regionalCents: c(all.regional),
      municipalCents: c(all.municipal),
      substituteTaxCents: c(all.substituteTax),
      cuneoBonusCents: c(all.cuneoExempt),
      integrativoCents: c(all.integrativo),
      taxableFringeCents: c(all.taxableFringe),
      exemptBenefitsCents: c(all.exemptBenefits),
      marginalRate: all.marginalRate,
      payments: payments,
      fixedNetCents: c(fixed.net),
    );
  }
}

/// Detrazione per lavoro dipendente (art. 13 TUIR), su un anno intero.
double employmentDeduction(double income, {bool fixedTerm = false}) {
  if (income <= 0) return 0;
  double d;
  if (income <= 15000) {
    d = math.max(1955, fixedTerm ? 1380 : 690);
  } else if (income <= 28000) {
    d = 1910 + 1190 * (28000 - income) / 13000;
  } else if (income <= 50000) {
    d = 1910 * (50000 - income) / 22000;
  } else {
    d = 0;
  }
  if (income > 25000 && income <= 35000) d += 65;
  return d;
}

/// Detrazione per il coniuge a carico (art. 12 TUIR).
double spouseDeduction(double income) {
  if (income <= 15000) return 800 - 110 * income / 15000;
  if (income <= 40000) {
    var d = 690.0;
    if (income > 29000 && income <= 29200) d += 10;
    if (income > 29200 && income <= 34700) d += 20;
    if (income > 34700 && income <= 35000) d += 30;
    if (income > 35000 && income <= 35100) d += 20;
    if (income > 35100 && income <= 35200) d += 10;
    return d;
  }
  if (income <= 80000) return 690 * (80000 - income) / 40000;
  return 0;
}

/// Detrazione per [n] figli a carico dai 21 ai 29 anni: 950 € ciascuno,
/// che scendono col reddito fino a 95.000 € (+15.000 € per ogni figlio
/// dopo il primo).
double childrenDeduction(double income, int n) {
  if (n <= 0) return 0;
  final limit = 95000.0 + 15000 * (n - 1);
  final ratio = (limit - income) / limit;
  return ratio <= 0 ? 0 : n * 950 * math.min(1, ratio);
}

/// Detrazione per [n] altri familiari a carico: 750 € ciascuno, che
/// scendono col reddito fino a 80.000 €.
double otherDependentsDeduction(double income, int n) {
  if (n <= 0 || income >= 80000) return 0;
  return n * 750 * (80000 - income) / 80000;
}

/// Somma esente del cuneo fiscale: una percentuale del reddito di lavoro
/// dipendente fino a 20.000 €.
double cuneoBonus(double income) {
  if (income <= 0 || income > 20000) return 0;
  final rate = income <= 8500
      ? 0.071
      : income <= 15000
      ? 0.053
      : 0.048;
  return income * rate;
}

/// Detrazione aggiuntiva del cuneo fiscale: 1.000 € tra 20.000 e 32.000 €,
/// che scende a zero a 40.000 €.
double cuneoDeduction(double income) {
  if (income <= 20000 || income > 40000) return 0;
  if (income <= 32000) return 1000;
  return 1000 * (40000 - income) / 8000;
}

class _NetCalculation {
  _NetCalculation._();

  double grossCash = 0;
  double inps = 0;
  double income = 0;
  double grossIrpef = 0;
  double workDeduction = 0;
  double familyDeduction = 0;
  double cuneoExtraDeduction = 0;
  double irpef = 0;
  double regional = 0;
  double municipal = 0;
  double substituteTax = 0;
  double cuneoExempt = 0;
  double integrativo = 0;
  double taxableFringe = 0;
  double exemptBenefits = 0;
  double marginalRate = 0;

  double get net =>
      grossCash -
      inps -
      irpef -
      regional -
      municipal -
      substituteTax +
      cuneoExempt +
      integrativo;

  static _NetCalculation run(
    List<SalaryItemEntity> items,
    int payments,
    TaxSituation tax,
  ) {
    final r = _NetCalculation._();
    var cash = 0.0, premium = 0.0, fringe = 0.0, exempt = 0.0;
    for (final item in items) {
      final euros = annualCents(item, payments) / 100;
      switch (item.kind) {
        case SalaryItemKind.basePay ||
            SalaryItemKind.contingency ||
            SalaryItemKind.superminimum ||
            SalaryItemKind.seniority ||
            SalaryItemKind.otherFixed ||
            SalaryItemKind.bonus ||
            SalaryItemKind.overtime:
          cash += euros;
        case SalaryItemKind.performanceBonus:
          premium += euros;
        case SalaryItemKind.fringeBenefit || SalaryItemKind.companyCar:
          fringe += euros;
        // Buoni pasto (elettronici fino a 10 € al giorno), welfare, fondo
        // pensione (entro 5.164,57 €), assicurazioni sanitarie e altri
        // benefit: esenti e non pagati in denaro.
        case SalaryItemKind.mealVouchers ||
            SalaryItemKind.welfare ||
            SalaryItemKind.pensionFund ||
            SalaryItemKind.insurance ||
            SalaryItemKind.otherBenefit:
          exempt += euros;
      }
    }

    // Fringe benefit: oltre la soglia è imponibile tutto, non solo
    // l'eccedenza.
    final threshold = tax.children > 0
        ? _fringeThresholdWithChildren
        : _fringeThreshold;
    if (fringe > threshold) {
      r.taxableFringe = fringe;
    } else {
      exempt += fringe;
    }
    r.exemptBenefits = exempt;
    r.grossCash = cash + premium;

    // Contributi: sul lordo, premio compreso, fino al massimale.
    final base = math.min(r.grossCash + r.taxableFringe, _inpsCap);
    r.inps =
        base * tax.inpsRate / 10000 + math.max(0, base - _inpsFirstBand) * 0.01;
    final inpsRatio = base == 0 ? 0 : r.inps / base;

    // Premio di risultato: imposta sostitutiva fino a 5.000 €, se il
    // reddito non supera 80.000 € (si usa quello dell'anno come stima di
    // quello precedente). Il resto è tassato come il lordo.
    var detaxed = 0.0;
    final estimatedIncome = (r.grossCash + r.taxableFringe) * (1 - inpsRatio);
    if (tax.performanceBonusSubstitute &&
        estimatedIncome <= _performanceBonusIncomeLimit) {
      detaxed = math.min(premium, _performanceBonusCap);
    }
    final detaxedNet = detaxed * (1 - inpsRatio);
    r.substituteTax = detaxedNet * _performanceBonusRate;

    final income = math.max(
      0.0,
      (r.grossCash + r.taxableFringe) * (1 - inpsRatio) - detaxedNet,
    );
    r.income = income;
    if (income <= 0) return r;

    r.grossIrpef = _progressive(income, _irpefBrackets);
    r.marginalRate = _irpefBrackets.firstWhere((b) => income <= b.$1).$2;
    r.workDeduction = employmentDeduction(income, fixedTerm: tax.fixedTerm);
    r.familyDeduction =
        (tax.spouseDependent ? spouseDeduction(income) : 0) +
        childrenDeduction(income, tax.childrenOver21) +
        otherDependentsDeduction(income, tax.otherDependents);
    r.cuneoExtraDeduction = cuneoDeduction(income);
    r.irpef = math.max(
      0,
      r.grossIrpef -
          r.workDeduction -
          r.familyDeduction -
          r.cuneoExtraDeduction,
    );
    // La somma del cuneo fiscale non è tassata: si aggiunge al netto.
    r.cuneoExempt = cuneoBonus(income);

    // Trattamento integrativo: fino a 15.000 € se l'imposta supera la
    // detrazione per lavoro (meno 75 €); tra 15.000 e 28.000 € se le
    // detrazioni superano l'imposta, per la differenza.
    if (income <= 15000) {
      if (r.grossIrpef > r.workDeduction - 75) r.integrativo = 1200;
    } else if (income <= 28000) {
      final excess = r.workDeduction + r.familyDeduction - r.grossIrpef;
      if (excess > 0) r.integrativo = math.min(1200, excess);
    }

    r.regional = regionalSurtax(tax.region, income, children: tax.children);
    final exemption = tax.municipalExemptionCents / 100;
    r.municipal = exemption > 0 && income <= exemption
        ? 0
        : income * tax.municipalRate / 10000;
    return r;
  }
}
