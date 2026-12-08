import '../data/app_database.dart';
import '../data/models.dart';

/// Soglia di avviso predefinita: si avvisa all'80% del budget.
const kDefaultBudgetWarningPercent = 80;

/// Soglie di avviso tra cui scegliere nelle impostazioni.
const kBudgetWarningPercentOptions = [50, 70, 80, 90];

/// A che punto è la spesa rispetto al budget.
enum BudgetLevel {
  /// Sotto la soglia di avviso.
  ok,

  /// Oltre la soglia di avviso, ma non oltre il budget.
  warning,

  /// Budget superato.
  over,
}

/// Budget di una categoria in un mese, con quanto è stato speso.
class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.category,
    required this.month,
    required this.spentCents,
    required this.warningPercent,
    this.projectedCents,
  });

  final BudgetEntity budget;
  final CategoryEntity category;

  /// Primo giorno del mese.
  final DateTime month;
  final int spentCents;
  final int warningPercent;

  /// Spesa stimata a fine mese a questo ritmo: solo per il mese in corso e
  /// dopo qualche giorno (prima la stima non è affidabile).
  final int? projectedCents;

  int get limitCents => budget.amountCents;

  /// Quanto resta (negativo se il budget è superato).
  int get remainingCents => limitCents - spentCents;

  /// Speso / budget (1 = budget raggiunto).
  double get ratio => limitCents <= 0 ? 0 : spentCents / limitCents;

  BudgetLevel get level => levelFor(spentCents, limitCents, warningPercent);

  /// `true` se a questo ritmo il budget verrà superato a fine mese.
  bool get willExceed =>
      projectedCents != null &&
      projectedCents! > limitCents &&
      spentCents <= limitCents;

  static BudgetLevel levelFor(int spent, int limit, int warningPercent) {
    if (spent > limit) return BudgetLevel.over;
    if (spent * 100 >= limit * warningPercent) return BudgetLevel.warning;
    return BudgetLevel.ok;
  }

  /// Giorni del mese da cui in poi si mostra la proiezione.
  static const projectionMinDays = 5;

  /// Stato dei [budgets] nel mese di [month], dalle uscite di quel mese.
  /// Ordinati dal più vicino al limite.
  static List<BudgetStatus> compute({
    required List<BudgetEntity> budgets,
    required List<CategoryEntity> categories,
    required List<TransactionWithCategory> transactions,
    required DateTime month,
    required DateTime today,
    int warningPercent = kDefaultBudgetWarningPercent,
  }) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final spent = <int, int>{};
    for (final t in transactions) {
      if (t.isIncome) continue;
      if (t.tx.date.isBefore(start) || !t.tx.date.isBefore(end)) continue;
      spent[t.category.id] = (spent[t.category.id] ?? 0) + t.tx.amountCents;
    }

    final day = DateTime(today.year, today.month, today.day);
    final isCurrent = !day.isBefore(start) && day.isBefore(end);
    final daysInMonth = DateTime(start.year, start.month + 1, 0).day;

    final byId = {for (final c in categories) c.id: c};
    final result = <BudgetStatus>[];
    for (final b in budgets) {
      final category = byId[b.categoryId];
      if (category == null) continue;
      final cents = spent[b.categoryId] ?? 0;
      int? projected;
      if (isCurrent && day.day >= projectionMinDays && day.day < daysInMonth) {
        projected = (cents / day.day * daysInMonth).round();
      }
      result.add(
        BudgetStatus(
          budget: b,
          category: category,
          month: start,
          spentCents: cents,
          warningPercent: warningPercent,
          projectedCents: projected,
        ),
      );
    }
    result.sort((a, b) => b.ratio.compareTo(a.ratio));
    return result;
  }
}
