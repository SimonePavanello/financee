import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';

/// Colore proposto per una nuova etichetta: il successivo della tavolozza.
int nextTagColor(List<TagEntity> existing) =>
    kCategoryColors[existing.length % kCategoryColors.length].toARGB32();

/// Piccola pillola colorata con il nome di un'etichetta.
class TagPill extends StatelessWidget {
  const TagPill(this.tag, {super.key, this.compact = false, this.onDeleted});

  final TagEntity tag;

  /// Versione piccola, per le righe della lista movimenti.
  final bool compact;

  /// Se valorizzato, mostra la × per togliere l'etichetta.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(tag.color);
    final dark = theme.brightness == Brightness.dark;
    final textColor = dark
        ? Color.lerp(color, Colors.white, 0.35)!
        : Color.lerp(color, Colors.black, 0.3)!;
    final style = (compact ? theme.textTheme.labelSmall : theme.textTheme.labelLarge)
        ?.copyWith(color: textColor, fontWeight: FontWeight.w700);
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 6 : 10,
        compact ? 1 : 5,
        onDeleted == null ? (compact ? 6 : 10) : 4,
        compact ? 1 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.22 : 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sell_rounded, size: compact ? 10 : 14, color: textColor),
          SizedBox(width: compact ? 3 : 5),
          Flexible(
            child: Text(
              tag.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (onDeleted != null)
            InkResponse(
              onTap: onDeleted,
              radius: 14,
              child: Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: textColor,
                  semanticLabel: 'Togli ${tag.name}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Le etichette scelte per un movimento, con il pulsante per aggiungerne.
class TagField extends ConsumerWidget {
  const TagField({super.key, required this.selected, required this.onChanged});

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(tagsProvider).asData?.value ?? const [];
    final chosen = [for (final t in all) if (selected.contains(t.id)) t];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final t in chosen)
          TagPill(
            t,
            onDeleted: () => onChanged({...selected}..remove(t.id)),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 18),
          label: Text(chosen.isEmpty ? 'Aggiungi etichetta' : 'Modifica'),
          onPressed: () async {
            final picked = await showTagPicker(context, selected: selected);
            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}

/// Scelta delle etichette di un movimento: cerca, spunta o crea al volo.
/// Restituisce le etichette scelte, `null` se l'utente chiude il foglio.
Future<Set<int>?> showTagPicker(
  BuildContext context, {
  required Set<int> selected,
}) =>
    showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => _TagPickerSheet(initial: selected),
    );

class _TagPickerSheet extends ConsumerStatefulWidget {
  const _TagPickerSheet({required this.initial});

  final Set<int> initial;

  @override
  ConsumerState<_TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends ConsumerState<_TagPickerSheet> {
  late final Set<int> _selected = {...widget.initial};
  final _search = TextEditingController();
  String _query = '';
  bool _creating = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create(List<TagEntity> all) async {
    final name = _query.trim();
    if (name.isEmpty || _creating) return;
    setState(() => _creating = true);
    final id = await ref
        .read(databaseProvider)
        .createTag(name: name, color: nextTagColor(all));
    if (!mounted) return;
    _search.clear();
    setState(() {
      _selected.add(id);
      _query = '';
      _creating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(tagsProvider).asData?.value ?? const [];
    final q = _query.trim().toLowerCase();
    final visible = q.isEmpty
        ? all
        : all.where((t) => t.name.toLowerCase().contains(q)).toList();
    final exact = all.any((t) => t.name.trim().toLowerCase() == q);
    final canCreate = q.isNotEmpty && !exact;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(
              'Etichette',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _search,
              autofocus: all.isEmpty,
              maxLength: kTagNameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: all.isEmpty
                    ? 'Es. Vacanza Sardegna'
                    : 'Cerca o crea un\'etichetta',
                prefixIcon: const Icon(Icons.sell_outlined),
                counterText: '',
              ),
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (_) {
                if (canCreate) {
                  _create(all);
                } else if (visible.length == 1) {
                  setState(() {
                    final id = visible.single.id;
                    if (!_selected.remove(id)) _selected.add(id);
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                if (canCreate)
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline_rounded),
                    title: Text('Crea "${_query.trim()}"'),
                    onTap: () => _create(all),
                  ),
                for (final t in visible)
                  CheckboxListTile(
                    value: _selected.contains(t.id),
                    controlAffinity: ListTileControlAffinity.trailing,
                    secondary: Icon(Icons.sell_rounded, color: Color(t.color)),
                    title: Text(t.name),
                    onChanged: (v) => setState(() {
                      if (v ?? false) {
                        _selected.add(t.id);
                      } else {
                        _selected.remove(t.id);
                      }
                    }),
                  ),
                if (all.isEmpty && !canCreate)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Text(
                      'Le etichette raggruppano movimenti di categorie '
                      'diverse: scrivi un nome per creare la prima.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: GradientButton(
              label: _selected.isEmpty
                  ? 'Nessuna etichetta'
                  : 'Fatto · ${plural(_selected.length, 'etichetta', 'etichette')}',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.pop(context, _selected),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crea o modifica un'etichetta. Restituisce il suo id (`null` se annullato
/// o eliminata).
Future<int?> showTagEditor(BuildContext context, {TagEntity? existing}) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => _TagEditorSheet(existing: existing),
    );

class _TagEditorSheet extends ConsumerStatefulWidget {
  const _TagEditorSheet({this.existing});

  final TagEntity? existing;

  @override
  ConsumerState<_TagEditorSheet> createState() => _TagEditorSheetState();
}

class _TagEditorSheetState extends ConsumerState<_TagEditorSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late int _color = widget.existing?.color ??
      nextTagColor(ref.read(tagsProvider).asData?.value ?? const []);
  String? _error;
  bool _saving = false;

  bool get _isNew => widget.existing == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Dai un nome all\'etichetta');
      return;
    }
    final all = ref.read(tagsProvider).asData?.value ?? const [];
    final duplicate = all.any(
      (t) =>
          t.id != widget.existing?.id &&
          t.name.trim().toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _error = 'Esiste già un\'etichetta con questo nome');
      return;
    }
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final navigator = Navigator.of(context);
    final int id;
    if (widget.existing case final e?) {
      id = e.id;
      await db.updateTag(e.copyWith(name: name, color: _color));
    } else {
      id = await db.createTag(name: name, color: _color);
    }
    navigator.pop(id);
  }

  Future<void> _delete() async {
    final tag = widget.existing!;
    final used = ref.read(tagUsageProvider).asData?.value[tag.id] ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminare "${tag.name}"?'),
        content: Text(
          used == 0
              ? 'Nessun movimento usa questa etichetta.'
              : 'L\'etichetta verrà tolta da '
                    '${plural(used, 'movimento', 'movimenti')}: i movimenti '
                    'restano.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final navigator = Navigator.of(context);
    await ref.read(databaseProvider).deleteTag(tag.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isNew ? 'Nuova etichetta' : 'Modifica etichetta',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            Center(
              child: ValueListenableBuilder(
                valueListenable: _name,
                builder: (context, value, _) => TagPill(
                  TagEntity(
                    id: 0,
                    name: value.text.trim().isEmpty
                        ? 'Anteprima'
                        : value.text.trim(),
                    color: _color,
                    createdAt: DateTime(2000),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              autofocus: _isNew,
              maxLength: kTagNameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nome',
                hintText: 'Es. Vacanza Sardegna',
                errorText: _error,
                counterText: '',
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 20),
            Text(
              'Colore',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in kCategoryColors)
                  ColorDot(
                    color: c,
                    selected: c.toARGB32() == _color,
                    onTap: () => setState(() => _color = c.toARGB32()),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: _isNew ? 'Crea etichetta' : 'Salva modifiche',
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _save,
            ),
            if (!_isNew) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: AppColors.expense),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Elimina etichetta'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
