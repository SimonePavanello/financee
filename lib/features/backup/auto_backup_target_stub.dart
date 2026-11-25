import 'dart:typed_data';

/// Esito di un salvataggio automatico.
typedef AutoBackupWriteResult = ({bool saved, String message});

/// `true` se questa piattaforma supporta il backup automatico silenzioso
/// (senza aprire un menu di condivisione o chiedere nulla all'utente).
const autoBackupSupported = false;

/// Descrizione della cartella di destinazione, da mostrare nelle impostazioni.
String autoBackupLocationLabel() => '';

Future<AutoBackupWriteResult> writeAutoBackup(
  String fileName,
  Uint8List bytes,
) =>
    throw UnsupportedError(
      'Backup automatico non supportato su questa piattaforma',
    );
