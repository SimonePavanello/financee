import 'package:financee/data/app_database.dart';
import 'package:financee/domain/net_salary.dart';
import 'package:financee/domain/salary.dart';
import 'package:test/test.dart';

SalarySummary _summary(
  List<(SalaryItemKind, double)> items, {
  int payments = 13,
}) => SalarySummary(
  profile: SalaryProfileEntity(
    id: 1,
    employer: '',
    ccnl: '',
    level: '',
    contractType: ContractType.permanent,
    monthlyPayments: payments,
    partTimePercent: 100,
    validFrom: DateTime(2026),
    note: '',
    createdAt: DateTime(2026),
    municipalRate: 80,
    municipalExemptionCents: 0,
    spouseDependent: false,
    childrenUnder21: 0,
    childrenOver21: 0,
    otherDependents: 0,
    performanceBonusSubstitute: true,
  ),
  items: [
    for (final (i, (kind, euros)) in items.indexed)
      SalaryItemEntity(
        id: i + 1,
        profileId: 1,
        kind: kind,
        label: '',
        amountCents: (euros * 100).round(),
        frequency: SalaryItemFrequency.yearly,
        sortOrder: i,
      ),
  ],
);

/// Centesimi da euro, arrotondati.
int _c(double euros) => (euros * 100).round();

void main() {
  group('NetSalaryEstimate', () {
    test('RAL 30.000 in Lombardia', () {
      final e = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 30000)]),
        const TaxSituation(region: ItalianRegion.lombardia),
      );
      expect(e.grossCashCents, _c(30000));
      expect(e.inpsCents, _c(2757));
      expect(e.taxableIncomeCents, _c(27243));
      expect(e.grossIrpefCents, _c(6265.89));
      // 1.910 + 1.190 × 757 / 13.000, più 65 € tra 25.000 e 35.000.
      expect(e.employmentDeductionCents, _c(1910 + 1190 * 757 / 13000 + 65));
      expect(e.cuneoDeductionCents, _c(1000));
      expect(e.irpefCents, _c(6265.89 - 1910 - 1190 * 757 / 13000 - 65 - 1000));
      expect(e.integrativoCents, 0);
      expect(e.cuneoBonusCents, 0);
      expect(e.regionalCents, _c(184.5 + 12243 * 0.0158));
      expect(e.municipalCents, _c(27243 * 0.008));
      expect(e.netCents, closeTo(_c(23425.52), 2));
      expect(e.marginalRate, 0.23);
      // Solo voci fisse: il netto della mensilità è il netto diviso 13.
      expect(e.netPerPaymentCents, (e.netCents / 13).round());
    });

    test('redditi bassi: somma del cuneo e trattamento integrativo', () {
      final e = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 14000)]),
        const TaxSituation(municipalRate: 0),
      );
      expect(e.taxableIncomeCents, _c(12713.4));
      expect(e.irpefCents, _c(2924.082 - 1955));
      expect(e.cuneoBonusCents, _c(12713.4 * 0.053));
      expect(e.integrativoCents, _c(1200));
      // Senza regione: aliquota base 1,23%.
      expect(e.regionalCents, _c(12713.4 * 0.0123));
      expect(e.municipalCents, 0);
      expect(e.netCents, closeTo(_c(13461.76), 2));
    });

    test('esenzione dell\'addizionale comunale', () {
      final e = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 14000)]),
        const TaxSituation(municipalExemptionCents: 1500000),
      );
      expect(e.municipalCents, 0);
    });

    test('fringe benefit: oltre la soglia è tassato tutto', () {
      final items = [
        (SalaryItemKind.basePay, 30000.0),
        (SalaryItemKind.fringeBenefit, 1500.0),
      ];
      final over = NetSalaryEstimate.compute(
        _summary(items),
        const TaxSituation(),
      );
      expect(over.taxableFringeCents, _c(1500));
      expect(over.taxableIncomeCents, _c(31500 * (1 - 0.0919)));
      // Con figli a carico la soglia è 2.000 €.
      final withChild = NetSalaryEstimate.compute(
        _summary(items),
        const TaxSituation(childrenUnder21: 1),
      );
      expect(withChild.taxableFringeCents, 0);
      expect(withChild.exemptBenefitsCents, _c(1500));
      expect(withChild.netCents, greaterThan(over.netCents));
    });

    test('premio di risultato con imposta sostitutiva dell\'1%', () {
      final base = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 30000)]),
        const TaxSituation(),
      );
      final e = NetSalaryEstimate.compute(
        _summary([
          (SalaryItemKind.basePay, 30000),
          (SalaryItemKind.performanceBonus, 3000),
        ]),
        const TaxSituation(),
      );
      expect(e.taxableIncomeCents, base.taxableIncomeCents);
      expect(e.substituteTaxCents, _c(3000 * 0.9081 * 0.01));
      expect(e.netCents - base.netCents, closeTo(_c(3000 * 0.9081 * 0.99), 2));
      // Il netto della mensilità conta solo le voci fisse.
      expect(e.netPerPaymentCents, base.netPerPaymentCents);

      final taxed = NetSalaryEstimate.compute(
        _summary([
          (SalaryItemKind.basePay, 30000),
          (SalaryItemKind.performanceBonus, 3000),
        ]),
        const TaxSituation(performanceBonusSubstitute: false),
      );
      expect(taxed.substituteTaxCents, 0);
      expect(taxed.netCents, lessThan(e.netCents));
    });

    test('benefit esenti non cambiano il netto in denaro', () {
      final base = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 30000)]),
        const TaxSituation(),
      );
      final e = NetSalaryEstimate.compute(
        _summary([
          (SalaryItemKind.basePay, 30000),
          (SalaryItemKind.mealVouchers, 1600),
          (SalaryItemKind.welfare, 500),
        ]),
        const TaxSituation(),
      );
      expect(e.netCents, base.netCents);
      expect(e.exemptBenefitsCents, _c(2100));
    });

    test('redditi alti: contributo aggiuntivo INPS e aliquota del 43%', () {
      final e = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 60000)]),
        const TaxSituation(),
      );
      expect(e.inpsCents, _c(60000 * 0.0919 + (60000 - 56224) * 0.01));
      expect(e.marginalRate, 0.43);
      expect(e.employmentDeductionCents, 0);
      expect(e.cuneoDeductionCents, 0);
    });

    test('familiari a carico riducono l\'IRPEF', () {
      final single = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 30000)]),
        const TaxSituation(),
      );
      final family = NetSalaryEstimate.compute(
        _summary([(SalaryItemKind.basePay, 30000)]),
        const TaxSituation(spouseDependent: true, childrenOver21: 1),
      );
      expect(
        family.familyDeductionCents,
        _c(690 + 950 * (95000 - 27243) / 95000),
      );
      expect(
        single.irpefCents - family.irpefCents,
        family.familyDeductionCents,
      );
    });

    test('senza voci il netto è zero', () {
      final e = NetSalaryEstimate.compute(_summary([]), const TaxSituation());
      expect(e.netCents, 0);
      expect(e.netPerPaymentCents, 0);
    });
  });

  group('detrazioni e addizionali', () {
    test('detrazione per lavoro dipendente', () {
      expect(employmentDeduction(10000), 1955);
      expect(employmentDeduction(28000), 1910 + 65);
      expect(employmentDeduction(50000), 0);
      expect(employmentDeduction(30000), 1910 * 20000 / 22000 + 65);
    });

    test('cuneo fiscale', () {
      expect(cuneoBonus(8000), closeTo(568, 1e-9));
      expect(cuneoBonus(20000), closeTo(960, 1e-9));
      expect(cuneoBonus(20001), 0);
      expect(cuneoDeduction(25000), 1000);
      expect(cuneoDeduction(36000), 500);
      expect(cuneoDeduction(40000), 0);
    });

    test('coniuge a carico', () {
      expect(spouseDeduction(15000), 690);
      expect(spouseDeduction(30000), 710);
      expect(spouseDeduction(60000), 345);
      expect(spouseDeduction(90000), 0);
    });

    test('addizionali regionali', () {
      expect(
        regionalSurtax(ItalianRegion.lombardia, 15000),
        closeTo(184.5, 1e-9),
      );
      expect(regionalSurtax(ItalianRegion.veneto, 40000), closeTo(492, 1e-9));
      expect(regionalSurtax(ItalianRegion.trento, 30000), 0);
      expect(regionalSurtax(ItalianRegion.bolzano, 35000), closeTo(0, 1e-9));
      expect(regionalSurtax(ItalianRegion.bolzano, 30000, children: 1), 0);
      expect(regionalSurtax(ItalianRegion.valleAosta, 15000), 0);
      expect(regionalSurtax(ItalianRegion.lazio, 20000), closeTo(346, 1e-9));
      expect(
        regionalSurtax(ItalianRegion.friuliVeneziaGiulia, 20000),
        closeTo(246, 1e-9),
      );
      expect(regionalSurtax(null, 10000), closeTo(123, 1e-9));
      expect(ItalianRegion.values.map((r) => r.label).toSet(), hasLength(21));
    });
  });
}
