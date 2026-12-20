import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../domain/home_widget_summary.dart';
import '../../providers.dart';
import '../../widgets/privacy.dart';
import 'home_widget_writer_stub.dart'
    if (dart.library.io) 'home_widget_writer_io.dart'
    as impl;

/// Passa il riepilogo ai widget della schermata Home e chiede di
/// ridisegnarli. Sul web non fa nulla.
abstract interface class HomeWidgetWriter {
  Future<void> write(String json);
}

final homeWidgetWriterProvider = Provider<HomeWidgetWriter>(
  (ref) => impl.createHomeWidgetWriter(),
);

/// Movimenti del mese in corso.
final _currentMonthTransactionsProvider =
    StreamProvider<List<TransactionWithCategory>>((ref) {
      final now = DateTime.now();
      return ref
          .watch(databaseProvider)
          .watchTransactionsBetween(
            DateTime(now.year, now.month),
            DateTime(now.year, now.month + 1),
          );
    });

/// Il riepilogo per i widget, in JSON; `null` finché i dati non sono pronti.
final homeWidgetSummaryProvider = Provider<String?>((ref) {
  final accounts = ref.watch(accountsProvider).asData?.value;
  final balances = ref.watch(accountBalancesProvider).asData?.value;
  final month = ref.watch(_currentMonthTransactionsProvider).asData?.value;
  final budgets = ref.watch(currentBudgetStatusesProvider).asData?.value;
  final recurring = ref.watch(recurringExpensesProvider).asData?.value;
  // Rilegge anche quando cambia la valuta (formato degli importi).
  ref.watch(currencyProvider);
  if (accounts == null ||
      balances == null ||
      month == null ||
      budgets == null ||
      recurring == null) {
    return null;
  }
  final json = homeWidgetJson(
    now: DateTime.now(),
    accounts: accounts,
    balances: balances,
    monthTransactions: month,
    budgets: budgets,
    recurring: recurring,
    hidden: ref.watch(hideBalancesOnStartProvider),
    hiddenAmount: kHiddenAmount,
  )..remove('updated_at');
  return jsonEncode(json);
});

/// Tiene aggiornati i widget a ogni cambio di conti, movimenti, budget,
/// spese ricorrenti o dell'opzione sulla privacy. Lo stato è il numero di
/// aggiornamenti scritti.
class HomeWidgetSync extends Notifier<int> {
  Future<void> _last = Future.value();

  @override
  int build() {
    ref.listen(homeWidgetSummaryProvider, (previous, next) {
      if (next == null || next == previous) return;
      // Una scrittura alla volta, nell'ordine.
      _last = _last
          .then((_) => ref.read(homeWidgetWriterProvider).write(next))
          .then((_) {
            if (ref.mounted) state++;
          })
          .catchError((Object _) {});
    }, fireImmediately: true);
    return 0;
  }
}

final homeWidgetSyncProvider = NotifierProvider<HomeWidgetSync, int>(
  HomeWidgetSync.new,
);
