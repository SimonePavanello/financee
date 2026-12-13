import 'package:flutter/material.dart';

import 'nav_tabs.dart';

/// Una scheda della barra che si può spostare: tenendola premuta si
/// solleva e lasciandola su un'altra scheda prende il suo posto.
class DraggableTab extends StatelessWidget {
  const DraggableTab({
    super.key,
    required this.tab,
    required this.onMove,
    required this.child,
  });

  final AppTab tab;
  final void Function(AppTab dragged, AppTab target) onMove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DragTarget<AppTab>(
      onWillAcceptWithDetails: (d) => d.data != tab,
      onAcceptWithDetails: (d) => onMove(d.data, tab),
      builder: (context, candidates, _) => LongPressDraggable<AppTab>(
        data: tab,
        hapticFeedbackOnStart: true,
        // La scheda sollevata resta sotto il dito.
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: _TabFeedback(tab: tab),
        childWhenDragging: Opacity(opacity: 0.3, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: candidates.isEmpty
                ? Colors.transparent
                : scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// La scheda che segue il dito mentre la si trascina.
class _TabFeedback extends StatelessWidget {
  const _TabFeedback({required this.tab});

  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FractionalTranslation(
      translation: const Offset(-0.5, -1.1),
      child: Material(
        elevation: 6,
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                tab.selectedIcon,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                tab.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
