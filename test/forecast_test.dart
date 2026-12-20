import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/debts.dart';
import 'package:financee/domain/forecast.dart';
import 'package:financee/domain/recurring_expenses.dart';
import 'package:test/test.dart';

CategoryEntity _cat(int id, String name, TxType type) => CategoryEntity(
  id: id,
  name: name,
  type: type,
  iconKey: 'other',
  color: 0xFF6366F1,
  sortOrder: id,
  createdAt: DateTime(2026),
);

AccountEntity _acc(int id, String name) => AccountEntity(
  id: id,
  name: name,
  iconKey: 'bank',
  color: 0xFF6366F1,
  initialBalanceCents: 0,
  sortOrder: id,
  createdAt: DateTime(2026),
  kind: AccountKind.standard,
);

final _main = _acc(1, 'Conto principale');
final _savings = _acc(2, 'Risparmi');
final _spesa = _cat(1, 'Spesa', TxType.expense);
final _casa = _cat(2, 'Casa', TxType.expense);
final _stipendio = _cat(3, 'Stipendio', TxType.income);

var _nextId = 1;
TransactionWithCategory _tx(
  CategoryEntity c,
  int cents,
  DateTime date, {
  AccountEntity? account,
  int? recurringExpenseId,
  String note = '',
}) {
  final a = account ?? _main;
  return TransactionWithCategory(
    TransactionEntity(
      id: _nextId++,
      type: c.type,
      amountCents: cents,
      categoryId: c.id,
      accountId: a.id,
      voucherCents: 0,
      recurringExpenseId: recurringExpenseId,
      date: date,
      note: note,
      createdAt: date,
    ),
    c,
    a,
  );
}

TransferWithAccounts _transfer(
  AccountEntity from,
  AccountEntity to,
  int cents,
  DateTime date,
) => TransferWithAccounts(
  TransferEntity(
    id: _nextId++,
    fromAccountId: from.id,
    toAccountId: to.id,
    amountCents: cents,
    date: date,
    note: '',
    createdAt: date,
  ),
  from,
  to,
);

/// Affitto di 800 € il 5 di ogni mese dal conto principale.
RecurringExpenseItem _rent({DateTime? lastHandled}) => RecurringExpenseItem(
  expense: RecurringExpenseEntity(
    id: 9,
    name: 'Affitto',
    amountCents: 80000,
    categoryId: _casa.id,
    accountId: _main.id,
    frequency: RecurrenceFrequency.monthly,
    startDate: DateTime(2026, 1, 5),
    autoRecord: true,
    lastHandledDate: lastHandled,
    createdAt: DateTime(2026),
  ),
  category: _casa,
  account: _main,
);

void main() {
  final today = DateTime(2026, 12, 20);

  /// Settembre, ottobre e novembre uguali: stipendio di 2.000 €, spesa di
  /// 400 €, 300 € messi da parte e l'affitto (generato dalla ricorrente).
  List<TransactionWithCategory> history() => [
    for (final m in [9, 10, 11]) ...[
      _tx(_stipendio, 200000, DateTime(2026, m, 27)),
      _tx(_spesa, 40000, DateTime(2026, m, 10)),
      _tx(_casa, 80000, DateTime(2026, m, 5), recurringExpenseId: 9),
    ],
    _tx(_casa, 80000, DateTime(2026, 12, 5), recurringExpenseId: 9),
    _tx(_spesa, 25000, DateTime(2026, 12, 10)),
  ];
  List<TransferWithAccounts> savings() => [
    for (final m in [9, 10, 11])
      _transfer(_main, _savings, 30000, DateTime(2026, m, 28)),
  ];

  group('BalanceForecast', () {
    test('medie, parte che manca del mese e scadenze ricorrenti', () {
      final f = BalanceForecast.compute(
        today: today,
        accounts: [_main, _savings],
        balances: {_main.id: 100000, _savings.id: 500000},
        transactions: history(),
        transfers: savings(),
        recurring: [_rent(lastHandled: DateTime(2026, 12, 5))],
      );
      expect(f.monthsAveraged, 3);
      // Le spese delle ricorrenti non entrano nelle medie.
      expect(
        {for (final x in f.flows) x.category.name: x.monthlyCents},
        {'Stipendio': 200000, 'Spesa': 40000},
      );
      expect(f.recurringMonthlyCents, 80000);
      expect(f.monthlyNetCents, 200000 - 40000 - 80000);

      // Dicembre: arriva lo stipendio, mancano 150 € di spesa e il
      // versamento sui risparmi; l'affitto è già pagato.
      final main = f.account(_main.id)!;
      expect(main.monthEnds[0], 100000 + 200000 - 15000 - 30000);
      expect(f.account(_savings.id)!.monthEnds[0], 530000);
      // Gennaio: un mese intero più l'affitto del 5.
      expect(
        main.monthEnds[1],
        main.monthEnds[0] + 200000 - 40000 - 30000 - 80000,
      );
      expect(main.monthEnds, hasLength(kForecastMonths + 1));
      // I trasferimenti non cambiano il totale.
      expect(f.totalAt(1) - f.totalAt(0), 200000 - 40000 - 80000);
      expect(f.goingNegative, isEmpty);
    });

    test('saldo reale a fine dei mesi passati', () {
      final f = BalanceForecast.compute(
        today: today,
        accounts: [_main, _savings],
        balances: {_main.id: 100000, _savings.id: 500000},
        transactions: history(),
        transfers: savings(),
      );
      final main = f.account(_main.id)!;
      // Fine novembre: prima dell'affitto e della spesa di dicembre.
      expect(main.pastMonthEnds.last, 100000 + 80000 + 25000);
      // Fine ottobre: anche prima di novembre (+2.000 -400 -800 -300).
      expect(
        main.pastMonthEnds[kForecastPastMonths - 2],
        205000 - 200000 + 40000 + 80000 + 30000,
      );
      expect(f.account(_savings.id)!.pastMonthEnds.last, 500000);
      expect(f.pastMonthEndDates.last, DateTime(2026, 11, 30));
    });

    test('avvisa quando un conto va sotto zero', () {
      final f = BalanceForecast.compute(
        today: today,
        accounts: [_main, _savings],
        balances: {_main.id: 50000, _savings.id: -1000},
        transactions: const [],
        recurring: [_rent(lastHandled: DateTime(2026, 12, 5))],
      );
      expect(f.monthsAveraged, 0);
      final main = f.account(_main.id)!;
      expect(main.monthEnds[0], 50000);
      expect(main.monthEnds[1], -30000);
      expect(main.firstNegativeMonth, 1);
      expect(main.lowestCents, 50000 - 12 * 80000);
      // Già negativo oggi: nessun avviso.
      expect(f.account(_savings.id)!.firstNegativeMonth, isNull);
      expect(f.goingNegative.map((a) => a.account.id), [_main.id]);
    });

    test('scadenze da confermare e movimenti con data futura', () {
      final f = BalanceForecast.compute(
        today: today,
        accounts: [_main],
        balances: {_main.id: 100000},
        transactions: [
          _tx(_spesa, 12000, DateTime(2027, 2, 14), note: 'Regalo'),
        ],
        // L'affitto di dicembre non è ancora registrato.
        recurring: [_rent(lastHandled: DateTime(2026, 11, 5))],
      );
      final main = f.account(_main.id)!;
      expect(main.monthEnds[0], 100000 - 80000);
      expect(main.monthEnds[1], 100000 - 160000);
      expect(main.monthEnds[2], 100000 - 240000 - 12000);
      expect(f.events.first.date, today);
      expect(f.events.map((e) => e.label), contains('Regalo'));
    });

    test('la rata collegata a un debito si ferma quando è saldato', () {
      // Restano 500 € da restituire: due rate da 250 €, a gennaio e febbraio.
      final debt = DebtSummary(
        debt: DebtEntity(
          id: 7,
          name: 'Prestito',
          amountCents: 100000,
          iconKey: 'car',
          color: 0xFF4F46E5,
          sortOrder: 0,
          createdAt: DateTime(2026),
          kind: DebtKind.amount,
          paidInstallments: 0,
        ),
        paidCents: 50000,
        paymentCount: 2,
        lastPaymentDate: DateTime(2026, 12, 5),
      );
      final item = RecurringExpenseItem(
        expense: RecurringExpenseEntity(
          id: 3,
          name: 'Rata',
          amountCents: 25000,
          categoryId: _casa.id,
          accountId: _main.id,
          frequency: RecurrenceFrequency.monthly,
          startDate: DateTime(2026, 11, 5),
          autoRecord: true,
          lastHandledDate: DateTime(2026, 12, 5),
          createdAt: DateTime(2026),
          debtId: 7,
        ),
        category: _casa,
        account: _main,
        debt: debt,
      );
      final f = BalanceForecast.compute(
        today: today,
        accounts: [_main],
        balances: {_main.id: 100000},
        transactions: const [],
        recurring: [item],
      );
      expect(f.events.map((e) => e.date), [
        DateTime(2027, 1, 5),
        DateTime(2027, 2, 5),
      ]);
      expect(f.account(_main.id)!.monthEnds.last, 50000);
    });

    test('lo stipendio già arrivato nel mese non si conta di nuovo', () {
      final f = BalanceForecast.compute(
        today: DateTime(2026, 12, 28),
        accounts: [_main],
        balances: {_main.id: 100000},
        transactions: [
          ...history(),
          _tx(_stipendio, 210000, DateTime(2026, 12, 27)),
        ],
      );
      // Manca solo la spesa (400 - 250).
      expect(f.account(_main.id)!.monthEnds[0], 100000 - 15000);
    });
  });
}
