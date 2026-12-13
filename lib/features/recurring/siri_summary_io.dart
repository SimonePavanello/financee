import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'siri_summary.dart';
import 'siri_summary_stub.dart';

SiriSummaryWriter createSiriSummaryWriter() => Platform.isIOS
    ? FileSiriSummaryWriter(getApplicationSupportDirectory)
    : NoSiriSummaryWriter();

/// Scrive `recurring_summary.json` nella cartella Application Support
/// dell'app, la stessa che legge il codice Swift di Siri. Scrive su un file
/// temporaneo e poi lo rinomina, così Siri non legge mai un file a metà.
class FileSiriSummaryWriter implements SiriSummaryWriter {
  FileSiriSummaryWriter(this._directory);

  static const fileName = 'recurring_summary.json';

  final Future<Directory> Function() _directory;

  @override
  Future<void> write(String json) async {
    final dir = await _directory();
    await dir.create(recursive: true);
    final file = File('${dir.path}/$fileName');
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(json, flush: true);
    await tmp.rename(file.path);
  }
}
