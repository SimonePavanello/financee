import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/movements_filter.dart';
import 'package:financee/features/transactions/transactions_screen.dart';
import 'package:financee/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _created = DateTime(2026);

CategoryEntity _category(int id, String name) => CategoryEntity(
  id: id,
  name: name,
  type: TxType.expense,
  iconKey: 'restaurant',
  color: 0xFF2196F3,
  sortOrder: id,
  createdAt: _created,
);

const _accountId = 1;
final _account = AccountEntity(
  id: _accountId,
  name: 'Conto principale',
  iconKey: 'bank',
  color: 0xFF4CAF50,
  initialBalanceCents: 0,
  sortOrder: 0,
  createdAt: _created,
  kind: AccountKind.values.first,
);

final _restaurants = _category(1, 'Ristoranti e bar');
final _groceries = _category(2, 'Spesa');

var _nextId = 1;
TransactionWithCategory _tx(
  CategoryEntity category,
  int cents,
  DateTime date,
  String note,
) => TransactionWithCategory(
  TransactionEntity(
    id: _nextId++,
    type: TxType.expense,
    amountCents: cents,
    categoryId: category.id,
    accountId: _accountId,
    voucherCents: 0,
    date: date,
    note: note,
    createdAt: date,
  ),
  category,
  _account,
);

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  testWidgets(
    'Movimenti aperti con un filtro: intestazione, totale, rimozione',
    (tester) async {
      final november = <Movement>[
        _tx(_restaurants, 2500, DateTime(2026, 11, 20), 'Pizza'),
        _tx(_groceries, 6000, DateTime(2026, 11, 4), 'Supermercato'),
        _tx(_restaurants, 1800, DateTime(2026, 11, 3), 'Sushi'),
      ];
      final filter = MovementsFilter(
        categories: [_restaurants],
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 30),
        type: TxType.expense,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accountsProvider.overrideWith((ref) => Stream.value([_account])),
            rangeMovementsProvider.overrideWith(
              (ref, range) => Stream.value(november),
            ),
            monthMovementsProvider.overrideWith(
              (ref) => Stream.value(const <Movement>[]),
            ),
          ],
          child: MaterialApp(home: TransactionsScreen(initialFilter: filter)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ristoranti e bar · Novembre 2026'), findsOneWidget);
      expect(find.textContaining('2 movimenti'), findsOneWidget);
      expect(find.textContaining('43,00'), findsWidgets);
      expect(find.text('Pizza'), findsOneWidget);
      expect(find.text('Sushi'), findsOneWidget);
      expect(find.text('Supermercato'), findsNothing);

      // Rimuovendo il filtro torna la vista del mese, senza categoria.
      await tester.tap(find.byTooltip('Rimuovi filtro'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Rimuovi filtro'), findsNothing);
      expect(find.text('Ristoranti e bar · Novembre 2026'), findsNothing);
      expect(find.text('Nessun movimento'), findsOneWidget);
    },
  );
}
