import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/domain/budgets.dart';
import 'package:financee/features/budgets/budget_alerts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late List<CategoryEntity> categories;

  setUpAll(() => initializeDateFormatting('it_IT'));
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    categories = await db.getCategories();
  });
  tearDown(() => db.close());

  CategoryEntity cat(String name) =>
      categories.firstWhere((c) => c.name == name);

  Future<void> spend(String category, int cents, DateTime date) async {
    final c = cat(category);
    await db.addTransaction(
      type: c.type,
      amountCents: cents,
      categoryId: c.id,
      accountId: (await db.getAccounts()).first.id,
      date: date,
    );
  }

  Future<List<BudgetStatus>> statuses(DateTime month, DateTime today) async =>
      BudgetStatus.compute(
        budgets: await db.getBudgets(),
        categories: categories,
        transactions: await db
            .watchTransactionsBetween(DateTime(2000), DateTime(2100))
            .first,
        month: month,
        today: today,
      );

  test('speso del mese, livelli e ordine dal più vicino al limite', () async {
    await db.setBudget(cat('Spesa').id, 30000);
    await db.setBudget(cat('Ristoranti e bar').id, 10000);
    await db.setBudget(cat('Trasporti').id, 5000);
    await spend('Spesa', 12000, DateTime(2026, 11, 3));
    await spend('Spesa', 20000, DateTime(2026, 10, 30)); // altro mese
    await spend('Ristoranti e bar', 8500, DateTime(2026, 11, 10));
    await spend('Trasporti', 6000, DateTime(2026, 11, 2));

    final s = await statuses(DateTime(2026, 11), DateTime(2026, 12, 6));
    expect([for (final x in s) x.category.name], [
      'Trasporti',
      'Ristoranti e bar',
      'Spesa',
    ]);
    expect(s[0].level, BudgetLevel.over);
    expect(s[0].remainingCents, -1000);
    expect(s[1].level, BudgetLevel.warning);
    expect(s[2].level, BudgetLevel.ok);
    expect(s[2].spentCents, 12000);
    // Mese passato: niente proiezione.
    expect(s[2].projectedCents, isNull);
  });

  test('proiezione di fine mese solo nel mese in corso', () async {
    await db.setBudget(cat('Ristoranti e bar').id, 35000);
    await spend('Ristoranti e bar', 14000, DateTime(2026, 11, 5));
    final mid = await statuses(DateTime(2026, 11), DateTime(2026, 11, 10));
    // 140 € in 10 giorni su 30: 420 € a fine mese.
    expect(mid.single.projectedCents, 42000);
    expect(mid.single.willExceed, isTrue);

    final early = await statuses(DateTime(2026, 11), DateTime(2026, 11, 2));
    expect(early.single.projectedCents, isNull);
  });

  test('ogni soglia si segnala una volta, di nuovo dopo essere scesi', () async {
    SharedPreferences.setMockInitialValues({'budget_alerts_2026-10': '{}'});
    final prefs = await SharedPreferences.getInstance();
    final tracker = BudgetAlertTracker(prefs);
    final month = DateTime(2026, 11);
    final today = DateTime(2026, 11, 20);
    await db.setBudget(cat('Spesa').id, 10000);

    expect(tracker.update(await statuses(month, today), month), isEmpty);

    await spend('Spesa', 8500, DateTime(2026, 11, 4));
    final warning = tracker.update(await statuses(month, today), month);
    expect(warning.single.level, BudgetLevel.warning);
    expect(budgetAlertMessage(warning.single), contains('85%'));
    expect(tracker.update(await statuses(month, today), month), isEmpty);

    await spend('Spesa', 2000, DateTime(2026, 11, 5));
    final over = tracker.update(await statuses(month, today), month);
    expect(over.single.level, BudgetLevel.over);
    expect(budgetAlertMessage(over.single), contains('superato'));

    // Alzando il budget si torna sotto la soglia; una nuova salita si
    // segnala di nuovo.
    await db.setBudget(cat('Spesa').id, 50000);
    expect(tracker.update(await statuses(month, today), month), isEmpty);
    await db.setBudget(cat('Spesa').id, 10000);
    expect(tracker.update(await statuses(month, today), month), hasLength(1));

    // I mesi vecchi vengono dimenticati.
    expect(prefs.getKeys(), {'budget_alerts_2026-11'});
  });
}
