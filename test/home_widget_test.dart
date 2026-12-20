import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/budgets.dart';
import 'package:financee/domain/home_widget_summary.dart';
import 'package:financee/domain/recurring_expenses.dart';
import 'package:intl/date_symbol_data_local.dart';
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

final _main = AccountEntity(
  id: 1,
  name: 'Conto principale',
  iconKey: 'bank',
  color: 0xFF6366F1,
  initialBalanceCents: 0,
  sortOrder: 0,
  createdAt: DateTime(2026),
  kind: AccountKind.standard,
);
final _spesa = _cat(1, 'Spesa', TxType.expense);
final _svago = _cat(2, 'Svago', TxType.expense);
final _stipendio = _cat(3, 'Stipendio', TxType.income);

var _nextId = 1;
TransactionWithCategory _tx(CategoryEntity c, int cents, DateTime date) =>
    TransactionWithCategory(
      TransactionEntity(
        id: _nextId++,
        type: c.type,
        amountCents: cents,
        categoryId: c.id,
        accountId: _main.id,
        voucherCents: 0,
        date: date,
        note: '',
        createdAt: date,
      ),
      c,
      _main,
    );

BudgetStatus _budget(CategoryEntity c, int limit, int spent) => BudgetStatus(
  budget: BudgetEntity(
    id: c.id,
    categoryId: c.id,
    amountCents: limit,
    createdAt: DateTime(2026),
  ),
  category: c,
  month: DateTime(2026, 12),
  spentCents: spent,
  warningPercent: 80,
);

RecurringExpenseItem _recurring(String name, int cents, DateTime start) =>
    RecurringExpenseItem(
      expense: RecurringExpenseEntity(
        id: _nextId++,
        name: name,
        amountCents: cents,
        categoryId: _svago.id,
        accountId: _main.id,
        frequency: RecurrenceFrequency.monthly,
        startDate: start,
        autoRecord: false,
        createdAt: DateTime(2026),
      ),
      category: _svago,
      account: _main,
    );

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  final now = DateTime(2026, 12, 20, 18);
  Map<String, Object?> summary({required bool hidden}) => homeWidgetJson(
    now: now,
    accounts: [_main],
    balances: {_main.id: 123456},
    monthTransactions: [
      _tx(_spesa, 4500, DateTime(2026, 12, 3)),
      _tx(_stipendio, 200000, DateTime(2026, 12, 1)),
      // Di un altro mese: non conta.
      _tx(_spesa, 9900, DateTime(2026, 11, 30)),
    ],
    budgets: [
      _budget(_spesa, 30000, 4500),
      _budget(_svago, 10000, 9000),
      _budget(_stipendio, 1000, 0),
    ],
    recurring: [
      _recurring('Netflix', 1399, DateTime(2026, 12, 20)),
      _recurring('Palestra', 4000, DateTime(2026, 12, 28)),
      _recurring('Affitto', 65000, DateTime(2027, 1, 5)),
      _recurring('Assicurazione', 30000, DateTime(2027, 6, 1)),
    ],
    hidden: hidden,
    hiddenAmount: '•••• €',
  );

  test('riepilogo con importi, budget e prossime spese', () {
    final s = summary(hidden: false);
    expect(s['month'], 'Dicembre');
    expect(s['balance'], '1.234,56 €');
    expect(s['month_expense'], '45,00 €');
    expect(s['month_income'], '2.000,00 €');
    expect(s['add_url'], 'financee://spesa/nuova');
    // I due più vicini al limite.
    final budgets = (s['budgets']! as List).cast<Map<String, Object?>>();
    expect(budgets.map((b) => b['name']), ['Svago', 'Spesa']);
    expect(budgets.first, containsPair('level', 'warning'));
    expect(budgets.first['ratio'], 0.9);
    // Prima quelle da confermare, poi le prossime; al massimo 3.
    final upcoming = (s['upcoming']! as List).cast<Map<String, Object?>>();
    expect(upcoming.map((o) => o['name']), ['Netflix', 'Palestra', 'Affitto']);
    expect(upcoming.first, containsPair('when', 'Da confermare'));
    expect(upcoming[1], containsPair('when', '28 dic'));
    expect(upcoming[1], containsPair('amount', '40,00 €'));
  });

  test('con la privacy gli importi sono nascosti', () {
    final s = summary(hidden: true);
    expect(s['hidden'], isTrue);
    expect(s['balance'], '•••• €');
    expect(s['month_expense'], '•••• €');
    final budgets = (s['budgets']! as List).cast<Map<String, Object?>>();
    expect(budgets.first['spent'], '•••• €');
    final upcoming = (s['upcoming']! as List).cast<Map<String, Object?>>();
    expect(upcoming.every((o) => o['amount'] == '•••• €'), isTrue);
    expect(s.toString(), isNot(contains('1.234')));
  });
}
