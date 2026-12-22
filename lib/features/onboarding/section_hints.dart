import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'onboarding_state.dart';

/// Suggerimenti mostrati una sola volta, la prima volta che si apre una
/// sezione. Si possono far ricomparire dalle impostazioni.
enum SectionHint {
  movements(Icons.receipt_long_rounded),
  accounts(Icons.account_balance_wallet_rounded),
  reports(Icons.insights_rounded),
  recurring(Icons.calendar_month_rounded),
  budgets(Icons.donut_large_rounded),
  salary(Icons.payments_rounded),
  forecast(Icons.trending_up_rounded),
  tags(Icons.sell_rounded);

  const SectionHint(this.icon);

  final IconData icon;

  String get title => switch (this) {
    SectionHint.movements => l10n.hintMovementsTitle,
    SectionHint.accounts => l10n.hintAccountsTitle,
    SectionHint.reports => l10n.hintReportsTitle,
    SectionHint.recurring => l10n.hintRecurringTitle,
    SectionHint.budgets => l10n.hintBudgetsTitle,
    SectionHint.salary => l10n.hintSalaryTitle,
    SectionHint.forecast => l10n.hintForecastTitle,
    SectionHint.tags => l10n.hintTagsTitle,
  };

  String get message => switch (this) {
    SectionHint.movements => l10n.hintMovementsMessage,
    SectionHint.accounts => l10n.hintAccountsMessage,
    SectionHint.reports => l10n.hintReportsMessage,
    SectionHint.recurring => l10n.hintRecurringMessage,
    SectionHint.budgets => l10n.hintBudgetsMessage,
    SectionHint.salary => l10n.hintSalaryMessage,
    SectionHint.forecast => l10n.hintForecastMessage,
    SectionHint.tags => l10n.hintTagsMessage,
  };
}

/// Mostra il suggerimento di [hint] se non è mai stato visto. Durante il
/// tour aspetta: comparirà alla prossima apertura della sezione.
Future<void> maybeShowSectionHint(
  BuildContext context,
  WidgetRef ref,
  SectionHint hint,
) async {
  if (ref.read(tourPendingProvider)) return;
  final hints = ref.read(dismissedHintsProvider.notifier);
  if (hints.isDismissed(hint.name)) return;
  // Segnato subito: anche chiudendo il foglio con un gesto non si ripresenta.
  hints.dismiss(hint.name);
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _HintSheet(hint: hint),
  );
}

class _HintSheet extends StatelessWidget {
  const _HintSheet({required this.hint});

  final SectionHint hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
                child: Icon(hint.icon, color: AppColors.indigo, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hint.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hint.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.gotIt),
            ),
          ],
        ),
      ),
    );
  }
}

/// Avvolge una schermata aperta con push: alla prima apertura mostra il
/// suggerimento di [hint].
class SectionHintTrigger extends ConsumerStatefulWidget {
  const SectionHintTrigger({
    super.key,
    required this.hint,
    required this.child,
  });

  final SectionHint hint;
  final Widget child;

  @override
  ConsumerState<SectionHintTrigger> createState() => _SectionHintTriggerState();
}

class _SectionHintTriggerState extends ConsumerState<SectionHintTrigger> {
  @override
  void initState() {
    super.initState();
    // Dopo l'animazione di apertura, così il foglio non si sovrappone.
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      maybeShowSectionHint(context, ref, widget.hint);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
