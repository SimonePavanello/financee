import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/backup/backup.dart';
import 'package:financee/domain/debts.dart';
import 'package:financee/domain/recurring_expenses.dart';
import 'package:financee/features/recurring/recurring_service.dart';
import 'package:financee/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Spesa ricorrente finta, per i test che non usano il database.
RecurringExpenseEntity _expense({
  int id = 1,
  String name = 'Affitto',
  int amountCents = 80000,
  RecurrenceFrequency frequency = RecurrenceFrequency.monthly,
  required DateTime start,
  DateTime? end,
  bool autoRecord = false,
  int? reminderDaysBefore,
  DateTime? lastHandledDate,
  int? debtId,
}) => RecurringExpenseEntity(
  id: id,
  name: name,
  amountCents: amountCents,
  categoryId: 1,
  accountId: 1,
  frequency: frequency,
  startDate: start,
  endDate: end,
  autoRecord: autoRecord,
  reminderDaysBefore: reminderDaysBefore,
  lastHandledDate: lastHandledDate,
  createdAt: DateTime(2026),
  debtId: debtId,
);

/// Debito finto da [totalCents] con [paidCents] già restituiti.
DebtSummary _debt({
  required int totalCents,
  int paidCents = 0,
  DateTime? lastPayment,
}) => DebtSummary(
  debt: DebtEntity(
    id: 7,
    name: 'Prestito auto',
    amountCents: totalCents,
    iconKey: 'car',
    color: 0xFF4F46E5,
    sortOrder: 0,
    createdAt: DateTime(2026),
    kind: DebtKind.amount,
    paidInstallments: 0,
  ),
  paidCents: paidCents,
  paymentCount: paidCents > 0 ? 1 : 0,
  lastPaymentDate: lastPayment,
);

final _category = CategoryEntity(
  id: 1,
  name: 'Casa',
  type: TxType.expense,
  iconKey: 'home',
  color: 0xFF4F46E5,
  sortOrder: 0,
  createdAt: DateTime(2026),
);

final _account = AccountEntity(
  id: 1,
  name: 'Conto principale',
  iconKey: 'bank',
  color: 0xFF4F46E5,
  initialBalanceCents: 0,
  sortOrder: 0,
  createdAt: DateTime(2026),
  kind: AccountKind.standard,
);

RecurringExpenseItem _item(
  RecurringExpenseEntity e, {
  Map<DateTime, int> recorded = const {},
  DebtSummary? debt,
}) => RecurringExpenseItem(
  expense: e,
  category: _category,
  account: _account,
  recordedAmounts: recorded,
  debt: debt,
);

/// Pianificazione finta: tiene in memoria le notifiche programmate.
class _FakeScheduler implements RecurringReminderScheduler {
  final scheduled = <int, PlannedReminder>{};

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule(PlannedReminder reminder) async =>
      scheduled[reminder.id] = reminder;

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    return initializeDateFormatting('it_IT');
  });

  group('scadenze', () {
    test('mensile dal 31: nei mesi corti l\'ultimo giorno', () {
      final rule = RecurrenceRule(
        start: DateTime(2026, 1, 31),
        frequency: RecurrenceFrequency.monthly,
      );
      expect(rule.between(DateTime(2026, 1, 1), DateTime(2026, 5, 31)), [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
        DateTime(2026, 4, 30),
        DateTime(2026, 5, 31),
      ]);
      // Nel 2028 (bisestile) febbraio ha il 29.
      expect(rule.between(DateTime(2028, 2, 1), DateTime(2028, 2, 29)), [
        DateTime(2028, 2, 29),
      ]);
    });

    test('settimanale, anche a cavallo del cambio d\'ora', () {
      final rule = RecurrenceRule(
        start: DateTime(2026, 3, 16),
        frequency: RecurrenceFrequency.weekly,
      );
      expect(rule.between(DateTime(2026, 3, 20), DateTime(2026, 4, 10)), [
        DateTime(2026, 3, 23),
        DateTime(2026, 3, 30),
        DateTime(2026, 4, 6),
      ]);
    });

    test('annuale dal 29 febbraio e trimestrale', () {
      final yearly = RecurrenceRule(
        start: DateTime(2024, 2, 29),
        frequency: RecurrenceFrequency.yearly,
      );
      expect(
        yearly.firstOnOrAfter(DateTime(2025, 1, 1)),
        DateTime(2025, 2, 28),
      );
      expect(
        yearly.firstOnOrAfter(DateTime(2027, 3, 1)),
        DateTime(2028, 2, 29),
      );

      final quarterly = RecurrenceRule(
        start: DateTime(2026, 1, 15),
        frequency: RecurrenceFrequency.quarterly,
      );
      expect(quarterly.between(DateTime(2026, 2, 1), DateTime(2026, 12, 31)), [
        DateTime(2026, 4, 15),
        DateTime(2026, 7, 15),
        DateTime(2026, 10, 15),
      ]);
    });

    test('niente scadenze prima dell\'inizio né dopo la fine', () {
      final rule = RecurrenceRule(
        start: DateTime(2026, 3, 5),
        frequency: RecurrenceFrequency.monthly,
        end: DateTime(2026, 5, 10),
      );
      expect(rule.between(DateTime(2026, 1, 1), DateTime(2026, 12, 31)), [
        DateTime(2026, 3, 5),
        DateTime(2026, 4, 5),
        DateTime(2026, 5, 5),
      ]);
      expect(rule.firstOnOrAfter(DateTime(2026, 5, 6)), isNull);
    });

    test('da confermare: solo le arrivate dopo l\'ultima gestita', () {
      final item = _item(
        _expense(
          start: DateTime(2026, 9, 5),
          lastHandledDate: DateTime(2026, 10, 5),
        ),
      );
      final today = DateTime(2026, 12, 13);
      expect(item.pendingDates(today), [
        DateTime(2026, 11, 5),
        DateTime(2026, 12, 5),
      ]);
      expect(item.nextDue(today), DateTime(2027, 1, 5));
      expect(
        item.statusOf(DateTime(2026, 10, 5), today),
        OccurrenceStatus.notRecorded,
      );
      expect(
        item.statusOf(DateTime(2026, 11, 5), today),
        OccurrenceStatus.pending,
      );
      expect(
        item.statusOf(DateTime(2027, 1, 5), today),
        OccurrenceStatus.upcoming,
      );

      final recorded = _item(
        _expense(
          start: DateTime(2026, 9, 5),
          lastHandledDate: DateTime(2026, 10, 5),
        ),
        recorded: {DateTime(2026, 10, 5): 81000},
      );
      expect(
        recorded.statusOf(DateTime(2026, 10, 5), today),
        OccurrenceStatus.recorded,
      );
      expect(recorded.amountOn(DateTime(2026, 10, 5)), 81000);
      expect(recorded.amountOn(DateTime(2026, 11, 5)), 80000);
    });

    test('calendario, prossime uscite e costo mensile', () {
      final today = DateTime(2026, 12, 13);
      final items = [
        _item(_expense(id: 1, start: DateTime(2026, 1, 5))),
        _item(
          _expense(
            id: 2,
            name: 'Palestra',
            amountCents: 1200,
            frequency: RecurrenceFrequency.weekly,
            start: DateTime(2026, 12, 1),
          ),
        ),
        _item(
          _expense(
            id: 3,
            name: 'Assicurazione',
            amountCents: 60000,
            frequency: RecurrenceFrequency.yearly,
            start: DateTime(2025, 12, 20),
          ),
        ),
      ];
      final days = calendarMonth(items, DateTime(2026, 12), today: today);
      expect(days.keys, [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 15),
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 22),
        DateTime(2026, 12, 29),
      ]);
      expect(
        days[DateTime(2026, 12, 20)]!.single.item.expense.name,
        'Assicurazione',
      );

      final upcoming = upcomingOccurrences(items, today, days: 7);
      expect(upcoming.map((o) => (o.item.expense.name, o.date)), [
        ('Palestra', DateTime(2026, 12, 15)),
        ('Assicurazione', DateTime(2026, 12, 20)),
      ]);
      // 800 + 12 × 52 / 12 + 600 / 12 = 800 + 52 + 50.
      expect(monthlyRecurringCents(items, today), 90200);
    });

    test('etichette delle scadenze', () {
      final today = DateTime(2026, 12, 13);
      expect(dueLabel(DateTime(2026, 12, 13), today), 'oggi');
      expect(dueLabel(DateTime(2026, 12, 14), today), 'domani');
      expect(dueLabel(DateTime(2026, 12, 20), today), 'tra 7 giorni');
      expect(dueLabel(DateTime(2026, 12, 10), today), '3 giorni fa');
    });
  });

  group('promemoria', () {
    test('alle 9 del giorno scelto, solo nel futuro e non per le gestite', () {
      final items = [
        _item(
          _expense(id: 1, start: DateTime(2026, 1, 15), reminderDaysBefore: 3),
        ),
        _item(
          _expense(
            id: 2,
            name: 'Netflix',
            start: DateTime(2026, 1, 14),
            reminderDaysBefore: 0,
            // La scadenza di dicembre è già registrata.
            lastHandledDate: DateTime(2026, 12, 14),
          ),
        ),
        _item(_expense(id: 3, name: 'Senza', start: DateTime(2026, 1, 14))),
      ];
      // Il 13 dicembre alle 10: il promemoria del 12 è passato.
      final planned = planReminders(items, DateTime(2026, 12, 13, 10));
      expect(planned.map((r) => (r.id, r.when)), [
        (kReminderIdBase + 10, DateTime(2027, 1, 12, 9)),
        (kReminderIdBase + 20, DateTime(2027, 1, 14, 9)),
        (kReminderIdBase + 11, DateTime(2027, 2, 12, 9)),
        (kReminderIdBase + 21, DateTime(2027, 2, 14, 9)),
      ]);
      expect(planned.first.body, contains('Affitto: scade tra 3 giorni'));
      expect(planned.first.body, isNot(contains('800')));
      expect(planned[1].body, startsWith('Netflix: scade oggi'));
    });

    test(
      'il giorno stesso: se sono già passate le 9 si passa alla prossima',
      () {
        final items = [
          _item(_expense(start: DateTime(2026, 12, 13), reminderDaysBefore: 0)),
        ];
        expect(
          planReminders(items, DateTime(2026, 12, 13, 8)).first.when,
          DateTime(2026, 12, 13, 9),
        );
        expect(
          planReminders(items, DateTime(2026, 12, 13, 12)).first.when,
          DateTime(2027, 1, 13, 9),
        );
      },
    );

    test('al massimo il numero indicato, le più vicine', () {
      final items = [
        for (var i = 1; i <= 30; i++)
          _item(
            _expense(
              id: i,
              start: DateTime(2026, 12, i),
              reminderDaysBefore: 1,
            ),
          ),
      ];
      final planned = planReminders(items, DateTime(2026, 12, 1), max: 40);
      expect(planned, hasLength(40));
      expect(planned.first.dueDate, DateTime(2026, 12, 2));
      expect(planned.last.when.isBefore(DateTime(2027, 1, 12)), isTrue);
    });
  });

  group('database', () {
    late AppDatabase db;
    late int categoryId;
    late int accountId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      categoryId = (await db.getCategories())
          .firstWhere((c) => c.type == TxType.expense)
          .id;
      accountId = (await db.getAccounts()).single.id;
    });
    tearDown(() => db.close());

    Future<int> create({
      bool auto = false,
      DateTime? start,
      DateTime? lastHandled,
    }) => db.createRecurringExpense(
      name: 'Affitto',
      amountCents: 80000,
      categoryId: categoryId,
      accountId: accountId,
      frequency: RecurrenceFrequency.monthly,
      startDate: start ?? DateTime(2026, 10, 5),
      autoRecord: auto,
      lastHandledDate: lastHandled,
    );

    Future<List<TransactionEntity>> movements() async => [
      for (final t
          in await db
              .watchTransactionsBetween(DateTime(2000), DateTime(2100))
              .first)
        t.tx,
    ];

    test(
      'le automatiche si registrano alla scadenza, una volta sola',
      () async {
        final auto = await create(auto: true);
        await create();
        final today = DateTime(2026, 12, 13);
        // Due chiamate insieme (avvio e ritorno in primo piano).
        final counts = await Future.wait([
          recordDueRecurringExpenses(db, today),
          recordDueRecurringExpenses(db, today),
        ]);
        expect(counts..sort(), [0, 3]);
        final txs = await movements();
        expect(txs.map((t) => t.date).toSet(), {
          DateTime(2026, 10, 5),
          DateTime(2026, 11, 5),
          DateTime(2026, 12, 5),
        });
        expect(txs.every((t) => t.recurringExpenseId == auto), isTrue);
        expect(txs.first.note, 'Affitto');
        expect(txs.first.amountCents, 80000);
        expect(
          (await db.getRecurringExpense(auto))!.lastHandledDate,
          DateTime(2026, 12, 5),
        );
        expect(await recordDueRecurringExpenses(db, today), 0);
      },
    );

    test(
      'conferma con un altro importo, salto e scadenze passate escluse',
      () async {
        final id = await create(lastHandled: DateTime(2026, 10, 31));
        final e = (await db.getRecurringExpense(id))!;
        final item = RecurringExpenseItem.combine(
          expenses: [e],
          categories: await db.getCategories(),
          accounts: await db.getAccounts(),
          today: DateTime(2026, 12, 13),
        ).single;
        // La scadenza di ottobre è prima di quella già gestita.
        expect(item.pendingDates(DateTime(2026, 12, 13)), [
          DateTime(2026, 11, 5),
          DateTime(2026, 12, 5),
        ]);

        await db.recordRecurringOccurrence(
          e,
          DateTime(2026, 11, 5),
          amountCents: 82050,
        );
        await db.skipRecurringOccurrence(id, DateTime(2026, 12, 5));
        // Saltare una scadenza vecchia non torna indietro.
        await db.skipRecurringOccurrence(id, DateTime(2026, 11, 5));
        expect(
          (await db.getRecurringExpense(id))!.lastHandledDate,
          DateTime(2026, 12, 5),
        );
        expect((await movements()).single.amountCents, 82050);
        expect((await db.watchRecurringTransactionAmounts().first)[id], {
          DateTime(2026, 11, 5): 82050,
        });
      },
    );

    test('eliminandola le spese restano, scollegate', () async {
      final id = await create(auto: true);
      await recordDueRecurringExpenses(db, DateTime(2026, 11, 10));
      await db.deleteRecurringExpense(id);
      expect(await db.getRecurringExpenses(), isEmpty);
      final txs = await movements();
      expect(txs, hasLength(2));
      expect(txs.every((t) => t.recurringExpenseId == null), isTrue);
    });

    test('seguono categoria e conto eliminati o uniti', () async {
      final id = await create();
      final other = (await db.getCategories())
          .where((c) => c.type == TxType.expense && c.id != categoryId)
          .first
          .id;
      await db.deleteCategory(categoryId, moveTransactionsTo: other);
      expect((await db.getRecurringExpense(id))!.categoryId, other);

      final cash = await db.createAccount(
        name: 'Contanti',
        iconKey: 'cash',
        color: 0,
      );
      await db.deleteAccount(accountId, mergeInto: cash);
      expect((await db.getRecurringExpense(id))!.accountId, cash);

      // Senza dove spostarle, le spese ricorrenti vengono eliminate.
      await db.deleteCategory(other);
      expect(await db.getRecurringExpenses(), isEmpty);
    });

    test('il backup le comprende, con le spese collegate', () async {
      await create(auto: true);
      await recordDueRecurringExpenses(db, DateTime(2026, 11, 10));
      final backup = await db.createBackup();
      expect(backup.recurringExpenses, 1);

      final copy = AppDatabase(NativeDatabase.memory());
      await copy.restoreBackup(
        BackupFile.parse(
          backup.encode(),
          currentSchemaVersion: copy.schemaVersion,
        ),
      );
      expect((await copy.getRecurringExpenses()).single.name, 'Affitto');
      expect(
        (await copy.watchRecurringTransactionAmounts().first).values.single,
        hasLength(2),
      );
      await copy.close();
    });

    group('collegata a un debito', () {
      late int debtId;
      setUp(() async {
        debtId = await db.createDebt(
          name: 'Prestito auto',
          amountCents: 200000,
          iconKey: 'car',
          color: 0,
        );
      });

      Future<int> createLinked() => db.createRecurringExpense(
        name: 'Rata auto',
        amountCents: 80000,
        categoryId: categoryId,
        accountId: accountId,
        frequency: RecurrenceFrequency.monthly,
        startDate: DateTime(2026, 9, 5),
        autoRecord: true,
        debtId: debtId,
      );

      Future<DebtSummary> debt() async => DebtSummary.combine(
        await db.getDebts(),
        await db.getDebtPayments(),
      ).single;

      test(
        'le scadenze pagano il debito e si fermano quando è saldato',
        () async {
          await createLinked();
          // Da settembre a dicembre sarebbero 4 scadenze: ne bastano 3, e
          // l'ultima è solo il residuo.
          expect(await recordDueRecurringExpenses(db, DateTime(2026, 12, 20)), 3);
          final txs = await movements();
          expect(txs.every((t) => t.debtId == debtId), isTrue);
          expect(txs.map((t) => t.amountCents).toList()..sort(), [
            40000,
            80000,
            80000,
          ]);
          expect((await debt()).isPaidOff, isTrue);
          expect(await recordDueRecurringExpenses(db, DateTime(2027, 3, 1)), 0);

          final item = RecurringExpenseItem.combine(
            expenses: await db.getRecurringExpenses(),
            categories: await db.getCategories(),
            accounts: await db.getAccounts(),
            debts: [await debt()],
            today: DateTime(2027, 3, 1),
          ).single;
          expect(item.endedByDebt, isTrue);
          expect(item.isEnded(DateTime(2027, 3, 1)), isTrue);
        },
      );

      test('scollegata o eliminata, i pagamenti restano sul debito', () async {
        final id = await createLinked();
        await recordDueRecurringExpenses(db, DateTime(2026, 10, 10));
        final e = (await db.getRecurringExpense(id))!;
        await db.updateRecurringExpense(e.copyWith(debtId: const Value(null)));
        await recordDueRecurringExpenses(db, DateTime(2026, 11, 10));
        var txs = await movements();
        expect(txs, hasLength(3));
        expect(txs.where((t) => t.debtId == debtId), hasLength(2));
        expect((await debt()).paidCents, 160000);

        await db.deleteRecurringExpense(id);
        txs = await movements();
        expect(txs.where((t) => t.debtId == debtId), hasLength(2));
      });

      test('eliminando il debito la spesa ricorrente resta, scollegata', () async {
        final id = await createLinked();
        await db.deleteDebt(debtId);
        expect((await db.getRecurringExpense(id))!.debtId, isNull);
      });
    });
  });

  test('i promemoria seguono le modifiche alle spese ricorrenti', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final scheduler = _FakeScheduler();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        recurringReminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    final sub = container.listen(recurringRemindersSyncProvider, (_, _) {});
    addTearDown(sub.close);

    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      await container.read(recurringExpensesProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    final now = DateTime.now();
    final id = await db.createRecurringExpense(
      name: 'Affitto',
      amountCents: 80000,
      categoryId: (await db.getCategories())
          .firstWhere((c) => c.type == TxType.expense)
          .id,
      accountId: (await db.getAccounts()).single.id,
      frequency: RecurrenceFrequency.monthly,
      startDate: DateTime(now.year, now.month + 1, 1),
      reminderDaysBefore: 1,
    );
    await settle();
    expect(scheduler.scheduled.keys, [
      kReminderIdBase + id * 10,
      kReminderIdBase + id * 10 + 1,
    ]);

    // Togliendo il promemoria le notifiche vengono cancellate.
    final e = (await db.getRecurringExpense(id))!;
    await db.updateRecurringExpense(
      e.copyWith(reminderDaysBefore: const Value(null)),
    );
    await settle();
    expect(scheduler.scheduled, isEmpty);
  });

  group('riepilogo per Siri', () {
    final today = DateTime(2026, 12, 13, 10, 30);

    test('scadenze di tre mesi dal primo del mese, con lo stato di oggi', () {
      final affitto = _item(
        _expense(
          start: DateTime(2026, 11, 5),
          lastHandledDate: DateTime(2026, 12, 5),
        ),
        recorded: {DateTime(2026, 12, 5): 78050},
      );
      final palestra = _item(
        _expense(
          id: 2,
          name: 'Palestra',
          amountCents: 4500,
          start: DateTime(2026, 12, 10),
        ),
      );
      final json = siriSummaryJson([affitto, palestra], today);
      expect(json['version'], 1);
      expect(json['generated_at'], startsWith('2026-12-13T10:30'));
      final items = (json['items']! as List).cast<Map<String, Object?>>();
      expect(
        [for (final i in items) '${i['date']} ${i['name']} ${i['status']}'],
        [
          '2026-12-05 Affitto recorded',
          '2026-12-10 Palestra pending',
          '2027-01-05 Affitto upcoming',
          '2027-01-10 Palestra upcoming',
          '2027-02-05 Affitto upcoming',
          '2027-02-10 Palestra upcoming',
        ],
      );
      // Registrata: l'importo pagato davvero; le altre quello previsto.
      expect(items[0]['amount_cents'], 78050);
      expect(items[2]['amount_cents'], 80000);
    });

    test('senza spese ricorrenti la lista è vuota', () {
      expect(siriSummaryJson(const [], today)['items'], isEmpty);
    });

    test('rispetta la data di fine', () {
      final corso = _item(
        _expense(
          name: 'Corso',
          start: DateTime(2026, 10, 20),
          end: DateTime(2027, 1, 31),
        ),
      );
      final items = (siriSummaryJson([corso], today)['items']! as List)
          .cast<Map<String, Object?>>();
      expect([for (final i in items) i['date']], ['2026-12-20', '2027-01-20']);
    });
  });

  group('spesa collegata a un debito, senza database', () {
    final today = DateTime(2026, 12, 20);

    test("si ferma alla scadenza che salda il debito, con il residuo", () {
      final item = _item(
        _expense(
          amountCents: 30000,
          start: DateTime(2026, 12, 5),
          lastHandledDate: DateTime(2026, 12, 5),
          debtId: 7,
        ),
        debt: _debt(totalCents: 100000, paidCents: 30000),
      );
      // Restano 700 €: due rate da 300 e una da 100.
      expect(item.debtPayoffDate, DateTime(2027, 3, 5));
      expect(item.rule.between(today, DateTime(2028)).toList(), [
        DateTime(2027, 1, 5),
        DateTime(2027, 2, 5),
        DateTime(2027, 3, 5),
      ]);
      expect(item.amountOn(DateTime(2027, 2, 5)), 30000);
      expect(item.amountOn(DateTime(2027, 3, 5)), 10000);
    });

    test('la fine scelta prima del saldo resta quella', () {
      final item = _item(
        _expense(
          amountCents: 30000,
          start: DateTime(2027, 1, 5),
          end: DateTime(2027, 2, 28),
          debtId: 7,
        ),
        debt: _debt(totalCents: 100000),
      );
      expect(item.debtPayoffDate, isNull);
      expect(item.rule.end, DateTime(2027, 2, 28));
      expect(item.amountOn(DateTime(2027, 2, 5)), 30000);
    });

    test('a debito saldato non ci sono più scadenze né da confermare', () {
      final item = _item(
        _expense(start: DateTime(2026, 10, 5), debtId: 7),
        recorded: {DateTime(2026, 10, 5): 80000},
        debt: _debt(
          totalCents: 80000,
          paidCents: 80000,
          lastPayment: DateTime(2026, 10, 5),
        ),
      );
      expect(item.endedByDebt, isTrue);
      expect(item.pendingDates(today), isEmpty);
      expect(item.nextDue(today), isNull);
      expect(item.isEnded(today), isTrue);
      expect(
        item.statusOf(DateTime(2026, 10, 5), today),
        OccurrenceStatus.recorded,
      );
      expect(upcomingOccurrences([item], today), isEmpty);
      expect(monthlyRecurringCents([item], today), 0);
    });
  });
}
