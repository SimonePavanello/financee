import '../data/app_database.dart';
import '../data/models.dart';
import 'recurring_expenses.dart';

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
    this.fixedDueCents = 0,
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

  /// Spese ricorrenti di questa categoria che scadono nel mese e non sono
  /// ancora pagate: soldi del budget già impegnati.
  final int fixedDueCents;

  /// Quanto resta togliendo anche le spese fisse ancora da pagare.
  int get freeCents => remainingCents - fixedDueCents;

  int get limitCents => budget.amountCents;

  /// Quanto resta (negativo se il budget è superato).
  int get remainingCents => limitCents - spentCents;

  /// Speso / budget (1 = budget raggiunto).
  double get ratio => limitCents <= 0 ? 0 : spentCents / limitCents;

  BudgetLevel get level => levelFor(spentCents, limitCents, warningPercent);

  /// `true` se a questo ritmo (o con le spese fisse ancora da pagare) il
  /// budget verrà superato a fine mese.
  bool get willExceed =>
      spentCents <= limitCents &&
      ((projectedCents ?? 0) > limitCents ||
          spentCents + fixedDueCents > limitCents);

  static BudgetLevel levelFor(int spent, int limit, int warningPercent) {
    if (spent > limit) return BudgetLevel.over;
    if (spent * 100 >= limit * warningPercent) return BudgetLevel.warning;
    return BudgetLevel.ok;
  }

  /// Giorni del mese da cui in poi si mostra la proiezione.
  static const projectionMinDays = 5;

  /// Stato dei [budgets] nel mese di [month], dalle uscite di quel mese.
  /// Con le spese ricorrenti ([recurring]), quelle ancora da pagare contano
  /// come già impegnate e la proiezione allunga solo le altre spese.
  /// Ordinati dal più vicino al limite.
  static List<BudgetStatus> compute({
    required List<BudgetEntity> budgets,
    required List<CategoryEntity> categories,
    required List<TransactionWithCategory> transactions,
    required DateTime month,
    required DateTime today,
    int warningPercent = kDefaultBudgetWarningPercent,
    List<RecurringExpenseItem> recurring = const [],
  }) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final spent = <int, int>{};
    // Uscite generate da (o collegate a) una spesa ricorrente.
    final fixedSpent = <int, int>{};
    for (final t in transactions) {
      if (t.isIncome) continue;
      if (t.tx.date.isBefore(start) || !t.tx.date.isBefore(end)) continue;
      final id = t.category.id;
      spent[id] = (spent[id] ?? 0) + t.tx.amountCents;
      if (t.tx.recurringExpenseId != null) {
        fixedSpent[id] = (fixedSpent[id] ?? 0) + t.tx.amountCents;
      }
    }

    final day = DateTime(today.year, today.month, today.day);
    final isCurrent = !day.isBefore(start) && day.isBefore(end);
    // Per i mesi passati non c'è più niente da pagare.
    final fixedDue = day.isBefore(end)
        ? fixedByCategory(recurring, start, today: day).due
        : const <int, int>{};
    final daysInMonth = DateTime(start.year, start.month + 1, 0).day;

    final byId = {for (final c in categories) c.id: c};
    final result = <BudgetStatus>[];
    for (final b in budgets) {
      final category = byId[b.categoryId];
      if (category == null) continue;
      final cents = spent[b.categoryId] ?? 0;
      final due = fixedDue[b.categoryId] ?? 0;
      int? projected;
      if (isCurrent && day.day >= projectionMinDays && day.day < daysInMonth) {
        // Le spese fisse non crescono col ritmo: si aggiungono come sono.
        final fixed = fixedSpent[b.categoryId] ?? 0;
        projected =
            ((cents - fixed) / day.day * daysInMonth).round() + fixed + due;
      }
      result.add(
        BudgetStatus(
          budget: b,
          category: category,
          month: start,
          spentCents: cents,
          warningPercent: warningPercent,
          projectedCents: projected,
          fixedDueCents: due,
        ),
      );
    }
    result.sort((a, b) => b.ratio.compareTo(a.ratio));
    return result;
  }
}
