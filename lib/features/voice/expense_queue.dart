import '../../domain/pending_expenses.dart';
import 'expense_queue_stub.dart'
    if (dart.library.io) 'expense_queue_io.dart'
    as impl;

/// Coda delle spese registrate fuori dall'app (Siri, assistente Google,
/// collegamenti), in attesa di essere importate nel database.
abstract interface class ExpenseQueue {
  /// Toglie dalla coda tutte le voci e le restituisce.
  Future<List<PendingExpense>> take();

  /// Aggiunge una voce in coda.
  Future<void> add(PendingExpense expense);

  /// Da chiamare dopo aver salvato le voci di [take]: fino ad allora restano
  /// da parte e, se l'app si chiude a metà, vengono riprese al prossimo
  /// avvio.
  Future<void> commit();
}

/// Coda nel file `voice_queue.json` della cartella dati dell'app (vuota sul
/// web, dove non ci sono Siri né l'assistente Google).
ExpenseQueue createExpenseQueue() => impl.createExpenseQueue();
