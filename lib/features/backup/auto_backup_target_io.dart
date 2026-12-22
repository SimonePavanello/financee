import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../l10n/l10n.dart';
import 'auto_backup_target_stub.dart' show AutoBackupWriteResult;

const autoBackupSupported = true;

const _androidChannel = MethodChannel('com.financee.app/auto_backup');

/// Nome della sottocartella in cui finiscono i backup automatici: dentro i
/// Documenti dell'app su iOS (visibile come "Financee" nell'app File, perché
/// `UIFileSharingEnabled` è attivo in Info.plist) o dentro "Download" su
/// Android (via MediaStore, nessun permesso da chiedere).
const _folderName = 'Financee';

String autoBackupLocationLabel() => Platform.isAndroid
    ? l10n.autoBackupLocationAndroid(_folderName)
    : l10n.autoBackupLocationIos(_folderName);

Future<AutoBackupWriteResult> writeAutoBackup(
  String fileName,
  Uint8List bytes,
) => Platform.isAndroid
    ? _writeAndroidDownloads(fileName, bytes)
    : _writeDocumentsFolder(fileName, bytes);

Future<AutoBackupWriteResult> _writeDocumentsFolder(
  String fileName,
  Uint8List bytes,
) async {
  final dir = await getApplicationDocumentsDirectory();
  final folder = Directory(
    '${dir.path}${Platform.pathSeparator}$_folderName',
  );
  await folder.create(recursive: true);
  final file = File('${folder.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return (saved: true, message: l10n.autoBackupSavedIn(_folderName));
}

Future<AutoBackupWriteResult> _writeAndroidDownloads(
  String fileName,
  Uint8List bytes,
) async {
  try {
    final ok = await _androidChannel.invokeMethod<bool>('saveToDownloads', {
      'fileName': fileName,
      'bytes': bytes,
    });
    return ok == true
        ? (
            saved: true,
            message: l10n.autoBackupSavedIn('Download/$_folderName'),
          )
        : (
            saved: false,
            message:
                l10n.autoBackupNeedsAndroid10,
          );
  } on PlatformException catch (e) {
    return (
      saved: false,
      message: l10n.autoBackupFailed(e.message ?? ''),
    );
  }
}
