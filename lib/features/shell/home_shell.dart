import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/budgets.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/app_logo.dart';
import '../accounts/accounts_screen.dart';
import '../assistant/voice_assistant_sheet.dart';
import '../backup/auto_backup.dart';
import '../budgets/budget_alerts.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home_widget/home_widget_sync.dart';
import '../onboarding/app_tour.dart';
import '../onboarding/onboarding_state.dart';
import '../onboarding/section_hints.dart';
import '../recurring/recurring_screen.dart';
import '../recurring/recurring_service.dart';
import '../recurring/siri_summary.dart';
import '../reports/reports_screen.dart';
import '../transactions/transaction_form_screen.dart';
import '../voice/expense_links.dart';
import '../voice/imported_expenses_sheet.dart';
import '../voice/pending_expense_import.dart';
import '../transactions/transactions_screen.dart';
import 'add_fab.dart';
import 'draggable_tab.dart';
import 'nav_tabs.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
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
    // Widget della schermata Home: si aggiornano quando cambiano i dati.
    ref.listenManual(homeWidgetSyncProvider, (_, _) {});
    // Nomi predefiniti di categorie e conti nella lingua dell'app.
    ref.listenManual(defaultNamesSyncProvider, (_, _) {});
    // Tour della Home: dopo il benvenuto o chiesto dalle impostazioni.
    ref.listenManual(tourPendingProvider, (_, pending) {
      if (pending) _startTour();
    });
    // Suggerimento della scheda aperta, la prima volta.
    ref.listenManual(currentTabProvider, (_, tab) => _showTabHint(tab));
    _links = ref.read(appLinksProvider).listen(
          _openLink,
          onError: (Object _) {},
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      maybeRunAutomaticBackup(ref);
      _importPending();
      _recordRecurring();
      if (ref.read(tourPendingProvider)) _startTour();
    });
  }

  bool _tourRunning = false;

  /// Mostra il tour sulla Home appena la dashboard è pronta.
  Future<void> _startTour() async {
    if (_tourRunning || !mounted) return;
    _tourRunning = true;
    Navigator.of(context).popUntil((r) => r.isFirst);
    _select(AppTab.home);
    // La dashboard carica i dati: si aspetta che il saldo sia a schermo.
    for (var i = 0; i < 50 && TourTargets.balance.currentContext == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
    }
    if (!mounted) return;
    final wide = MediaQuery.sizeOf(context).width >= 840;
    await showAppTour(context, homeTourSteps(wide: wide));
    _tourRunning = false;
    ref.read(tourPendingProvider.notifier).complete();
  }

  void _showTabHint(AppTab tab) {
    final hint = switch (tab) {
      AppTab.home => null,
      AppTab.movements => SectionHint.movements,
      AppTab.accounts => SectionHint.accounts,
      AppTab.reports => SectionHint.reports,
      AppTab.recurring => SectionHint.recurring,
    };
    if (hint == null || _tourRunning) return;
    maybeShowSectionHint(context, ref, hint);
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
            label: l10n.review,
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
            ..showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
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

  /// Pagine nell'ordine di [AppTab]: l'ordine nella barra cambia, le
  /// pagine (e il loro stato) restano le stesse.
  late final Map<AppTab, Widget> _pages = {
    AppTab.home: DashboardScreen(
      onSeeAll: () => _select(AppTab.movements),
      onManageAccounts: () => _select(AppTab.accounts),
      onShowAccount: _showAccount,
      onShowBudgets: () => openBudgetsAndCategories(context),
    ),
    AppTab.movements: const TransactionsScreen(),
    AppTab.accounts: AccountsScreen(onShowMovements: _showAccount),
    AppTab.reports: const ReportsScreen(),
    AppTab.recurring: const RecurringExpensesScreen(initialTab: 1),
  };

  AppTab get _current => ref.read(currentTabProvider);

  void _select(AppTab tab) => ref.read(currentTabProvider.notifier).select(tab);

  void _move(AppTab dragged, AppTab target) =>
      ref.read(tabOrderProvider.notifier).move(dragged, target);

  /// Apre i movimenti filtrati sul conto indicato.
  void _showAccount(int accountId) {
    ref.read(accountFilterProvider.notifier).set(accountId);
    _select(AppTab.movements);
  }

  /// Banner in cima quando un budget arriva alla soglia o la supera (anche
  /// subito dopo aver salvato un movimento). Si chiude da solo.
  void _showBudgetBanner(List<BudgetStatus> rises) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final over = rises.any((s) => s.level == BudgetLevel.over);
    final text = rises.length == 1
        ? budgetAlertMessage(rises.single)
        : l10n.budgetsReachedThreshold(rises.length, rises.map((s) => s.category.name).join(', '));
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
              child: Text(l10n.close),
            ),
            TextButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                openBudgetsAndCategories(context);
              },
              child: Text(l10n.viewBudgets),
            ),
          ],
        ),
      );
    _bannerTimer = Timer(
      const Duration(seconds: 10),
      messenger.hideCurrentMaterialBanner,
    );
  }

  Future<void> _addTransaction() async {
    final messenger = ScaffoldMessenger.of(context);
    // Dalla lista filtrata su un conto, il nuovo movimento parte da quel conto.
    final saved = await openTransactionForm(
      context,
      accountId: _current == AppTab.movements
          ? ref.read(accountFilterProvider)
          : null,
    );
    if (saved == true) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final order = ref.watch(tabOrderProvider);
    final current = ref.watch(currentTabProvider);
    final index = order.indexOf(current);
    // IndexedStack nell'ordine fisso di AppTab: riordinare la barra non
    // ricrea le pagine.
    final body = IndexedStack(
      index: AppTab.values.indexOf(current),
      children: [for (final t in AppTab.values) _pages[t]!],
    );
    Widget draggable(AppTab tab, Widget child) =>
        DraggableTab(tab: tab, onMove: _move, child: child);

    if (width >= 840) {
      final extended = width >= 1200;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              key: TourTargets.navigation,
              extended: extended,
              minExtendedWidth: 220,
              selectedIndex: index,
              onDestinationSelected: (i) => _select(order[i]),
              groupAlignment: -0.85,
              leading: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                child: Column(
                  children: [
                    _Logo(extended: extended),
                    const SizedBox(height: 24),
                    KeyedSubtree(
                      key: TourTargets.add,
                      child: extended
                        ? FloatingActionButton.extended(
                            heroTag: 'add-rail',
                            elevation: 0,
                            onPressed: _addTransaction,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.newTransaction),
                          )
                        : FloatingActionButton(
                            heroTag: 'add-rail',
                            elevation: 0,
                            tooltip: l10n.newTransaction,
                            onPressed: _addTransaction,
                            child: const Icon(Icons.add_rounded),
                          ),
                    ),
                  ],
                ),
              ),
              destinations: [
                for (final t in order)
                  NavigationRailDestination(
                    icon: draggable(t, Icon(t.icon)),
                    selectedIcon: draggable(t, Icon(t.selectedIcon)),
                    label: draggable(t, Text(t.label)),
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
      // Conti e ricorrenti hanno già il loro pulsante per aggiungere.
      floatingActionButton:
          current == AppTab.accounts || current == AppTab.recurring
          ? null
          : AddFab(
              key: TourTargets.add,
              onAdd: _addTransaction,
              onAssistant: () => openVoiceAssistant(context, ref),
            ),
      // Etichette sempre su una riga: se non entrano si rimpiccioliscono.
      bottomNavigationBar: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: navLabelScaler(context, order)),
        child: NavigationBar(
          key: TourTargets.navigation,
          selectedIndex: index,
          onDestinationSelected: (i) => _select(order[i]),
          destinations: [
            for (final t in order)
              draggable(
                t,
                NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selectedIcon),
                  label: t.label,
                  // Niente tooltip: la sua pressione lunga impedirebbe di
                  // trascinare la scheda (l'etichetta è già visibile).
                  tooltip: '',
                ),
              ),
          ],
        ),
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
