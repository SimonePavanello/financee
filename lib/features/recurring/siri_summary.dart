import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/recurring_expenses.dart';
import '../../providers.dart';
import 'siri_summary_stub.dart'
    if (dart.library.io) 'siri_summary_io.dart'
    as impl;

/// Scrive il riepilogo delle scadenze per Siri. Sul web e su Android non fa
/// nulla.
abstract interface class SiriSummaryWriter {
  Future<void> write(String json);
}

final siriSummaryWriterProvider = Provider<SiriSummaryWriter>(
  (ref) => impl.createSiriSummaryWriter(),
);

/// Tiene aggiornato il riepilogo per Siri a ogni cambio delle spese
/// ricorrenti o delle spese generate. Lo stato è il numero di scadenze
/// scritte.
class SiriSummarySync extends Notifier<int> {
  Future<void> _last = Future.value();

  @override
  int build() {
    ref.listen(recurringExpensesProvider, (_, next) {
      final items = next.asData?.value;
      if (items == null) return;
      final summary = siriSummaryJson(items, DateTime.now());
      // Una scrittura alla volta, nell'ordine.
      _last = _last
          .then(
            (_) =>
                ref.read(siriSummaryWriterProvider).write(jsonEncode(summary)),
          )
          .then((_) {
            if (ref.mounted) state = (summary['items']! as List).length;
          })
          .catchError((Object _) {});
    }, fireImmediately: true);
    return 0;
  }
}

final siriSummarySyncProvider = NotifierProvider<SiriSummarySync, int>(
  SiriSummarySync.new,
);
