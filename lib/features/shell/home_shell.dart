import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/budgets.dart';
import '../../providers.dart';
import '../../widgets/app_logo.dart';
import '../accounts/accounts_screen.dart';
import '../assistant/voice_assistant_sheet.dart';
import '../backup/auto_backup.dart';
import '../budgets/budget_alerts.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../recurring/recurring_service.dart';
import '../recurring/siri_summary.dart';
import '../reports/reports_screen.dart';
import '../transactions/transaction_form_screen.dart';
import '../voice/expense_links.dart';
import '../voice/imported_expenses_sheet.dart';
import '../voice/pending_expense_import.dart';
import '../transactions/transactions_screen.dart';
import 'add_fab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _destinations = [
  _Destination('Home', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  _Destination('Movimenti', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  _Destination('Conti', Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet_rounded),
  _Destination('Report', Icons.insights_outlined, Icons.insights_rounded),
  _Destination('Categorie', Icons.category_outlined, Icons.category_rounded),
];

const _movementsTab = 1;
const _accountsTab = 2;
const _categoriesTab = 4;

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  int _index = 0;
  Timer? _bannerTimer;
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Avvisi dei budget: banner in app (le notifiche le manda il provider).
    ref.listenManual(budgetRisesProvider, (_, rises) {
      if (rises.isNotEmpty) _showBudgetBanner(rises);
    });
    // Spese arrivate da Siri, dall'assistente Google o da un collegamento.
    ref.listenManual(pendingExpenseImportProvider, (_, result) {
      if (result != null && !result.isEmpty) _showImported(result);
    });
    // Promemoria delle spese ricorrenti: si riprogrammano a ogni modifica.
    ref.listenManual(recurringRemindersSyncProvider, (_, _) {});
    // Riepilogo delle scadenze per il comando Siri "spese previste".
    ref.listenManual(siriSummarySyncProvider, (_, _) {});
    _links = ref.read(appLinksProvider).listen(
          _openLink,
          onError: (Object _) {},
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      maybeRunAutomaticBackup(ref);
      _importPending();
      _recordRecurring();
    });
  }

  /// Registra le spese ricorrenti automatiche arrivate a scadenza.
  void _recordRecurring() {
    if (!mounted) return;
    runRecurringAutoRecord(ref, ScaffoldMessenger.maybeOf(context)).ignore();
  }

  void _importPending() =>
      ref.read(pendingExpenseImportProvider.notifier).run().ignore();

  /// Avviso "2 spese aggiunte da Siri" con il riepilogo da rivedere.
  void _showImported(ExpenseImportResult result) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(capitalize(result.message)),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'Rivedi',
            onPressed: () => showImportedExpensesSheet(context, result),
          ),
        ),
      );
  }

  /// financee://spesa/nuova… apre il modulo compilato (o salva subito con
  /// salva=1); financee://assistente apre l'assistente vocale.
  Future<void> _openLink(Uri uri) async {
    final link = parseFinanceeLink(uri);
    if (link == null || !mounted) return;
    final importer = ref.read(pendingExpenseImportProvider.notifier);
    switch (link) {
      case AssistantLink():
        await openVoiceAssistant(context, ref);
      case NewExpenseLink(:final expense, save: true):
        await importer.addAndImport(expense);
      case NewExpenseLink(:final expense):
        final draft = await importer.draftFor(expense);
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        final saved = await openTransactionForm(context, draft: draft);
        if (saved == true) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Movimento salvato')));
        }
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _links?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      maybeRunAutomaticBackup(ref);
      _importPending();
      _recordRecurring();
    }
  }

  late final List<Widget> _pages = [
    DashboardScreen(
      onSeeAll: () => _select(_movementsTab),
      onManageAccounts: () => _select(_accountsTab),
      onShowAccount: _showAccount,
      onShowBudgets: () => _select(_categoriesTab),
    ),
    const TransactionsScreen(),
    AccountsScreen(onShowMovements: _showAccount),
    const ReportsScreen(),
    const CategoriesScreen(),
  ];

  void _select(int i) => setState(() => _index = i);

  /// Apre i movimenti filtrati sul conto indicato.
  void _showAccount(int accountId) {
    ref.read(accountFilterProvider.notifier).set(accountId);
    _select(_movementsTab);
  }

  /// Banner in cima quando un budget arriva alla soglia o la supera (anche
  /// subito dopo aver salvato un movimento). Si chiude da solo.
  void _showBudgetBanner(List<BudgetStatus> rises) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final over = rises.any((s) => s.level == BudgetLevel.over);
    final text = rises.length == 1
        ? budgetAlertMessage(rises.single)
        : '${rises.length} budget hanno raggiunto la soglia: '
              '${rises.map((s) => s.category.name).join(', ')}.';
    _bannerTimer?.cancel();
    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          leading: Icon(
            Icons.warning_amber_rounded,
            color: over ? AppColors.expense : AppColors.warning,
          ),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              child: const Text('Chiudi'),
            ),
            TextButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                Navigator.of(context).popUntil((r) => r.isFirst);
                _select(_categoriesTab);
              },
              child: const Text('Vedi budget'),
            ),
          ],
        ),
      );
    _bannerTimer = Timer(
      const Duration(seconds: 10),
      messenger.hideCurrentMaterialBanner,
    );
  }

  /// Icona della scheda con il numero di budget oltre la soglia.
  Widget _icon(int index, IconData icon, int alerts) =>
      index == _categoriesTab && alerts > 0
      ? Badge(label: Text('$alerts'), child: Icon(icon))
      : Icon(icon);

  Future<void> _addTransaction() async {
    final messenger = ScaffoldMessenger.of(context);
    // Dalla lista filtrata su un conto, il nuovo movimento parte da quel conto.
    final saved = await openTransactionForm(
      context,
      accountId: _index == _movementsTab ? ref.read(accountFilterProvider) : null,
    );
    if (saved == true) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Movimento salvato')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final alerts = (ref.watch(currentBudgetStatusesProvider).asData?.value ??
            const <BudgetStatus>[])
        .where((s) => s.level != BudgetLevel.ok)
        .length;
    final body = IndexedStack(index: _index, children: _pages);

    if (width >= 840) {
      final extended = width >= 1200;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extended,
              minExtendedWidth: 220,
              selectedIndex: _index,
              onDestinationSelected: _select,
              groupAlignment: -0.85,
              leading: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                child: Column(
                  children: [
                    _Logo(extended: extended),
                    const SizedBox(height: 24),
                    extended
                        ? FloatingActionButton.extended(
                            heroTag: 'add-rail',
                            elevation: 0,
                            onPressed: _addTransaction,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Nuovo movimento'),
                          )
                        : FloatingActionButton(
                            heroTag: 'add-rail',
                            elevation: 0,
                            tooltip: 'Nuovo movimento',
                            onPressed: _addTransaction,
                            child: const Icon(Icons.add_rounded),
                          ),
                  ],
                ),
              ),
              destinations: [
                for (final (i, d) in _destinations.indexed)
                  NavigationRailDestination(
                    icon: _icon(i, d.icon, alerts),
                    selectedIcon: _icon(i, d.selectedIcon, alerts),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      floatingActionButton: _index == _accountsTab || _index == _categoriesTab
          ? null
          : AddFab(
              onAdd: _addTransaction,
              onAssistant: () => openVoiceAssistant(context, ref),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final (i, d) in _destinations.indexed)
            NavigationDestination(
              icon: _icon(i, d.icon, alerts),
              selectedIcon: _icon(i, d.selectedIcon, alerts),
              label: d.label,
            ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    const mark = AppLogo();
    if (!extended) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 12),
        Text(
          'Financee',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
