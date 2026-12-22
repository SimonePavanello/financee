import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/l10n.dart';
import 'file_export_stub.dart' show ExportResult;

Future<ExportResult> saveFile(
  String fileName,
  Uint8List bytes,
  String mimeType,
) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType, name: fileName)],
      subject: fileName,
      fileNameOverrides: [fileName],
    ),
  );
  return switch (result.status) {
    ShareResultStatus.success => (
      saved: true,
      message: l10n.fileShared(fileName),
    ),
    ShareResultStatus.dismissed => (
      saved: false,
      message: l10n.shareCancelled,
    ),
    ShareResultStatus.unavailable => (
      saved: true,
      message: l10n.fileReady(fileName),
    ),
  };
}
