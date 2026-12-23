import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/budgets.dart';
import 'package:financee/domain/recurring_expenses.dart';
import 'package:financee/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Spese fisse (#10): collegamento dei movimenti inseriti a mano, importi
/// diversi dal solito, spendibile del mese e budget.
void main() {
  late AppDatabase db;
  late CategoryEntity home;
  late CategoryEntity food;
  late CategoryEntity salary;
  late int accountId;

  setUpAll(() => initializeDateFormatting('it_IT'));
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final categories = await db.getCategories();
    final expenses = categories.where((c) => c.type == TxType.expense).toList();
    home = expenses[0];
    food = expenses[1];
    salary = categories.firstWhere((c) => c.type == TxType.income);
    accountId = (await db.getAccounts()).first.id;
  });
  tearDown(() => db.close());

  Future<int> bill({
    String name = 'Bolletta luce',
    int cents = 6000,
    DateTime? start,
    RecurrenceFrequency frequency = RecurrenceFrequency.monthly,
    bool auto = false,
  }) => db.createRecurringExpense(
    name: name,
    amountCents: cents,
    categoryId: home.id,
    accountId: accountId,
    frequency: frequency,
    startDate: start ?? DateTime(2026, 9, 10),
    autoRecord: auto,
  );

  Future<int> spend(
    CategoryEntity c,
    int cents,
    DateTime date, {
    int? recurringId,
    String note = '',
  }) => db.addTransaction(
    type: c.type,
    amountCents: cents,
    categoryId: c.id,
    accountId: accountId,
    date: date,
    note: note,
    recurringExpenseId: recurringId,
  );

  Future<List<RecurringExpenseItem>> items() => watchRecurringItems(db).first;

  Future<List<TransactionWithCategory>> all() =>
      db.watchTransactionsBetween(DateTime(2000), DateTime(2100)).first;

  group('collegamento dei movimenti inseriti a mano', () {
    test('propone la prima scadenza non gestita vicina e simile', () async {
      final id = await bill();
      final match = matchRecurringExpense(
        await items(),
        categoryId: home.id,
        amountCents: 6500,
        date: DateTime(2026, 9, 13),
      );
      expect(match?.item.id, id);
      expect(match?.dueDate, DateTime(2026, 9, 10));
    });

    test('niente proposta con altra categoria, data lontana o importo '
        'troppo diverso', () async {
      await bill();
      final list = await items();
      RecurringMatch? m(int categoryId, int cents, DateTime date) =>
          matchRecurringExpense(
            list,
            categoryId: categoryId,
            amountCents: cents,
            date: date,
          );
      expect(m(food.id, 6000, DateTime(2026, 9, 10)), isNull);
      expect(m(home.id, 6000, DateTime(2026, 9, 25)), isNull);
      expect(m(home.id, 20000, DateTime(2026, 9, 10)), isNull);
      expect(m(home.id, 2000, DateTime(2026, 9, 10)), isNull);
    });

    test(
      'la descrizione nella nota basta anche con un importo diverso',
      () async {
        await bill();
        final match = matchRecurringExpense(
          await items(),
          categoryId: home.id,
          amountCents: 20000,
          date: DateTime(2026, 9, 10),
          note: 'bolletta luce settembre',
        );
        expect(match, isNotNull);
      },
    );

    test(
      'tra due spese della stessa categoria sceglie l\'importo più vicino',
      () async {
        await bill(name: 'Luce', cents: 6000);
        final gas = await bill(name: 'Gas', cents: 9000);
        final match = matchRecurringExpense(
          await items(),
          categoryId: home.id,
          amountCents: 8800,
          date: DateTime(2026, 9, 10),
        );
        expect(match?.item.id, gas);
      },
    );

    test('pagata qualche giorno prima: la scadenza risulta pagata e non è '
        'più da confermare', () async {
      final id = await bill();
      await spend(home, 6200, DateTime(2026, 9, 7), recurringId: id);
      await db.markRecurringOccurrencePaid(id, DateTime(2026, 9, 10));

      final item = (await items()).single;
      final today = DateTime(2026, 9, 12);
      expect(
        item.statusOf(DateTime(2026, 9, 10), today),
        OccurrenceStatus.recorded,
      );
      expect(item.amountOn(DateTime(2026, 9, 10)), 6200);
      expect(item.pendingDates(today), isEmpty);
      expect(item.nextUnhandled, DateTime(2026, 10, 10));
    });

    test('la registrazione automatica non duplica una scadenza già pagata a '
        'mano', () async {
      final id = await bill(auto: true);
      await spend(home, 6000, DateTime(2026, 9, 8), recurringId: id);
      await db.markRecurringOccurrencePaid(id, DateTime(2026, 9, 10));
      await recordDueRecurringExpenses(db, DateTime(2026, 9, 15));
      expect((await all()).length, 1);
    });
  });

  group('scadenze precedenti ancora da confermare', () {
    test('collega la scadenza vicina senza saltare quelle prima', () async {
      final id = await bill(start: DateTime(2026, 10, 25));
      final match = matchRecurringExpense(
        await items(),
        categoryId: home.id,
        amountCents: 9500,
        date: DateTime(2026, 12, 23),
      );
      expect(match?.dueDate, DateTime(2026, 12, 25));
      expect(match!.isFirstOpen, isFalse);
      expect(match.anomalyFor(9500)?.isHigher, isTrue);

      await spend(home, 9500, DateTime(2026, 12, 23), recurringId: id);
      final item = (await items()).single;
      final today = DateTime(2026, 12, 28);
      expect(item.pendingDates(today), [
        DateTime(2026, 10, 25),
        DateTime(2026, 11, 25),
      ]);
      expect(
        item.statusOf(DateTime(2026, 12, 25), today),
        OccurrenceStatus.recorded,
      );
      // Pagata in anticipo: l'importo insolito si vede già.
      expect(
        recentAnomalies([item], DateTime(2026, 12, 23)).map((a) => a.date),
        [DateTime(2026, 12, 25)],
      );
      // La stessa scadenza non si propone due volte.
      expect(
        matchRecurringExpense(
          [item],
          categoryId: home.id,
          amountCents: 6000,
          date: DateTime(2026, 12, 26),
        )?.dueDate,
        isNot(DateTime(2026, 12, 25)),
      );
    });

    test(
      'la registrazione automatica salta la scadenza già pagata a mano',
      () async {
        final id = await bill(auto: true, start: DateTime(2026, 10, 25));
        await spend(home, 6100, DateTime(2026, 11, 22), recurringId: id);
        await recordDueRecurringExpenses(db, DateTime(2026, 12, 26));
        final dates = [for (final t in await all()) t.tx.date]..sort();
        expect(dates, [
          DateTime(2026, 10, 25),
          DateTime(2026, 11, 22),
          DateTime(2026, 12, 25),
        ]);
      },
    );
  });

  group('importi diversi dal solito', () {
    test('importo abituale: mediana degli ultimi pagamenti', () async {
      final id = await bill();
      for (final (m, c) in [(9, 6000), (10, 6400), (11, 5800)]) {
        await db.recordRecurringOccurrence(
          (await db.getRecurringExpense(id))!,
          DateTime(2026, m, 10),
          amountCents: c,
        );
      }
      final item = (await items()).single;
      expect(item.usualCentsBefore(DateTime(2026, 12, 10)), 6000);
      // Con meno di due pagamenti vale l'importo previsto.
      expect(item.usualCentsBefore(DateTime(2026, 10, 10)), 6000);
    });

    test(
      'segnala la bolletta molto più alta, non le piccole differenze',
      () async {
        final id = await bill();
        for (final (m, c) in [(9, 6000), (10, 6100), (11, 9500), (12, 6500)]) {
          await db.recordRecurringOccurrence(
            (await db.getRecurringExpense(id))!,
            DateTime(2026, m, 10),
            amountCents: c,
          );
        }
        final item = (await items()).single;
        final high = item.anomalyOn(DateTime(2026, 11, 10));
        expect(high?.isHigher, isTrue);
        expect(high?.usualCents, 6050);
        expect(high!.change, closeTo(0.57, 0.01));
        expect(item.anomalyOn(DateTime(2026, 12, 10)), isNull);

        final recent = recentAnomalies([item], DateTime(2026, 12, 20));
        expect(recent.map((a) => a.date), [DateTime(2026, 11, 10)]);
        expect(recentAnomalies([item], DateTime(2027, 2, 20)), isEmpty);
      },
    );

    test('nessun avviso per pochi centesimi su spese piccole', () {
      expect(AmountAnomaly.check(650, 500), isNull);
      expect(AmountAnomaly.check(800, 500)?.isHigher, isTrue);
      expect(AmountAnomaly.check(3000, 5000)?.isHigher, isFalse);
    });
  });

  group('spendibile del mese', () {
    test('entrate, spese fisse pagate e da pagare, altre spese', () async {
      final light = await bill(cents: 6000, start: DateTime(2026, 9, 10));
      await bill(name: 'Affitto', cents: 70000, start: DateTime(2026, 9, 27));
      await spend(salary, 200000, DateTime(2026, 11, 27));
      await spend(salary, 200000, DateTime(2026, 10, 27));
      await spend(salary, 200000, DateTime(2026, 9, 27));
      await spend(salary, 50000, DateTime(2026, 12, 1));
      await db.recordRecurringOccurrence(
        (await db.getRecurringExpense(light))!,
        DateTime(2026, 12, 10),
        amountCents: 6500,
      );
      await spend(food, 12000, DateTime(2026, 12, 5));

      final m = FixedExpensesMonth.compute(
        items: await items(),
        transactions: await all(),
        today: DateTime(2026, 12, 15),
      );
      expect(m.incomeCents, 50000);
      expect(m.averageIncomeCents, 200000);
      expect(m.incomeFromAverage, isTrue);
      expect(m.fixedPaidCents, 6500);
      expect(m.fixedDueCents, 70000);
      expect(m.variableSpentCents, 12000);
      expect(m.spendableCents, 200000 - 76500);
      expect(m.leftCents, 200000 - 76500 - 12000);
    });
  });

  group('budget', () {
    test('le spese fisse ancora da pagare sono già impegnate', () async {
      final id = await bill(
        name: 'Affitto',
        cents: 70000,
        start: DateTime(2026, 9, 27),
      );
      await spend(home, 20000, DateTime(2026, 12, 3));
      await db.setBudget(home.id, 80000);
      final today = DateTime(2026, 12, 10);

      final transactions = await all();
      final s = BudgetStatus.compute(
        budgets: await db.getBudgets(),
        categories: await db.getCategories(),
        transactions: transactions,
        month: DateTime(2026, 12),
        today: today,
        recurring: await items(),
      ).single;
      expect(s.fixedDueCents, 70000);
      expect(s.freeCents, 80000 - 20000 - 70000);
      expect(s.willExceed, isTrue);
      // Proiezione: le altre spese al ritmo del mese, più l'affitto.
      expect(s.projectedCents, (20000 / 10 * 31).round() + 70000);

      // Pagato l'affitto, non è più da pagare e non viene moltiplicato.
      await db.recordRecurringOccurrence(
        (await db.getRecurringExpense(id))!,
        DateTime(2026, 12, 27),
      );
      final paid = BudgetStatus.compute(
        budgets: await db.getBudgets(),
        categories: await db.getCategories(),
        transactions: await all(),
        month: DateTime(2026, 12),
        today: DateTime(2026, 12, 28),
        recurring: await items(),
      ).single;
      expect(paid.fixedDueCents, 0);
      expect(paid.projectedCents, (20000 / 28 * 31).round() + 70000);
    });
  });
}
