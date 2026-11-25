import 'dart:typed_data';

import 'auto_backup_target_stub.dart' show AutoBackupWriteResult;
import 'auto_backup_target_stub.dart'
    if (dart.library.js_interop) 'auto_backup_target_web.dart'
    if (dart.library.io) 'auto_backup_target_io.dart' as impl;

export 'auto_backup_target_stub.dart' show AutoBackupWriteResult;

/// `true` se questa piattaforma supporta il backup automatico silenzioso.
bool get autoBackupSupported => impl.autoBackupSupported;

/// Descrizione della cartella di destinazione, da mostrare nelle impostazioni.
String autoBackupLocationLabel() => impl.autoBackupLocationLabel();

/// Salva un backup senza chiedere nulla all'utente (Android: Download →
/// Financee; iOS: cartella Financee nell'app File). Non disponibile sul web.
Future<AutoBackupWriteResult> writeAutoBackup(
  String fileName,
  Uint8List bytes,
) => impl.writeAutoBackup(fileName, bytes);
