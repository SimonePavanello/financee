import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/budgets.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import '../debts/debt_widgets.dart';
import 'budget_alerts.dart';

/// Verde sotto la soglia, arancio oltre la soglia, rosso oltre il budget.
Color budgetLevelColor(BudgetLevel level) => switch (level) {
  BudgetLevel.ok => AppColors.income,
  BudgetLevel.warning => AppColors.warning,
  BudgetLevel.over => AppColors.expense,
};

/// Frase breve sullo stato: "Restano 120,00 €", "Superato di 30,00 €".
String budgetStatusText(BudgetStatus s) => s.level == BudgetLevel.over
    ? l10n.overBy(formatMoney(-s.remainingCents))
    : l10n.remaining(formatMoney(s.remainingCents));

/// "A questo ritmo spenderai 420,00 € su 350,00 €", se c'è una proiezione.
String? budgetProjectionText(BudgetStatus s) => s.projectedCents == null
    ? null
    : l10n.atThisPaceSpend(formatMoney(s.projectedCents!), formatMoney(s.limitCents));

/// Riga di un budget: categoria, speso su budget, barra e proiezione.
class BudgetTile extends StatelessWidget {
  const BudgetTile({super.key, required this.status, this.onTap});

  final BudgetStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final s = status;
    final color = budgetLevelColor(s.level);
    // Superato il budget, la proiezione non aggiunge niente.
    final projection = s.level == BudgetLevel.over
        ? null
        : budgetProjectionText(s);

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
                  CategoryAvatar.of(s.category, size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SensitiveText(
                          visibleText:
                              l10n.amountOf(formatMoney(s.spentCents), formatMoney(s.limitCents)),
                          hiddenText: l10n.amountOf(kHiddenAmount, kHiddenAmount),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPercent(s.ratio),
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
                    DebtProgressBar(
                      progress: s.ratio.clamp(0, 1).toDouble(),
                      color: color,
                    ),
                    const SizedBox(height: 8),
                    SensitiveText(
                      visibleText: budgetStatusText(s),
                      hiddenText: s.level == BudgetLevel.over
                          ? l10n.budgetExceeded
                          : l10n.withinBudget,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: s.level == BudgetLevel.ok ? muted : color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (s.fixedDueCents > 0) ...[
                      const SizedBox(height: 2),
                      SensitiveText(
                        visibleText: s.freeCents < 0
                            ? l10n.budgetFixedDueOver(
                                formatMoney(s.fixedDueCents),
                                formatMoney(-s.freeCents),
                              )
                            : l10n.budgetFixedDue(
                                formatMoney(s.fixedDueCents),
                                formatMoney(s.freeCents),
                              ),
                        hiddenText: l10n.budgetFixedDueHidden,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: s.freeCents < 0 ? AppColors.warning : muted,
                          fontWeight: s.freeCents < 0 ? FontWeight.w600 : null,
                        ),
                      ),
                    ],
                    if (projection != null) ...[
                      const SizedBox(height: 2),
                      SensitiveText(
                        visibleText: projection,
                        hiddenText: s.willExceed
                            ? l10n.willExceedAtPace
                            : l10n.willStayAtPace,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: s.willExceed ? AppColors.warning : muted,
                          fontWeight: s.willExceed ? FontWeight.w600 : null,
                        ),
                      ),
                    ],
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

/// Sezione "Budget" in cima alle categorie di spesa: i budget del mese in
/// corso e il pulsante per aggiungerne.
class BudgetsSection extends ConsumerWidget {
  const BudgetsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final statuses =
        ref.watch(currentBudgetStatusesProvider).asData?.value ?? const [];
    final categories = ref.watch(categoriesProvider).asData?.value ?? const [];
    final free = categories
        .where((c) => c.type == TxType.expense)
        .where((c) => !statuses.any((s) => s.category.id == c.id))
        .toList();
    final spent = statuses.fold<int>(0, (t, s) => t + s.spentCents);
    final limit = statuses.fold<int>(0, (t, s) => t + s.limitCents);

    final add = TextButton.icon(
      onPressed: free.isEmpty ? null : () => showBudgetEditor(context),
      icon: const Icon(Icons.add_rounded),
      label: Text(l10n.add),
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.budgetsOfMonth(formatMonthName(now)),
            subtitle: statuses.isEmpty
                ? null
                : l10n.spentOf(formatMoney(spent), formatMoney(limit)),
            hiddenSubtitle: l10n.spentOf(kHiddenAmount, kHiddenAmount),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                add,
                IconButton(
                  tooltip: l10n.budgetAlerts,
                  onPressed: () => showBudgetSettings(context),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),
          ),
          if (statuses.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
              child: Text(
                l10n.budgetsEmptyMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final (i, s) in statuses.indexed) ...[
              if (i > 0) const Divider(height: 1),
              BudgetTile(
                status: s,
                onTap: () => showBudgetEditor(
                  context,
                  category: s.category,
                  amountCents: s.limitCents,
                ),
              ),
            ],
        ],
      ),
    );
  }
}

/// Scheda della Home con i budget oltre la soglia nel mese [month].
/// Restituisce un widget vuoto se non ce ne sono.
class BudgetAlertsCard extends ConsumerWidget {
  const BudgetAlertsCard({super.key, required this.month, this.onOpen});

  final DateTime month;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses =
        ref.watch(budgetStatusesProvider(month)).asData?.value ?? const [];
    final alerts = statuses.where((s) => s.level != BudgetLevel.ok).toList();
    if (alerts.isEmpty) return const SizedBox.shrink();
    final over = alerts.where((s) => s.level == BudgetLevel.over).length;
    final color = over > 0 ? AppColors.expense : AppColors.warning;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    over > 0
                        ? (over == 1
                              ? l10n.oneBudgetExceeded
                              : l10n.budgetsExceeded(over))
                        : (alerts.length == 1
                              ? l10n.oneBudgetNearLimit
                              : l10n.budgetsNearLimit(alerts.length)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (onOpen != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
            for (final s in alerts) BudgetTile(status: s),
          ],
        ),
      ),
    );
  }
}

/// Imposta, modifica o elimina il budget di una categoria di spesa. Senza
/// [category] fa scegliere tra quelle che non hanno ancora un budget.
Future<void> showBudgetEditor(
  BuildContext context, {
  CategoryEntity? category,
  int? amountCents,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) =>
      BudgetEditorSheet(category: category, amountCents: amountCents),
);

/// Campo per l'importo del budget (euro, al massimo due decimali).
final budgetAmountFormatter = TextInputFormatter.withFunction(
  (oldValue, newValue) =>
      RegExp(r'^\d{0,7}([.,]\d{0,2})?$').hasMatch(newValue.text)
      ? newValue
      : oldValue,
);

class BudgetEditorSheet extends ConsumerStatefulWidget {
  const BudgetEditorSheet({super.key, this.category, this.amountCents});

  final CategoryEntity? category;
  final int? amountCents;

  @override
  ConsumerState<BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends ConsumerState<BudgetEditorSheet> {
  late final _amount = TextEditingController(
    text: widget.amountCents == null ? '' : centsToInput(widget.amountCents!),
  );
  CategoryEntity? _category;
  String? _error;
  bool _saving = false;

  bool get _isNew => widget.amountCents == null;

  @override
  void initState() {
    super.initState();
    _category = widget.category;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final category = _category;
    if (category == null) {
      setState(() => _error = l10n.chooseCategory);
      return;
    }
    final cents = parseAmountToCents(_amount.text);
    if (cents == null || cents <= 0) {
      setState(() => _error = l10n.enterAmountAboveZero);
      return;
    }
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    await ref.read(databaseProvider).setBudget(category.id, cents);
    navigator.pop();
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    await ref.read(databaseProvider).deleteBudget(widget.category!.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statuses =
        ref.watch(currentBudgetStatusesProvider).asData?.value ?? const [];
    final options = (ref.watch(categoriesProvider).asData?.value ?? const [])
        .where((c) => c.type == TxType.expense)
        .where((c) => !statuses.any((s) => s.category.id == c.id))
        .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isNew ? l10n.newBudget : l10n.budgetOf(widget.category!.name),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.limitPerMonth,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (widget.category == null) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in options)
                    ChoiceChip(
                      avatar: CategoryAvatar.of(c, size: 24),
                      label: Text(c.name),
                      selected: _category?.id == c.id,
                      onSelected: (_) => setState(() {
                        _category = c;
                        _error = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            TextField(
              controller: _amount,
              autofocus: widget.category != null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [budgetAmountFormatter],
              decoration: InputDecoration(
                labelText: l10n.monthlyBudget,
                hintText: centsToInput(0),
                prefixText: '$currencySymbol ',
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: _isNew ? l10n.createBudget : l10n.saveBudget,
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
                label: Text(l10n.deleteBudget),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Impostazioni degli avvisi: soglia e notifiche.
Future<void> showBudgetSettings(BuildContext context) => showModalBottomSheet(
  context: context,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => const BudgetSettingsSheet(),
);

class BudgetSettingsSheet extends ConsumerWidget {
  const BudgetSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final percent = ref.watch(budgetWarningPercentProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.budgetAlerts,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.budgetAlertsExplanation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: [
              for (final p in kBudgetWarningPercentOptions)
                ButtonSegment(value: p, label: Text('$p%')),
            ],
            selected: {percent},
            onSelectionChanged: (s) =>
                ref.read(budgetWarningPercentProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 12),
          const BudgetNotificationsSwitch(),
        ],
      ),
    );
  }
}

/// Interruttore delle notifiche dei budget (solo su Android e iOS).
class BudgetNotificationsSwitch extends ConsumerWidget {
  const BudgetNotificationsSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!budgetNotificationsSupported) return const SizedBox.shrink();
    final enabled = ref.watch(budgetNotificationsEnabledProvider);
    final notifier = ref.read(budgetNotificationsEnabledProvider.notifier);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.notifications),
      subtitle: Text(
        l10n.alsoOutsideAppNoAmounts,
      ),
      value: enabled,
      onChanged: (on) async {
        if (!on) return notifier.disable();
        final messenger = ScaffoldMessenger.of(context);
        final granted = await notifier.enable();
        if (!granted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                l10n.notificationsPermissionDenied,
              ),
            ),
          );
        }
      },
    );
  }
}
