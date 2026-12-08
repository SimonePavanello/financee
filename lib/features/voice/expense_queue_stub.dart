import '../../domain/pending_expenses.dart';
import 'expense_queue.dart';

ExpenseQueue createExpenseQueue() => MemoryExpenseQueue();

/// Coda in memoria: sul web e nei test.
class MemoryExpenseQueue implements ExpenseQueue {
  final items = <PendingExpense>[];

  @override
  Future<List<PendingExpense>> take() async {
    final taken = [...items];
    items.clear();
    return taken;
  }

  @override
  Future<void> add(PendingExpense expense) async => items.add(expense);

  @override
  Future<void> commit() async {}
}
