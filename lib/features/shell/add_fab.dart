import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

/// Pulsante + con un gesto in più: un tocco apre il nuovo movimento; tenendo
/// premuto compare l'assistente sopra il pulsante e, scorrendo verso l'alto
/// fino a lui e lasciando, si apre l'assistente vocale.
class AddFab extends StatefulWidget {
  const AddFab({super.key, required this.onAdd, required this.onAssistant});

  final VoidCallback onAdd;
  final VoidCallback onAssistant;

  /// Quanto scorrere verso l'alto (in pixel) per arrivare all'assistente.
  static const dragDistance = 80.0;

  @override
  State<AddFab> createState() => _AddFabState();
}

class _AddFabState extends State<AddFab> {
  final _link = LayerLink();
  final _portal = OverlayPortalController();

  /// 0 = dito sul +, 1 = dito sull'assistente.
  double _progress = 0;

  bool get _armed => _progress >= 1;

  void _start(LongPressStartDetails _) {
    HapticFeedback.mediumImpact();
    setState(() => _progress = 0);
    _portal.show();
  }

  void _move(LongPressMoveUpdateDetails d) {
    final wasArmed = _armed;
    final p = (-d.offsetFromOrigin.dy / AddFab.dragDistance).clamp(0.0, 1.0);
    setState(() => _progress = p);
    if (_armed && !wasArmed) HapticFeedback.selectionClick();
  }

  void _end(LongPressEndDetails _) {
    final open = _armed;
    _portal.hide();
    setState(() => _progress = 0);
    if (open) widget.onAssistant();
  }

  void _cancel() {
    if (!_portal.isShowing) return;
    _portal.hide();
    setState(() => _progress = 0);
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => CompositedTransformFollower(
        link: _link,
        targetAnchor: Alignment.topCenter,
        followerAnchor: Alignment.bottomCenter,
        offset: const Offset(0, -8),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _AssistantTrack(progress: _progress),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: Semantics(
          label:
              'Nuovo movimento. Tieni premuto e scorri verso l\'alto '
              'per l\'assistente.',
          customSemanticsActions: {
            const CustomSemanticsAction(label: 'Apri l\'assistente'):
                widget.onAssistant,
          },
          child: GestureDetector(
            onLongPressStart: _start,
            onLongPressMoveUpdate: _move,
            onLongPressEnd: _end,
            onLongPressCancel: _cancel,
            child: FloatingActionButton(
              heroTag: 'add-bottom',
              onPressed: widget.onAdd,
              child: const Icon(Icons.add_rounded, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}

/// La "corsia" che compare sopra il + mentre lo si tiene premuto.
class _AssistantTrack extends StatelessWidget {
  const _AssistantTrack({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final armed = progress >= 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.inverseSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            armed ? 'Lascia per parlare' : 'Scorri su per l\'assistente',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onInverseSurface,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedScale(
          scale: armed ? 1.15 : 0.85 + 0.15 * progress,
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                scheme.secondaryContainer,
                scheme.primary,
                progress,
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: armed ? scheme.onPrimary : scheme.onSecondaryContainer,
            ),
          ),
        ),
        // Puntini che si riempiono man mano che si scorre.
        for (var i = 2; i >= 0; i--)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: progress > i / 3
                    ? scheme.primary
                    : scheme.outlineVariant,
              ),
            ),
          ),
      ],
    );
  }
}
