import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/backup.dart';
import '../../providers.dart';
import 'auto_backup_target.dart';
import 'backup_widgets.dart';

/// Evita di partire più di una volta per avvio (es. riaperture rapide).
bool _ranThisLaunch = false;

/// Da chiamare all'avvio e alla ripresa dell'app: se il backup automatico è
/// attivo ed è passato il tempo scelto dall'ultimo backup, lo esegue in
/// silenzio (nessun popup, nessuna conferma). Pensato per non bloccare mai
/// l'avvio: qualsiasi errore viene ignorato, il prossimo controllo riprova.
Future<void> maybeRunAutomaticBackup(WidgetRef ref) async {
  if (_ranThisLaunch) return;
  if (!autoBackupSupported) return;
  if (!ref.read(autoBackupEnabledProvider)) return;
  final frequency = ref.read(autoBackupFrequencyProvider);
  final last = ref.read(lastBackupProvider);
  if (!backupIsDue(last, DateTime.now(), frequency.days)) return;
  _ranThisLaunch = true;
  try {
    final backup = await createAppBackup(ref);
    final result = await writeAutoBackup(
      backupFileName(backup.createdAt),
      utf8.encode(backup.encode()),
    );
    if (result.saved) {
      ref.read(lastBackupProvider.notifier).set(backup.createdAt);
    }
  } catch (_) {
    // Riprova al prossimo avvio o resume: non deve mai interrompere l'uso
    // dell'app.
  } finally {
    _ranThisLaunch = false;
  }
}
