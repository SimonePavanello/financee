import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/formatters.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../reports/export/file_export.dart';

/// Dimensione massima di un allegato: le foto sono già ridotte, il limite
/// serve per i PDF.
const kMaxAttachmentBytes = 10 * 1024 * 1024;

/// Lato massimo e qualità JPEG delle foto allegate: lo scontrino resta
/// leggibile e pesa qualche centinaio di KB.
const kAttachmentImageMaxSide = 2000.0;
const kAttachmentImageQuality = 80;

/// Contenuto di un allegato salvato (letto solo quando serve).
final attachmentDataProvider = FutureProvider.autoDispose
    .family<Uint8List?, int>(
      (ref, id) => ref.watch(databaseProvider).getAttachmentData(id),
    );

/// Un allegato nel modulo del movimento: già salvato ([info]) oppure appena
/// scelto e non ancora salvato ([bytes]).
class AttachmentDraft {
  AttachmentDraft.saved(AttachmentInfo this.info)
    : name = info.name,
      mimeType = info.mimeType,
      sizeBytes = info.sizeBytes,
      bytes = null;

  AttachmentDraft.file({
    required this.name,
    required this.mimeType,
    required Uint8List this.bytes,
  }) : info = null,
       sizeBytes = bytes.length;

  final AttachmentInfo? info;
  final Uint8List? bytes;
  final String name;
  final String mimeType;
  final int sizeBytes;

  bool get isSaved => info != null;
  bool get isImage => mimeType.startsWith('image/');
}

/// Tipo di un file dal nome, quando chi lo fornisce non lo dice.
String attachmentMimeType(String name, [String? declared]) {
  if (declared != null && declared.isNotEmpty) return declared;
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.heic')) return 'image/heic';
  return 'image/jpeg';
}

/// Nome del file di una foto: `allegato-2026-12-20-48213.jpg`.
String _photoName(String original, int index) {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final dot = original.lastIndexOf('.');
  final ext = dot < 0 ? 'jpg' : original.substring(dot + 1).toLowerCase();
  return 'allegato-${now.year}-${two(now.month)}-${two(now.day)}-'
      '${now.millisecondsSinceEpoch % 100000}${index == 0 ? '' : '-$index'}'
      '.$ext';
}

enum _Source { camera, gallery, pdf }

/// Chiede da dove prendere gli allegati (fotocamera, galleria, PDF) e li
/// legge. I file troppo grandi vengono scartati con un avviso.
Future<List<AttachmentDraft>> pickAttachments(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final source = await showModalBottomSheet<_Source>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_rounded),
            title: const Text('Scatta una foto'),
            onTap: () => Navigator.pop(context, _Source.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: const Text('Scegli dalla galleria'),
            onTap: () => Navigator.pop(context, _Source.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_rounded),
            title: const Text('Allega un PDF'),
            subtitle: Text('Fino a ${formatFileSize(kMaxAttachmentBytes)}'),
            onTap: () => Navigator.pop(context, _Source.pdf),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null) return const [];

  final List<XFile> files;
  try {
    final picker = ImagePicker();
    files = switch (source) {
      _Source.camera => [
        ?await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: kAttachmentImageMaxSide,
          maxHeight: kAttachmentImageMaxSide,
          imageQuality: kAttachmentImageQuality,
        ),
      ],
      _Source.gallery => await picker.pickMultiImage(
        maxWidth: kAttachmentImageMaxSide,
        maxHeight: kAttachmentImageMaxSide,
        imageQuality: kAttachmentImageQuality,
      ),
      _Source.pdf => await openFiles(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'PDF',
            extensions: ['pdf'],
            mimeTypes: ['application/pdf'],
            uniformTypeIdentifiers: ['com.adobe.pdf'],
          ),
        ],
      ),
    };
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Impossibile aprire il file: $e')),
    );
    return const [];
  }

  final result = <AttachmentDraft>[];
  var tooBig = 0;
  for (final (i, f) in files.indexed) {
    final bytes = await f.readAsBytes();
    if (bytes.length > kMaxAttachmentBytes) {
      tooBig++;
      continue;
    }
    final mime = attachmentMimeType(f.name, f.mimeType);
    result.add(
      AttachmentDraft.file(
        name: source == _Source.pdf ? f.name : _photoName(f.name, i),
        mimeType: mime,
        bytes: bytes,
      ),
    );
  }
  if (tooBig > 0) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${tooBig == 1 ? 'Un file supera' : '$tooBig file superano'} '
          '${formatFileSize(kMaxAttachmentBytes)}: non allegat'
          '${tooBig == 1 ? 'o' : 'i'}.',
        ),
      ),
    );
  }
  return result;
}

/// Sezione "Allegati" del modulo: anteprime, aggiunta e rimozione.
class AttachmentsField extends StatelessWidget {
  const AttachmentsField({
    super.key,
    required this.items,
    required this.onChanged,
  });

  final List<AttachmentDraft> items;
  final ValueChanged<List<AttachmentDraft>> onChanged;

  Future<void> _add(BuildContext context) async {
    final picked = await pickAttachments(context);
    if (picked.isNotEmpty) onChanged([...items, ...picked]);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final a in items)
        AttachmentThumbnail(
          attachment: a,
          onTap: () => openAttachment(context, a),
          onRemove: () => onChanged([
            for (final o in items)
              if (!identical(o, a)) o,
          ]),
        ),
      _AddTile(onTap: () => _add(context)),
    ],
  );
}

const _thumbSize = 84.0;

/// Anteprima quadrata di un allegato (foto o icona del PDF).
class AttachmentThumbnail extends ConsumerWidget {
  const AttachmentThumbnail({
    super.key,
    required this.attachment,
    this.onTap,
    this.onRemove,
  });

  final AttachmentDraft attachment;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final a = attachment;
    Widget content;
    if (a.isImage) {
      final bytes =
          a.bytes ?? ref.watch(attachmentDataProvider(a.info!.id)).asData?.value;
      content = bytes == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: 240,
              errorBuilder: (_, _, _) => _FileIcon(attachment: a),
            );
    } else {
      content = _FileIcon(attachment: a);
    }
    return Semantics(
      button: true,
      label: 'Allegato ${a.name}',
      child: SizedBox.square(
        dimension: _thumbSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Material(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(onTap: onTap, child: content),
              ),
            ),
            if (onRemove != null)
              Positioned(
                top: -6,
                right: -6,
                child: Material(
                  color: scheme.inverseSurface,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onRemove,
                    child: Tooltip(
                      message: 'Togli allegato',
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: scheme.onInverseSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon({required this.attachment});

  final AttachmentDraft attachment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            attachment.mimeType == 'application/pdf'
                ? Icons.picture_as_pdf_rounded
                : Icons.insert_drive_file_rounded,
            color: theme.colorScheme.primary,
            size: 30,
          ),
          const SizedBox(height: 4),
          Text(
            attachment.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: _thumbSize,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_rounded, color: scheme.primary),
              const SizedBox(height: 4),
              Text(
                'Aggiungi',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Apre un allegato a schermo intero.
Future<void> openAttachment(BuildContext context, AttachmentDraft a) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => AttachmentViewerScreen(attachment: a),
      ),
    );

/// Un allegato a schermo intero: le foto si ingrandiscono con le dita, i
/// PDF si aprono con un'altra app (sul web si scaricano).
class AttachmentViewerScreen extends ConsumerWidget {
  const AttachmentViewerScreen({super.key, required this.attachment});

  final AttachmentDraft attachment;

  Future<void> _export(BuildContext context, Uint8List bytes) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await exportFile(
        attachment.name,
        bytes,
        attachment.mimeType,
      );
      messenger.showSnackBar(SnackBar(content: Text(result.message)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Impossibile aprire il file: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = attachment;
    final AsyncValue<Uint8List?> data = a.bytes != null
        ? AsyncValue.data(a.bytes)
        : ref.watch(attachmentDataProvider(a.info!.id));
    final bytes = data.asData?.value;
    final exportLabel = kIsWeb ? 'Scarica' : 'Condividi';
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: a.isImage ? Colors.black : null,
      appBar: AppBar(
        backgroundColor: a.isImage ? Colors.black : null,
        foregroundColor: a.isImage ? Colors.white : null,
        title: Text(a.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: exportLabel,
            onPressed: bytes == null ? null : () => _export(context, bytes),
            icon: Icon(
              kIsWeb ? Icons.download_rounded : Icons.ios_share_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: switch (data) {
        AsyncError(:final error) => Center(child: Text('Errore: $error')),
        _ when bytes == null && data.isLoading => const Center(
          child: CircularProgressIndicator(),
        ),
        _ when bytes == null => const Center(
          child: Text('L\'allegato non c\'è più.'),
        ),
        _ when a.isImage => InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: Image.memory(
              bytes,
              errorBuilder: (_, _, _) => const Text(
                'Anteprima non disponibile',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        _ => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  a.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  formatFileSize(a.sizeBytes),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _export(context, bytes),
                  icon: Icon(
                    kIsWeb ? Icons.download_rounded : Icons.open_in_new_rounded,
                  ),
                  label: Text(kIsWeb ? 'Scarica il PDF' : 'Apri il PDF'),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}
