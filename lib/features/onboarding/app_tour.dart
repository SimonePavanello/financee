import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Elementi delle schermate reali che il tour evidenzia. Ogni chiave sta su
/// un solo widget alla volta.
abstract final class TourTargets {
  static final balance = GlobalKey(debugLabel: 'tour-balance');
  static final add = GlobalKey(debugLabel: 'tour-add');
  static final accounts = GlobalKey(debugLabel: 'tour-accounts');
  static final navigation = GlobalKey(debugLabel: 'tour-navigation');
  static final settings = GlobalKey(debugLabel: 'tour-settings');
}

/// Un passo del tour: cosa evidenziare e cosa dire.
class TourStep {
  const TourStep({
    required this.target,
    required this.icon,
    required this.title,
    required this.message,
  });

  final GlobalKey target;
  final IconData icon;
  final String title;
  final String message;
}

/// Passi del tour della Home. Su telefono ([wide] falso) l'assistente si
/// apre dal +, sugli schermi larghi dalle impostazioni.
List<TourStep> homeTourSteps({required bool wide}) => [
  TourStep(
    target: TourTargets.balance,
    icon: Icons.space_dashboard_rounded,
    title: l10n.tourOverviewTitle,
    message: l10n.tourOverviewMessage,
  ),
  TourStep(
    target: TourTargets.add,
    icon: Icons.add_circle_rounded,
    title: l10n.tourAddTitle,
    message: l10n.tourAddMessage,
  ),
  TourStep(
    target: TourTargets.accounts,
    icon: Icons.account_balance_wallet_rounded,
    title: l10n.tourAccountsTitle,
    message: l10n.tourAccountsMessage,
  ),
  TourStep(
    target: TourTargets.navigation,
    icon: Icons.view_carousel_rounded,
    title: l10n.tourSectionsTitle,
    message: l10n.tourSectionsMessage,
  ),
  TourStep(
    target: TourTargets.settings,
    icon: Icons.donut_large_rounded,
    title: l10n.tourBudgetsTitle,
    message: l10n.tourBudgetsMessage,
  ),
  TourStep(
    target: wide ? TourTargets.settings : TourTargets.add,
    icon: Icons.auto_awesome_rounded,
    title: l10n.tourAssistantTitle,
    message: wide ? l10n.tourAssistantMessage : l10n.tourAssistantMessagePhone,
  ),
];

/// Mostra il tour sopra la schermata attuale. Termina quando lo si finisce,
/// lo si salta o si torna indietro. I passi il cui elemento non è a schermo
/// vengono saltati.
Future<void> showAppTour(BuildContext context, List<TourStep> steps) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => AppTourView(steps: steps),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );

/// Dove mettere il riquadro del testo rispetto all'elemento evidenziato.
enum TourCardSide { below, above, right, left }

/// Sotto o sopra l'elemento, dove c'è più spazio; se nessuno dei due basta
/// (es. la barra laterale, alta quanto lo schermo) accanto.
TourCardSide tourCardSide(Rect target, Size screen, {double cardHeight = 220}) {
  final below = screen.height - target.bottom;
  final above = target.top;
  if (math.max(below, above) >= cardHeight) {
    return below >= above ? TourCardSide.below : TourCardSide.above;
  }
  return screen.width - target.right >= target.left
      ? TourCardSide.right
      : TourCardSide.left;
}

class AppTourView extends StatefulWidget {
  const AppTourView({super.key, required this.steps});

  final List<TourStep> steps;

  @override
  State<AppTourView> createState() => _AppTourViewState();
}

class _AppTourViewState extends State<AppTourView> {
  /// Passo mostrato; -1 finché il primo non è pronto.
  int _index = -1;

  /// Ultima posizione disegnata e controllo periodico: se la schermata sotto
  /// cambia (es. la dashboard finisce di caricare e sposta le card) il
  /// riquadro segue l'elemento.
  Rect? _drawnRect;
  Timer? _remeasure;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _goTo(0, forward: true),
    );
    _remeasure = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_index < 0 || !mounted) return;
      if (_targetRect(widget.steps[_index].target) != _drawnRect) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _remeasure?.cancel();
    super.dispose();
  }

  /// Va al passo [i], saltando quelli senza elemento a schermo.
  Future<void> _goTo(int i, {required bool forward}) async {
    while (i >= 0 &&
        i < widget.steps.length &&
        widget.steps[i].target.currentContext == null) {
      i += forward ? 1 : -1;
    }
    if (i < 0) return;
    if (i >= widget.steps.length) {
      _close();
      return;
    }
    final target = widget.steps[i].target.currentContext!;
    // Porta l'elemento in vista (es. la card dei conti più in basso).
    await Scrollable.ensureVisible(
      target,
      alignment: 0.25,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
    if (mounted) setState(() => _index = i);
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  /// Posizione a schermo dell'elemento, con un po' di margine.
  Rect? _targetRect(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    final origin = box.localToGlobal(Offset.zero);
    return (origin & box.size).inflate(6);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final step = _index >= 0 ? widget.steps[_index] : null;
    final rect = step == null ? null : _targetRect(step.target);
    _drawnRect = rect;
    // Passi effettivamente mostrabili, per il contatore.
    final visible = [
      for (final (i, s) in widget.steps.indexed)
        if (s.target.currentContext != null) i,
    ];
    final position = visible.indexOf(_index) + 1;
    final hasPrevious = visible.isNotEmpty && _index > visible.first;
    final isLast = visible.isNotEmpty && _index == visible.last;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Tocchi fuori dal riquadro: ignorati (lo sfondo resta fermo).
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: rect == null
                  ? const CustomPaint(
                      size: Size.infinite,
                      painter: _SpotlightPainter(hole: null),
                    )
                  // Il riquadro scoperto scivola da un elemento all'altro.
                  : TweenAnimationBuilder<Rect?>(
                      tween: RectTween(end: rect),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (context, hole, _) => CustomPaint(
                        size: Size.infinite,
                        painter: _SpotlightPainter(
                          hole: hole,
                          ring: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
            ),
          ),
          if (step != null && rect != null)
            _positionedCard(
              screen: screen,
              target: rect,
              child: _TourCard(
                key: ValueKey(_index),
                step: step,
                position: position,
                total: visible.length,
                isLast: isLast,
                onSkip: _close,
                onBack: hasPrevious
                    ? () => _goTo(_index - 1, forward: false)
                    : null,
                onNext: () => _goTo(_index + 1, forward: true),
              ),
            ),
        ],
      ),
    );
  }

  Widget _positionedCard({
    required Size screen,
    required Rect target,
    required Widget child,
  }) {
    const margin = 16.0;
    final padding = MediaQuery.paddingOf(context);
    final width = math.min(380.0, screen.width - 2 * margin);
    final side = tourCardSide(target, screen);
    double clampLeft(double x) =>
        x.clamp(margin, math.max(margin, screen.width - width - margin));
    final centeredLeft = clampLeft(target.center.dx - width / 2);
    return switch (side) {
      TourCardSide.below => Positioned(
        top: target.bottom + 12,
        left: centeredLeft,
        width: width,
        child: child,
      ),
      TourCardSide.above => Positioned(
        bottom: screen.height - target.top + 12,
        left: centeredLeft,
        width: width,
        child: child,
      ),
      TourCardSide.right => Positioned(
        top: padding.top + margin,
        left: clampLeft(target.right + 12),
        width: width,
        child: child,
      ),
      TourCardSide.left => Positioned(
        top: padding.top + margin,
        left: clampLeft(target.left - width - 12),
        width: width,
        child: child,
      ),
    };
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    super.key,
    required this.step,
    required this.position,
    required this.total,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
    this.onBack,
  });

  final TourStep step;
  final int position;
  final int total;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: scheme.surface,
          elevation: 8,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(step.icon, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        l10n.tourStepCounter(position, total),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    step.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (!isLast)
                      TextButton(onPressed: onSkip, child: Text(l10n.skip)),
                    const Spacer(),
                    if (onBack != null)
                      TextButton(onPressed: onBack, child: Text(l10n.tourBack)),
                    const SizedBox(width: 4),
                    FilledButton(
                      onPressed: onNext,
                      child: Text(isLast ? l10n.done : l10n.tourNext),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Oscura lo schermo lasciando scoperto [hole], bordato da [ring].
class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({required this.hole, this.ring = Colors.transparent});

  final Rect? hole;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    final dim = Paint()..color = Colors.black.withValues(alpha: 0.62);
    final hole = this.hole;
    if (hole == null) {
      canvas.drawPath(screen, dim);
      return;
    }
    final shape = RRect.fromRectAndRadius(hole, const Radius.circular(20));
    canvas.drawPath(
      Path.combine(PathOperation.difference, screen, Path()..addRRect(shape)),
      dim,
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.hole != hole || old.ring != ring;
}
