import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../tags/tags_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/sample_data.dart';
import '../../domain/salary.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/privacy.dart';
import '../assistant/assistant_settings_card.dart';
import '../backup/backup_widgets.dart';
import '../meal_vouchers/meal_voucher_widgets.dart';
import '../salary/salary_screen.dart';
import '../categories/categories_screen.dart';
import '../onboarding/onboarding_state.dart';
import '../shell/nav_tabs.dart';
import '../sync/sync_screens.dart';
import '../sync/sync_transport.dart';
import 'currency_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _loadSample(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: l10n.loadSampleDataQ,
      message:
          l10n.loadSampleDataMessage,
      action: l10n.load,
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final n = await insertSampleData(ref.read(databaseProvider));
    messenger.showSnackBar(SnackBar(content: Text(l10n.sampleTransactionsTransfersAdded(n))));
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final count = ref.read(transactionCountProvider).asData?.value ?? 0;
    final ok = await _confirm(
      context,
      title: l10n.deleteAllTransactionsQ,
      message:
          l10n.deleteAllTransactionsMessage(count),
      action: l10n.deleteAll,
      destructive: true,
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final n = await ref.read(databaseProvider).deleteAllMovements();
    messenger.showSnackBar(SnackBar(content: Text(l10n.transactionsDeleted(n))));
  }

  Future<bool?> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(backgroundColor: AppColors.expense)
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final mode = ref.watch(themeModeProvider);
    final count = ref.watch(transactionCountProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          PageContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: l10n.appearance,
                        subtitle: l10n.chooseTheme,
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(l10n.themeSystem),
                            icon: Icon(Icons.brightness_auto_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(l10n.themeLight),
                            icon: Icon(Icons.light_mode_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(l10n.themeDark),
                            icon: Icon(Icons.dark_mode_rounded),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) =>
                            ref.read(themeModeProvider.notifier).set(s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _LanguageCard(),
                const SizedBox(height: 20),
                const _OrganizeCard(),
                const SizedBox(height: 20),
                const _WorkCard(),
                const SizedBox(height: 20),
                const CurrencySettingsCard(),
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: SectionHeader(
                          title: l10n.privacy,
                          subtitle: l10n.privacySubtitle,
                        ),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.visibility_off_rounded),
                        title: Text(l10n.hideBalancesOnStart),
                        subtitle: Text(
                          l10n.hideBalancesOnStartSubtitle,
                        ),
                        value: ref.watch(hideBalancesOnStartProvider),
                        onChanged: (v) =>
                            ref.read(hideBalancesOnStartProvider.notifier).set(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const MealVoucherSettingsCard(),
                const SizedBox(height: 20),
                const BackupSettingsCard(),
                const SizedBox(height: 20),
                if (syncSupported) ...[
                  const SyncSettingsCard(),
                  const SizedBox(height: 20),
                ],
                const AssistantSettingsCard(),
                const SizedBox(height: 20),
                const _GuideCard(),
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SectionHeader(
                          title: l10n.data,
                          subtitle: count == null
                              ? l10n.savedOnlyOnDevice
                              : l10n.savedTransactionsOnDevice(plural(count, l10n.savedTransactionOne, l10n.savedTransactionMany)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: const Icon(Icons.science_rounded),
                        title: Text(l10n.loadSampleData),
                        subtitle: Text(l10n.sixMonthsRealistic),
                        onTap: () => _loadSample(context, ref),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_sweep_rounded,
                          color: AppColors.expense,
                        ),
                        title: Text(
                          l10n.deleteAllTransactions,
                          style: TextStyle(color: AppColors.expense),
                        ),
                        subtitle: Text(l10n.deleteAllSubtitle),
                        enabled: (count ?? 0) > 0,
                        onTap: () => _deleteAll(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Financee',
                      applicationIcon: const Padding(
                        padding: EdgeInsets.all(8),
                        child: AppLogo(size: 56),
                      ),
                      applicationVersion: '1.0.0',
                    ),
                    child: Text(l10n.openSourceLicenses),
                  ),
                ),
                Center(
                  child: Text(
                    l10n.versionLabel,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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

/// Budget e categorie (non sono più una scheda della barra) e ordine delle
/// schede.
/// Lavoro: il profilo contrattuale con RAL e RAT.
class _WorkCard extends ConsumerWidget {
  const _WorkCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(salaryHistoryProvider).asData?.value ?? const [];
    final now = DateTime.now();
    final current = currentSalary(history, now);
    final hidden = ref.watch(balancesHiddenProvider);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.work,
              subtitle: l10n.workSubtitle,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.work_outline_rounded),
            title: Text(l10n.salaryRalRat),
            subtitle: Text(
              current == null
                  ? l10n.salaryTileEmpty
                  : l10n.salaryTileRal(current.title, hidden ? kHiddenAmount : formatMoney(current.ralCents)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openSalary(context),
          ),
        ],
      ),
    );
  }
}

class _OrganizeCard extends ConsumerWidget {
  const _OrganizeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(budgetAlertCountProvider);
    final tags = ref.watch(tagsProvider).asData?.value ?? const [];
    ref.watch(tabOrderProvider);
    final order = ref.read(tabOrderProvider.notifier);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.organize,
              subtitle: l10n.organizeSubtitle,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Badge(
              isLabelVisible: alerts > 0,
              label: Text('$alerts'),
              child: const Icon(Icons.category_rounded),
            ),
            title: Text(l10n.budgetsAndCategories),
            subtitle: Text(
              alerts > 0
                  ? alerts == 1
                        ? l10n.oneBudgetOverThreshold
                        : l10n.budgetsOverThreshold(alerts)
                  : l10n.budgetsTileSubtitle,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openBudgetsAndCategories(context),
          ),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text(l10n.tags),
            subtitle: Text(
              tags.isEmpty
                  ? l10n.tagsTileSubtitle
                  : tags.length <= 3
                  ? tags.map((t) => t.name).join(', ')
                  : l10n.tagsAndOthers(tags.take(2).map((t) => t.name).join(', '), tags.length - 2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openTags(context),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz_rounded),
            title: Text(l10n.tabOrder),
            subtitle: Text(
              l10n.tabOrderSubtitle,
            ),
            trailing: order.isDefault
                ? null
                : TextButton(
                    onPressed: order.reset,
                    child: Text(l10n.reset),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Lingua dell'app: quella del dispositivo o una scelta.
/// Tour della Home e suggerimenti delle sezioni, da rivedere.
class _GuideCard extends ConsumerWidget {
  const _GuideCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anyDismissed = ref.watch(dismissedHintsProvider).isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.guide,
              subtitle: l10n.guideSubtitle,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.tour_rounded),
            title: Text(l10n.replayTour),
            subtitle: Text(l10n.replayTourSubtitle),
            onTap: () {
              // Il tour parte dalla Home, sopra a tutto il resto.
              Navigator.of(context).popUntil((r) => r.isFirst);
              ref.read(currentTabProvider.notifier).select(AppTab.home);
              ref.read(tourPendingProvider.notifier).request();
            },
          ),
          ListTile(
            leading: const Icon(Icons.lightbulb_outline_rounded),
            title: Text(l10n.showHintsAgain),
            subtitle: Text(l10n.showHintsAgainSubtitle),
            enabled: anyDismissed,
            onTap: () {
              ref.read(dismissedHintsProvider.notifier).reset();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.hintsWillShowAgain)),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Finestra per scegliere la lingua dell'app (o quella del telefono).
Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) async {
  final choice = ref.read(languageChoiceProvider);
  final picked = await showDialog<(AppLanguage?,)>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.language),
      children: [
        RadioGroup<AppLanguage?>(
          groupValue: choice,
          onChanged: (v) => Navigator.pop(context, (v,)),
          child: Column(
            children: [
              for (final option in <AppLanguage?>[null, ...AppLanguage.values])
                RadioListTile<AppLanguage?>(
                  value: option,
                  title: Text(option?.nativeName ?? l10n.deviceLanguage),
                ),
            ],
          ),
        ),
      ],
    ),
  );
  if (picked == null) return;
  ref.read(languageChoiceProvider.notifier).set(picked.$1);
}

class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(languageChoiceProvider);
    final current = ref.watch(appLanguageProvider);
    Future<void> pick() => showLanguagePicker(context, ref);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.language,
              subtitle: l10n.languageSubtitle,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(
              choice == null
                  ? l10n.deviceLanguageNow(current.nativeName)
                  : current.nativeName,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: pick,
          ),
        ],
      ),
    );
  }
}
