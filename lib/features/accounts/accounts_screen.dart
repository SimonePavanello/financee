import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/meal_vouchers.dart';
import '../../domain/savings_goals.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import '../debts/debt_widgets.dart';
import '../goals/goal_widgets.dart';
import '../meal_vouchers/meal_voucher_widgets.dart';
import '../transactions/transaction_form_screen.dart';
import 'account_editor_sheet.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key, required this.onShowMovements});

  /// Apre la lista movimenti filtrata sul conto.
  final ValueChanged<int> onShowMovements;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final balances = ref.watch(accountBalancesProvider).asData?.value ?? const {};
    final usage = ref.watch(accountUsageProvider).asData?.value ?? const {};
    final voucherValue = ref.watch(mealVoucherValueProvider);
    final goals = {
      for (final g in ref.watch(savingsGoalsProvider).asData?.value ?? const [])
        g.accountId: g,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabAccounts),
        actions: const [PrivacyToggleButton(), SizedBox(width: 8)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-account',
        onPressed: () => showAccountEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newAccount),
      ),
      body: accounts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e),
        data: (list) {
          final total = list.fold<int>(0, (s, a) => s + (balances[a.id] ?? 0));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            children: [
              PageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NetWorthCard(
                      totalCents: total,
                      accountCount: list.length,
                      onTransfer: () => openTransferForm(context),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: l10n.yourAccounts,
                      subtitle: l10n.tapAccountToSeeTransactions,
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns =
                            (constraints.maxWidth / 360).floor().clamp(1, 3);
                        const spacing = 12.0;
                        final width = (constraints.maxWidth -
                                spacing * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final a in list)
                              SizedBox(
                                width: width,
                                child: _AccountCard(
                                  account: a,
                                  balance: balances[a.id] ?? a.initialBalanceCents,
                                  usage: usage[a.id] ?? 0,
                                  voucherValueCents:
                                      a.kind == AccountKind.mealVoucher
                                          ? voucherValue
                                          : null,
                                  goal: goals[a.id],
                                  onTap: () => onShowMovements(a.id),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    const SavingsGoalsSection(),
                    const SizedBox(height: 32),
                    const DebtsSection(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({
    required this.totalCents,
    required this.accountCount,
    required this.onTransfer,
  });

  final int totalCents;
  final int accountCount;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.3),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        runSpacing: 16,
        spacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.totalNetWorth,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              SensitiveAmount(
                cents: totalCents,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l10n.sumOfBalances(plural(accountCount, l10n.accountOne, l10n.accountMany)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          FilledButton.icon(
            onPressed: accountCount < 2 ? null : onTransfer,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.indigo,
              disabledBackgroundColor: Colors.white.withValues(alpha: 0.3),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
            ),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text(
              accountCount < 2 ? l10n.createAnotherAccountToTransfer : l10n.transferAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.balance,
    required this.usage,
    required this.onTap,
    this.voucherValueCents,
    this.goal,
  });

  final AccountEntity account;
  final int balance;
  final int usage;
  final VoidCallback onTap;

  /// Obiettivo di risparmio del conto, se c'è.
  final GoalSummary? goal;

  /// Valorizzato solo per il conto dei buoni pasto: il saldo si mostra anche
  /// come numero di buoni.
  final int? voucherValueCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final voucherValue = voucherValueCents;
    final details = usage == 0
        ? l10n.noTransactions
        : plural(usage, l10n.transactionOne, l10n.transactionMany);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      onTap: onTap,
      child: Row(
        children: [
          CategoryAvatar.account(account, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                SensitiveAmount(
                  cents: balance,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: balance < 0 ? AppColors.expense : null,
                  ),
                ),
                if (voucherValue == null)
                  Text(
                    details,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  )
                else
                  SensitiveText(
                    visibleText:
                        '${formatVoucherCount(balance, voucherValue)} · $details',
                    hiddenText: l10n.mealVouchersDetails(details),
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
                if (goal case final g?)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: InkWell(
                      onTap: () => openGoalDetail(context, g.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: [
                          Icon(
                            g.isReached
                                ? Icons.verified_rounded
                                : Icons.flag_rounded,
                            size: 14,
                            color: g.isReached
                                ? AppColors.income
                                : Color(account.color),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              g.isReached
                                  ? l10n.goalReached(g.goal.name)
                                  : '${g.goal.name}: ${formatPercent(g.progress)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: g.isReached ? AppColors.income : muted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (voucherValue != null)
            IconButton(
              tooltip: l10n.addReceivedVouchers,
              onPressed: () => showAddVouchersSheet(context),
              icon: Icon(Icons.add_circle_outline_rounded, size: 22, color: muted),
            ),
          IconButton(
            tooltip: l10n.editAccount,
            onPressed: () => showAccountEditor(context, existing: account),
            icon: Icon(Icons.edit_rounded, size: 20, color: muted),
          ),
        ],
      ),
    );
  }
}
