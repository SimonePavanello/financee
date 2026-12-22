import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/savings_goals.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import '../debts/debt_widgets.dart';
import 'goal_detail_screen.dart';
import 'goal_editor_sheet.dart';

/// Apre il dettaglio di un obiettivo di risparmio.
Future<void> openGoalDetail(BuildContext context, int goalId) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: goalId)));

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Descrizione dello stato di un obiettivo: icona, colore e testo (con e
/// senza importi, per la modalità privacy).
typedef GoalStatusInfo = ({
  IconData icon,
  Color color,
  String visible,
  String hidden,
});

/// Stato breve, per le righe delle liste.
GoalStatusInfo goalStatusShort(GoalSummary g, BuildContext context) {
  final today = _today();
  final muted = Theme.of(context).colorScheme.onSurfaceVariant;
  final deadline = g.deadline;
  final projected = g.projectedDate(today);
  GoalStatusInfo same(IconData icon, Color color, String text) =>
      (icon: icon, color: color, visible: text, hidden: text);
  return switch (g.status(today)) {
    GoalStatus.reached => same(
      Icons.verified_rounded,
      AppColors.income,
      l10n.goalReachedTitle,
    ),
    GoalStatus.overdue => same(
      Icons.event_busy_rounded,
      AppColors.warning,
      l10n.deadlinePassedOn(formatDate(deadline!)),
    ),
    GoalStatus.onTrack when deadline != null => same(
      Icons.trending_up_rounded,
      AppColors.income,
      l10n.onTrackFor(formatDate(deadline)),
    ),
    GoalStatus.onTrack => same(
      Icons.trending_up_rounded,
      AppColors.income,
      l10n.atCurrentPace(formatMonthYear(projected!).toLowerCase()),
    ),
    GoalStatus.behind => same(
      Icons.trending_down_rounded,
      AppColors.warning,
      l10n.behindFor(formatDate(deadline!)),
    ),
    GoalStatus.stalled => same(
      Icons.trending_flat_rounded,
      AppColors.warning,
      l10n.balanceStalled,
    ),
    GoalStatus.unknown => same(
      Icons.flag_rounded,
      muted,
      deadline == null ? l10n.noDeadline : l10n.byDate(formatDate(deadline)),
    ),
  };
}

/// Stato completo, per il dettaglio dell'obiettivo.
GoalStatusInfo goalStatusLong(GoalSummary g, BuildContext context) {
  final today = _today();
  final muted = Theme.of(context).colorScheme.onSurfaceVariant;
  final deadline = g.deadline;
  final needed = g.monthlyNeededCents(today);
  final pace = g.monthlySavingCents;
  final projected = g.projectedDate(today);
  final when = projected == null
      ? null
      : formatMonthYear(projected).toLowerCase();
  return switch (g.status(today)) {
    GoalStatus.reached => (
      icon: Icons.celebration_rounded,
      color: AppColors.income,
      visible: g.extraCents > 0
          ? l10n.goalReachedExtra(formatMoney(g.extraCents))
          : l10n.goalReachedRaise,
      hidden: l10n.goalReachedRaise,
    ),
    GoalStatus.overdue => (
      icon: Icons.event_busy_rounded,
      color: AppColors.warning,
      visible: l10n.goalOverdueVisible(formatDate(deadline!), formatMoney(g.remainingCents)),
      hidden: l10n.goalOverdueHidden(formatDate(deadline)),
    ),
    GoalStatus.onTrack when deadline != null => (
      icon: Icons.trending_up_rounded,
      color: AppColors.income,
      visible: l10n.goalOnTrackVisible(formatDate(deadline), formatMoney(needed!), formatMoney(pace!), when == null ? '' : l10n.goalWhenAtPace(when)),
      hidden: l10n.goalOnTrackHidden(formatDate(deadline), when == null ? '' : l10n.goalWhenAtPace(when)),
    ),
    GoalStatus.onTrack => (
      icon: Icons.trending_up_rounded,
      color: AppColors.income,
      visible: l10n.goalPaceVisible(formatMoney(pace!), when ?? ''),
      hidden: l10n.goalPaceHidden(when ?? ''),
    ),
    GoalStatus.behind => (
      icon: Icons.trending_down_rounded,
      color: AppColors.warning,
      visible: l10n.goalBehindVisible(formatDate(deadline!), formatMoney(needed!), formatMoney(pace!), when == null ? '' : l10n.goalWhenThisPace(when)),
      hidden: l10n.goalBehindHidden(formatDate(deadline), when == null ? '' : l10n.goalWhenShort(when)),
    ),
    GoalStatus.stalled => (
      icon: Icons.trending_flat_rounded,
      color: AppColors.warning,
      visible: needed == null
          ? l10n.goalStalled
          : l10n.goalStalledNeeded(formatDate(deadline!), formatMoney(needed)),
      hidden: l10n.goalStalled,
    ),
    GoalStatus.unknown => (
      icon: Icons.info_outline_rounded,
      color: muted,
      visible: needed == null
          ? l10n.goalUnknownMissing(formatMoney(g.remainingCents))
          : l10n.goalNeededPerMonth(formatDate(deadline!), formatMoney(needed)),
      hidden: needed == null
          ? l10n.goalAfterFewWeeks
          : l10n.deadlineDate(formatDate(deadline!)),
    ),
  };
}

/// Riga di un obiettivo: nome, conto, quanto manca e barra di avanzamento.
class GoalProgressTile extends StatelessWidget {
  const GoalProgressTile({super.key, required this.summary, this.onTap});

  final GoalSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final reached = summary.isReached;
    final color = reached ? AppColors.income : Color(summary.account.color);
    final status = goalStatusShort(summary, context);

    return Semantics(
      container: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CategoryAvatar.account(summary.account, size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.goal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SensitiveText(
                          visibleText:
                              l10n.accountBalanceOfTarget(summary.account.name, formatMoney(summary.balanceCents), formatMoney(summary.targetCents)),
                          hiddenText:
                              '${summary.account.name} · $kHiddenAmount',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (reached)
                    const Icon(Icons.verified_rounded, color: AppColors.income)
                  else
                    Text(
                      formatPercent(summary.progress),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  if (onTap != null)
                    Icon(Icons.chevron_right_rounded, color: muted),
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 58),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DebtProgressBar(progress: summary.progress, color: color),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(status.icon, size: 16, color: status.color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            status.visible,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: status.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalList extends StatelessWidget {
  const _GoalList({required this.goals});

  final List<GoalSummary> goals;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, g) in goals.indexed) ...[
        if (i > 0) const Divider(indent: 62),
        GoalProgressTile(summary: g, onTap: () => openGoalDetail(context, g.id)),
      ],
    ],
  );
}

/// Sezione "Obiettivi di risparmio" della scheda Conti.
class SavingsGoalsSection extends ConsumerWidget {
  const SavingsGoalsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final goals = ref.watch(savingsGoalsProvider).asData?.value ?? const [];
    final reached = goals.where((g) => g.isReached).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.savingsGoals,
          subtitle: goals.isEmpty
              ? l10n.goalsSubtitleEmpty
              : reached == goals.length
              ? l10n.allReached
              : l10n.goalsToReach(goals.length - reached, reached > 0 ? ', ${plural(reached, l10n.reachedOne, l10n.reachedMany)}' : ''),
          trailing: TextButton.icon(
            // Senza conti liberi l'editor propone di crearne uno.
            onPressed: () => showGoalEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.newGoal),
          ),
        ),
        const SizedBox(height: 12),
        if (goals.isEmpty)
          AppCard(
            onTap: () => showGoalEditor(context),
            child: Row(
              children: [
                const CategoryAvatar.icon(
                  icon: Icons.savings_rounded,
                  color: AppColors.income,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.goalsEmptyMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: _GoalList(goals: goals),
          ),
      ],
    );
  }
}

/// Card della dashboard con gli obiettivi di risparmio.
class GoalsOverviewCard extends StatelessWidget {
  const GoalsOverviewCard({super.key, required this.goals});

  final List<GoalSummary> goals;

  @override
  Widget build(BuildContext context) {
    final open = goals.where((g) => !g.isReached).length;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.savingsGoals,
            subtitle: open == 0
                ? l10n.allReached
                : open == 1
                ? l10n.oneToReach
                : l10n.countToReach(open),
            trailing: const PrivacyToggleButton(size: 20),
          ),
          const SizedBox(height: 4),
          _GoalList(goals: goals),
        ],
      ),
    );
  }
}
