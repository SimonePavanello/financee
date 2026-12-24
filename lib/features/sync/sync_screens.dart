import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency.dart';
import '../../data/backup/backup.dart';
import '../../data/sync/sync_code.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../backup/auto_backup_target.dart';
import '../backup/backup_widgets.dart';
import '../backup/restore_backup_screen.dart';
import 'sync_transport.dart';
import 'sync_types.dart';

/// Quanto resta valido il codice QR.
const kSyncCodeLifetime = Duration(minutes: 5);

String _errorText(Object e) => switch (e) {
  SyncException(error: SyncError.noNetwork) => l10n.syncNoNetwork,
  SyncException(error: SyncError.unreachable) => l10n.syncUnreachable,
  SyncException(error: SyncError.expired) => l10n.syncExpired,
  SyncException(error: SyncError.damaged) => l10n.syncDamaged,
  FormatException(:final message) => message,
  _ => l10n.errorMessage(e),
};

/// Card "Sincronizza dispositivi" delle impostazioni.
class SyncSettingsCard extends StatelessWidget {
  const SyncSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.syncDevices,
              subtitle: l10n.syncDevicesSubtitle,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.qr_code_2_rounded),
            title: Text(l10n.syncShowQr),
            subtitle: Text(l10n.syncShowQrSubtitle),
            onTap: () => open(const SyncShowScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner_rounded),
            title: Text(l10n.syncScanQr),
            subtitle: Text(l10n.syncScanQrSubtitle),
            onTap: () => open(const SyncScanScreen()),
          ),
        ],
      ),
    );
  }
}

/// Pagina con una sola card al centro.
class _SyncPage extends StatelessWidget {
  const _SyncPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        PageContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    ),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting(this.text, {this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (hint case final hint?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => AppCard(
    child: EmptyState(
      icon: icon,
      title: title,
      message: message,
      actions: [FilledButton(onPressed: onAction, child: Text(action))],
    ),
  );
}

// -----------------------------------------------------------------------------
// Dispositivo con i dati: mostra il codice
// -----------------------------------------------------------------------------

enum _ShowState { preparing, waiting, sent, expired, failed }

/// Mostra il codice QR e invia i dati al dispositivo che lo scansiona.
class SyncShowScreen extends ConsumerStatefulWidget {
  const SyncShowScreen({super.key});

  @override
  ConsumerState<SyncShowScreen> createState() => _SyncShowScreenState();
}

class _SyncShowScreenState extends ConsumerState<SyncShowScreen> {
  _ShowState _state = _ShowState.preparing;
  SyncSender? _sender;
  Object? _error;
  Timer? _expiry;
  late final AppLifecycleListener _lifecycle;

  /// Cambia a ogni avvio e chiusura: ignora i risultati di quelli superati.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    // In background il sistema chiude le connessioni: al ritorno serve un
    // codice nuovo.
    _lifecycle = AppLifecycleListener(
      onPause: () {
        if (_state == _ShowState.waiting || _state == _ShowState.preparing) {
          _stop();
        }
      },
      onResume: () {
        if (_sender == null &&
            (_state == _ShowState.waiting || _state == _ShowState.preparing)) {
          unawaited(_start());
        }
      },
    );
    unawaited(_start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stop();
    super.dispose();
  }

  void _stop() {
    _run++;
    _expiry?.cancel();
    unawaited(_sender?.close());
    _sender = null;
  }

  Future<void> _start() async {
    _stop();
    final run = _run;
    setState(() => _state = _ShowState.preparing);
    try {
      final backup = await createAppBackup(ref, includeAttachments: true);
      if (run != _run) return;
      final sender = await SyncSender.start((
        backup: backup.encode(),
        currencyCode: ref.read(currencyProvider).code,
      ));
      if (run != _run) {
        await sender.close();
        return;
      }
      _sender = sender;
      _expiry = Timer(kSyncCodeLifetime, () => _finish(_ShowState.expired));
      unawaited(
        sender.sent.then((_) {
          if (run == _run) _finish(_ShowState.sent);
        }),
      );
      setState(() => _state = _ShowState.waiting);
    } catch (e) {
      if (run != _run) return;
      _error = e;
      _finish(_ShowState.failed);
    }
  }

  void _finish(_ShowState state) {
    _stop();
    setState(() => _state = state);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = _sender?.code;
    return _SyncPage(
      title: l10n.syncDevices,
      children: [
        switch (_state) {
          _ShowState.waiting when code != null => AppCard(
            child: Column(
              children: [
                Text(
                  l10n.syncShowHow,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                // Sempre scuro su bianco, anche col tema scuro: così si legge.
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: QrImageView(
                    data: code.encode(),
                    size: 240,
                    padding: EdgeInsets.zero,
                    semanticsLabel: l10n.syncShowQr,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.syncShowNotes,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _ShowState.preparing || _ShowState.waiting => _Waiting(
            l10n.syncPreparing,
          ),
          _ShowState.sent => _Message(
            icon: Icons.verified_rounded,
            title: l10n.syncSent,
            message: l10n.syncSentMessage,
            action: l10n.done,
            onAction: () => Navigator.of(context).pop(),
          ),
          _ShowState.expired => _Message(
            icon: Icons.timer_off_rounded,
            title: l10n.syncCodeExpired,
            message: l10n.syncCodeExpiredMessage,
            action: l10n.syncNewCode,
            onAction: _start,
          ),
          _ShowState.failed => _Message(
            icon: Icons.wifi_off_rounded,
            title: l10n.syncFailedTitle,
            message: _errorText(_error!),
            action: l10n.syncRetry,
            onAction: _start,
          ),
        },
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Dispositivo da allineare: scansiona il codice
// -----------------------------------------------------------------------------

/// Costruisce il lettore di codici: chiama la funzione con il testo letto.
/// Nei test si sostituisce, perché serve una fotocamera.
typedef QrReaderBuilder = Widget Function(ValueChanged<String> onCode);

final qrReaderProvider = Provider<QrReaderBuilder>(
  (ref) =>
      (onCode) => _CameraReader(onCode: onCode),
);

/// Riceve i dati, anche questo sostituibile nei test.
final syncReceiverProvider = Provider<Future<SyncData> Function(SyncCode)>(
  (ref) => receiveSyncData,
);

/// Salva una copia dei dati attuali prima di sostituirli: restituisce il
/// nome del file, o `null` se su questo dispositivo non si può salvare da
/// soli (allora si passa dal menu di condivisione).
final syncSafetyCopyProvider =
    Provider<Future<String?> Function(BackupFile backup)>(
      (ref) => (backup) async {
        final d = backup.createdAt;
        String two(int n) => n.toString().padLeft(2, '0');
        // Nome diverso dal backup automatico dello stesso giorno, per non
        // sovrascriverlo.
        final name = backupFileName(d).replaceFirst(
          '.json',
          '-${two(d.hour)}${two(d.minute)}${two(d.second)}-sync.json',
        );
        final result = await writeAutoBackup(
          name,
          utf8.encode(backup.encode()),
        );
        return result.saved ? name : null;
      },
    );

/// Legge il codice QR dell'altro dispositivo e ne copia i dati qui, dopo
/// anteprima e conferma.
class SyncScanScreen extends ConsumerStatefulWidget {
  const SyncScanScreen({super.key});

  @override
  ConsumerState<SyncScanScreen> createState() => _SyncScanScreenState();
}

class _SyncScanScreenState extends ConsumerState<SyncScanScreen> {
  bool _receiving = false;
  bool _applying = false;
  bool _notACode = false;
  bool _done = false;
  BackupFile? _backup;
  String _currencyCode = '';
  String? _safetyCopy;
  String? _error;

  Future<void> _onCode(String text) async {
    if (_receiving || _backup != null || _error != null) return;
    final code = SyncCode.tryParse(text);
    if (code == null) {
      if (!_notACode) setState(() => _notACode = true);
      return;
    }
    setState(() {
      _notACode = false;
      _receiving = true;
    });
    try {
      final data = await ref.read(syncReceiverProvider)(code);
      if (!mounted) return;
      final backup = BackupFile.parse(
        data.backup,
        currentSchemaVersion: ref.read(databaseProvider).schemaVersion,
      );
      setState(() {
        _backup = backup;
        _currencyCode = data.currencyCode;
      });
    } catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } finally {
      if (mounted) setState(() => _receiving = false);
    }
  }

  Future<void> _align(BackupFile backup) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.replaceAllDataQ),
        content: Text(l10n.syncReplaceMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.replaceData),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _applying = true;
      _error = null;
    });
    try {
      final current = await createAppBackup(ref, includeAttachments: true);
      _safetyCopy = await ref.read(syncSafetyCopyProvider)(current);
      if (!mounted) return;
      // Senza una copia dei dati attuali non si sostituisce niente.
      if (_safetyCopy == null && !await exportBackup(context, ref)) {
        if (mounted) setState(() => _error = l10n.currentBackupNotSaved);
        return;
      }
      if (!mounted) return;
      await applyAppBackup(ref, backup);
      if (!mounted) return;
      if (currencyByCode(_currencyCode) case final currency?) {
        ref.read(currencyProvider.notifier).set(currency);
      }
      setState(() => _done = true);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is BackupIntegrityException
              ? e.toString()
              : l10n.restoreFailed(e),
        );
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backup = _backup;
    final error = _error;
    return PopScope(
      canPop: !_applying,
      child: _SyncPage(
        title: l10n.syncDevices,
        children: [
          if (_done)
            _Message(
              icon: Icons.verified_rounded,
              title: l10n.syncDone,
              message: [
                l10n.syncDoneMessage,
                if (_safetyCopy case final file?)
                  l10n.syncSafetyCopy(autoBackupLocationLabel(), file),
              ].join('\n\n'),
              action: l10n.done,
              onAction: () => Navigator.of(context).pop(),
            )
          else if (backup != null) ...[
            BackupPreviewCard(title: l10n.syncReceivedData, backup: backup),
            const SizedBox(height: 16),
            AppCard(
              color: AppColors.expense.withValues(alpha: 0.06),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.expense,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.syncReplaceWarning,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: l10n.syncAlign,
              icon: Icons.sync_rounded,
              loading: _applying,
              onPressed: () => _align(backup),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.expense,
                  ),
                ),
              ),
          ] else if (_receiving)
            _Waiting(l10n.syncReceiving, hint: l10n.syncReceivingHint)
          else if (error != null)
            _Message(
              icon: Icons.sync_problem_rounded,
              title: l10n.syncFailedTitle,
              message: error,
              action: l10n.syncRetry,
              onAction: () => setState(() => _error = null),
            )
          else
            AppCard(
              child: Column(
                children: [
                  Text(
                    l10n.syncScanHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      height: 320,
                      width: double.infinity,
                      child: ref.watch(qrReaderProvider)(_onCode),
                    ),
                  ),
                  if (_notACode)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        l10n.syncNotACode,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CameraReader extends StatefulWidget {
  const _CameraReader({required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<_CameraReader> createState() => _CameraReaderState();
}

class _CameraReaderState extends State<_CameraReader> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
    controller: _controller,
    onDetect: (capture) {
      for (final b in capture.barcodes) {
        if (b.rawValue case final text?) return widget.onCode(text);
      }
    },
    errorBuilder: (context, error) => ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error.errorCode == MobileScannerErrorCode.permissionDenied
                ? l10n.syncCameraDenied
                : l10n.syncCameraUnavailable,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
