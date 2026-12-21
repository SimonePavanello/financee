import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../shell/nav_tabs.dart';
import 'currency_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _loadSample(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: 'Caricare i dati di esempio?',
      message:
          'Verranno aggiunti circa 170 movimenti e trasferimenti degli ultimi sei mesi, più i conti "Contanti" e "Risparmi" se mancano. I tuoi dati restano invariati.',
      action: 'Carica',
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final n = await insertSampleData(ref.read(databaseProvider));
    messenger.showSnackBar(SnackBar(content: Text('Aggiunti $n movimenti e trasferimenti di esempio')));
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final count = ref.read(transactionCountProvider).asData?.value ?? 0;
    final ok = await _confirm(
      context,
      title: 'Eliminare tutti i movimenti?',
      message:
          'Verranno eliminati definitivamente $count movimenti e tutti i trasferimenti tra conti. Conti, categorie, debiti e obiettivi restano (i debiti senza pagamenti). Se vuoi conservarli, esporta prima un backup.',
      action: 'Elimina tutto',
      destructive: true,
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final n = await ref.read(databaseProvider).deleteAllMovements();
    messenger.showSnackBar(SnackBar(content: Text('Eliminati $n movimenti')));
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
              child: const Text('Annulla'),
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
      appBar: AppBar(title: const Text('Impostazioni')),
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
                      const SectionHeader(
                        title: 'Aspetto',
                        subtitle: 'Scegli il tema dell\'app',
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Sistema'),
                            icon: Icon(Icons.brightness_auto_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Chiaro'),
                            icon: Icon(Icons.light_mode_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Scuro'),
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
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: SectionHeader(
                          title: 'Privacy',
                          subtitle: 'Saldi e conti coperti da •••• finché non tocchi l\'occhio',
                        ),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.visibility_off_rounded),
                        title: const Text('Nascondi saldi all\'avvio'),
                        subtitle: const Text(
                          'Saldo del mese, patrimonio e saldi dei conti non sono in chiaro quando apri l\'app',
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
                const AssistantSettingsCard(),
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SectionHeader(
                          title: 'Dati',
                          subtitle: count == null
                              ? 'Salvati solo su questo dispositivo'
                              : '${plural(count, 'movimento salvato', 'movimenti salvati')} su questo dispositivo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: const Icon(Icons.science_rounded),
                        title: const Text('Carica dati di esempio'),
                        subtitle: const Text('Sei mesi di movimenti realistici'),
                        onTap: () => _loadSample(context, ref),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_sweep_rounded,
                          color: AppColors.expense,
                        ),
                        title: const Text(
                          'Elimina tutti i movimenti',
                          style: TextStyle(color: AppColors.expense),
                        ),
                        subtitle: const Text('Conti, categorie, debiti e obiettivi non vengono toccati'),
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
                    child: const Text('Licenze open source'),
                  ),
                ),
                Center(
                  child: Text(
                    'Financee · versione 1.0.0',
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: 'Lavoro',
              subtitle: 'Contratto, retribuzione e benefit',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.work_outline_rounded),
            title: const Text('Stipendio: RAL e RAT'),
            subtitle: Text(
              current == null
                  ? 'Com\'è composta la tua retribuzione, con lo storico'
                  : '${current.title} · RAL '
                        '${hidden ? kHiddenAmount : formatMoney(current.ralCents)}',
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: 'Organizza',
              subtitle: 'Categorie, budget, etichette e schede della barra',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Badge(
              isLabelVisible: alerts > 0,
              label: Text('$alerts'),
              child: const Icon(Icons.category_rounded),
            ),
            title: const Text('Budget e categorie'),
            subtitle: Text(
              alerts > 0
                  ? alerts == 1
                        ? '1 budget oltre la soglia'
                        : '$alerts budget oltre la soglia'
                  : 'Categorie di entrate e uscite, limiti di spesa mensili',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openBudgetsAndCategories(context),
          ),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: const Text('Etichette'),
            subtitle: Text(
              tags.isEmpty
                  ? 'Raggruppa movimenti di categorie diverse'
                  : tags.length <= 3
                  ? tags.map((t) => t.name).join(', ')
                  : '${tags.take(2).map((t) => t.name).join(', ')} e altre '
                        '${tags.length - 2}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openTags(context),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz_rounded),
            title: const Text('Ordine delle schede'),
            subtitle: const Text(
              'Tieni premuta una scheda della barra e trascinala dove vuoi',
            ),
            trailing: order.isDefault
                ? null
                : TextButton(
                    onPressed: order.reset,
                    child: const Text('Ripristina'),
                  ),
          ),
        ],
      ),
    );
  }
}
