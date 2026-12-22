import 'dart:typed_data';

import '../../l10n/l10n.dart';
import 'auto_backup_target_stub.dart' show AutoBackupWriteResult;

/// Sul web non si può scrivere in una cartella senza un gesto dell'utente
/// (il browser richiederebbe il permesso ad ogni avvio): il backup
/// automatico resta quindi manuale ("Esporta backup").
const autoBackupSupported = false;

String autoBackupLocationLabel() => '';

Future<AutoBackupWriteResult> writeAutoBackup(
  String fileName,
  Uint8List bytes,
) async => (saved: false, message: l10n.notAvailableOnWeb);
