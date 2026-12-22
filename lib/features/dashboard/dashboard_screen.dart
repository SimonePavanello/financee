import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/sample_data.dart';
import '../../domain/analytics.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../assistant/assistant_providers.dart';
import '../assistant/voice_assistant_sheet.dart';
import '../backup/backup_widgets.dart';
import '../budgets/budget_widgets.dart';
import '../debts/debt_widgets.dart';
import '../forecast/forecast_screen.dart';
import '../goals/goal_widgets.dart';
import '../meal_vouchers/meal_voucher_widgets.dart';
import '../recurring/recurring_widgets.dart';
import '../settings/settings_screen.dart';
import '../transactions/transaction_form_screen.dart';
import '../onboarding/app_tour.dart';
import 'dashboard_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onSeeAll,
    required this.onManageAccounts,
    required this.onShowAccount,
    this.onShowBudgets,
  });

  final VoidCallback onSeeAll;
  final VoidCallback onManageAccounts;
  final ValueChanged<int> onShowAccount;
  final VoidCallback? onShowBudgets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: async.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(error: e),
          data: (data) => _DashboardContent(
            data: data,
            onSeeAll: onSeeAll,
            onManageAccounts: onManageAccounts,
            onShowAccount: onShowAccount,
            onShowBudgets: onShowBudgets,
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.data,
    required this.onSeeAll,
    required this.onManageAccounts,
    required this.onShowAccount,
    this.onShowBudgets,
  });

  final DashboardData data;
  final VoidCallback onSeeAll;
  final VoidCallback onManageAccounts;
  final ValueChanged<int> onShowAccount;
  final VoidCallback? onShowBudgets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalCount = ref.watch(transactionCountProvider).asData?.value;
    final accountList = ref.watch(accountsProvider).asData?.value ?? const [];
    final balances = ref.watch(accountBalancesProvider).asData?.value ?? const {};
    final monthNotifier = ref.read(selectedMonthProvider.notifier);

    final header = _Header(
      period: PeriodNavigator(
        label: formatMonthYear(data.period.start),
        onPrevious: monthNotifier.previous,
        onNext: monthNotifier.next,
        onTapLabel: monthNotifier.reset,
      ),
    );
    final hero = KeyedSubtree(
      key: TourTargets.balance,
      child: BalanceCard(data: data),
    );
    final stats = QuickStats(data: data);
    final breakdown = CategoryBreakdownCard(summary: data.current);
    final trend = TrendCard(buckets: data.trend);
    final recent = RecentTransactionsCard(
      items: data.recent,
      onSeeAll: onSeeAll,
      showAccount: accountList.length > 1,
      onTapItem: (m) => openMovementForm(context, m),
    );
    final accounts = KeyedSubtree(
      key: TourTargets.accounts,
      child: AccountsOverviewCard(
        accounts: accountList,
        balances: balances,
        onManage: onManageAccounts,
        onTapAccount: onShowAccount,
      ),
    );
    final welcome = totalCount == 0 ? const _WelcomeCard() : null;
    // Si nasconde da sola se nessun budget è oltre la soglia.
    final budgets = BudgetAlertsCard(
      month: data.period.start,
      onOpen: onShowBudgets,
    );
    final backup =
        BackupReminderCard.isVisible(ref) ? const BackupReminderCard() : null;
    final openDebts = (ref.watch(debtsProvider).asData?.value ?? const [])
        .where((d) => !d.isPaidOff)
        .toList();
    final debts =
        openDebts.isEmpty ? null : DebtsOverviewCard(debts: openDebts);
    // Scadenze da confermare e prossime uscite (o l'invito ad aggiungerne).
    const recurring = RecurringOverviewCard();
    // Si nasconde da sola senza conti.
    const forecast = ForecastOverviewCard();
    final goalList = ref.watch(savingsGoalsProvider).asData?.value ?? const [];
    final goals = goalList.isEmpty ? null : GoalsOverviewCard(goals: goalList);
    // Con i buoni pasto attivi (o usati nel mese): quanto delle spese coprono.
    final vouchers = ref.watch(mealVoucherAccountProvider) != null ||
            data.current.voucherCents > 0
        ? MealVoucherCoverageCard(
            summary: data.current,
            month: data.period.start,
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        const gap = SizedBox(height: 20, width: 20);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            PageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 20),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 11,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [hero, gap, trend, gap, recent],
                          ),
                        ),
                        gap,
                        Expanded(
                          flex: 9,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              budgets,
                              ?welcome,
                              if (welcome != null) gap,
                              ?backup,
                              if (backup != null) gap,
                              recurring,
                              gap,
                              accounts,
                              gap,
                              forecast,
                              if (goals != null) ...[gap, goals],
                              if (debts != null) ...[gap, debts],
                              gap,
                              stats,
                              gap,
                              breakdown,
                              if (vouchers != null) ...[gap, vouchers],
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    hero,
                    gap,
                    budgets,
                    if (welcome != null) ...[welcome, gap],
                    if (backup != null) ...[backup, gap],
                    recurring,
                    gap,
                    accounts,
                    gap,
                    forecast,
                    if (goals != null) ...[gap, goals],
                    if (debts != null) ...[gap, debts],
                    gap,
                    stats,
                    gap,
                    breakdown,
                    if (vouchers != null) ...[gap, vouchers],
                    gap,
                    trend,
                    gap,
                    recent,
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.period});

  final Widget period;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 6) return l10n.goodNight;
    if (h < 13) return l10n.goodMorning;
    if (h < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greeting(),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.yourOverview,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
    // Budget e categorie stanno nelle impostazioni: il numero di budget
    // oltre la soglia si vede sul pulsante.
    final budgetAlerts = ref.watch(budgetAlertCountProvider);
    final settings = IconButton.filledTonal(
      key: TourTargets.settings,
      tooltip: l10n.settings,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      ),
      icon: Badge(
        isLabelVisible: budgetAlerts > 0,
        label: Text('$budgetAlerts'),
        child: const Icon(Icons.tune_rounded),
      ),
    );
    // L'assistente è facoltativo: il pulsante compare solo se OpenAI è
    // collegato (si collega dalle impostazioni). Sul telefono si apre tenendo
    // premuto il + e scorrendo verso l'alto, quindi qui serve solo sugli
    // schermi larghi (barra laterale, senza il + in basso).
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wide && ref.watch(assistantConnectedProvider)) ...[
          IconButton.filledTonal(
            tooltip: l10n.assistant,
            onPressed: () => openVoiceAssistant(context, ref),
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          const SizedBox(width: 8),
        ],
        settings,
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 640) {
          return Row(
            children: [
              Expanded(child: title),
              period,
              const SizedBox(width: 12),
              actions,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Expanded(child: title), actions]),
            const SizedBox(height: 14),
            period,
          ],
        );
      },
    );
  }
}

class _WelcomeCard extends ConsumerStatefulWidget {
  const _WelcomeCard();

  @override
  ConsumerState<_WelcomeCard> createState() => _WelcomeCardState();
}

class _WelcomeCardState extends ConsumerState<_WelcomeCard> {
  bool _loading = false;

  Future<void> _loadSample() async {
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    final n = await insertSampleData(ref.read(databaseProvider));
    if (mounted) setState(() => _loading = false);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.sampleTransactionsAdded(n))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.indigo.withValues(alpha: 0.06),
      child: EmptyState(
        icon: Icons.auto_awesome_rounded,
        title: l10n.welcome,
        message:
            l10n.welcomeMessage,
        actions: [
          FilledButton.icon(
            onPressed: () => openTransactionForm(context),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addTransaction),
          ),
          OutlinedButton.icon(
            onPressed: _loading ? null : _loadSample,
            icon: _loading
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.science_rounded),
            label: Text(l10n.sampleData),
          ),
        ],
      ),
    );
  }
}
