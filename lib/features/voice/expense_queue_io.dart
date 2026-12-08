import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/pending_expenses.dart';
import 'expense_queue.dart';

ExpenseQueue createExpenseQueue() =>
    FileExpenseQueue(getApplicationSupportDirectory);

/// Coda su file. Chi scrive (anche il codice nativo di Siri) aggiunge voci a
/// `voice_queue.json`, scrivendo il file completo su un file temporaneo e
/// poi rinominandolo. Per leggere, l'app rinomina il file in
/// `voice_queue.importing.json` (così le nuove voci finiscono in un file
/// nuovo) e lo cancella con [commit] dopo averle salvate.
class FileExpenseQueue implements ExpenseQueue {
  FileExpenseQueue(this._directory);

  static const fileName = 'voice_queue.json';
  static const importingName = 'voice_queue.importing.json';

  final Future<Directory> Function() _directory;

  Future<File> _file(String name) async =>
      File('${(await _directory()).path}/$name');

  static Future<List<PendingExpense>> _read(File file) async {
    if (!await file.exists()) return const [];
    try {
      return PendingExpense.listFromJson(jsonDecode(await file.readAsString()));
    } catch (_) {
      // File illeggibile: meglio scartarlo che bloccare ogni import.
      return const [];
    }
  }

  @override
  Future<List<PendingExpense>> take() async {
    final queue = await _file(fileName);
    final importing = await _file(importingName);
    // Voci rimaste da un import interrotto, poi quelle nuove.
    final items = [...await _read(importing)];
    if (await queue.exists()) {
      final fresh = await _read(queue);
      await queue.delete();
      items.addAll(fresh);
    }
    if (items.isEmpty) {
      if (await importing.exists()) await importing.delete();
      return const [];
    }
    await _write(importing, items);
    return items;
  }

  @override
  Future<void> commit() async {
    final importing = await _file(importingName);
    if (await importing.exists()) await importing.delete();
  }

  @override
  Future<void> add(PendingExpense expense) async {
    final queue = await _file(fileName);
    await _write(queue, [...await _read(queue), expense]);
  }

  static Future<void> _write(File file, List<PendingExpense> items) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(
      jsonEncode({
        'version': 1,
        'items': [for (final e in items) e.toJson()],
      }),
      flush: true,
    );
    await tmp.rename(file.path);
  }
}
