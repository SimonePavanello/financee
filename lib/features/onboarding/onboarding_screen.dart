import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../data/default_categories.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/common.dart';
import '../backup/restore_backup_screen.dart';
import '../settings/currency_widgets.dart';
import '../settings/settings_screen.dart';
import 'onboarding_state.dart';

/// Dà nome e saldo iniziale al primo conto, ma solo se è ancora quello
/// creato in automatico e non ci sono movimenti (non dopo un ripristino).
/// Restituisce `true` se l'ha modificato.
Future<bool> setUpFirstAccount(
  AppDatabase db, {
  required String name,
  required int initialBalanceCents,
}) async {
  final accounts = await db.getAccounts();
  final count = await db.watchTransactionCount().first;
  if (accounts.length != 1 || count > 0) return false;
  final account = accounts.single;
  await db.updateAccount(
    account.copyWith(
      name: name.trim().isEmpty ? account.name : name.trim(),
      initialBalanceCents: initialBalanceCents,
    ),
  );
  return true;
}

/// Benvenuto al primo avvio: tre pagine su cosa fa l'app e come sono
/// organizzati i dati, poi la configurazione (lingua, valuta, primo conto).
/// Alla fine parte il tour della Home.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 4;
  static const _setupPage = _pageCount - 1;

  final _pages = PageController();
  int _page = 0;

  late AppCurrency _currency = suggestedCurrency(
    WidgetsBinding.instance.platformDispatcher.locale
        .toLanguageTag()
        .replaceAll('-', '_'),
  );
  final _accountName = TextEditingController();
  final _initialBalance = TextEditingController();

  /// Il nome del conto segue la lingua finché non lo si modifica.
  bool _nameEdited = false;
  String? _balanceError;
  bool _saving = false;

  /// Dopo un ripristino i conti ci sono già: niente primo conto da creare.
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    _accountName.text = kDefaultAccount.name;
  }

  @override
  void dispose() {
    _pages.dispose();
    _accountName.dispose();
    _initialBalance.dispose();
    super.dispose();
  }

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeOutCubic,
  );

  Future<void> _pickCurrency() async {
    final picked = await showCurrencyPicker(context, _currency);
    if (picked != null) setState(() => _currency = picked);
  }

  Future<void> _restore() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RestoreBackupScreen()),
    );
    final count = await ref
        .read(databaseProvider)
        .watchTransactionCount()
        .first;
    if (mounted) setState(() => _restored = count > 0);
  }

  Future<void> _finish() async {
    final text = _initialBalance.text.trim();
    final initial = text.isEmpty ? 0 : parseSignedAmountToCents(text);
    if (initial == null) {
      setState(() => _balanceError = l10n.invalidAmount);
      return;
    }
    setState(() => _saving = true);
    await setUpFirstAccount(
      ref.read(databaseProvider),
      name: _accountName.text,
      initialBalanceCents: initial,
    );
    ref.read(tourPendingProvider.notifier).request();
    ref.read(currencyProvider.notifier).set(_currency);
    ref.read(onboardingDoneProvider.notifier).complete();
  }

  @override
  Widget build(BuildContext context) {
    // Cambiando lingua, il nome proposto per il conto si traduce.
    ref.listen(appLanguageProvider, (_, _) {
      if (!_nameEdited) _accountName.text = kDefaultAccount.name;
    });
    final isSetup = _page == _setupPage;
    final pages = [
      _InfoPage(
        header: const AppLogo(size: 72),
        title: l10n.welcomeToFinancee,
        message: l10n.onboardingWelcomeMessage,
        rows: [
          _InfoRow(Icons.bolt_rounded, l10n.onboardingFeatureTrack),
          _InfoRow(Icons.donut_large_rounded, l10n.onboardingFeatureBudgets),
          _InfoRow(Icons.insights_rounded, l10n.onboardingFeatureReports),
        ],
      ),
      _InfoPage(
        header: const _PageIcon(Icons.account_tree_rounded),
        title: l10n.onboardingDataTitle,
        message: l10n.onboardingDataMessage,
        rows: [
          _InfoRow(
            Icons.account_balance_wallet_rounded,
            l10n.onboardingDataAccounts,
            title: l10n.tabAccounts,
          ),
          _InfoRow(
            Icons.receipt_long_rounded,
            l10n.onboardingDataMovements,
            title: l10n.tabMovements,
          ),
          _InfoRow(
            Icons.category_rounded,
            l10n.onboardingDataCategories,
            title: l10n.onboardingDataCategoriesTitle,
          ),
          _InfoRow(
            Icons.event_repeat_rounded,
            l10n.onboardingDataPlanning,
            title: l10n.onboardingDataPlanningTitle,
          ),
        ],
      ),
      _InfoPage(
        header: const _PageIcon(Icons.lock_rounded),
        title: l10n.onboardingPrivacyTitle,
        message: l10n.onboardingPrivacyMessage,
        rows: [
          _InfoRow(Icons.smartphone_rounded, l10n.onboardingPrivacyDevice),
          _InfoRow(Icons.backup_rounded, l10n.onboardingPrivacyBackup),
          _InfoRow(Icons.auto_awesome_rounded, l10n.onboardingPrivacyAssistant),
        ],
      ),
      _setup(context),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => showLanguagePicker(context, ref),
                    icon: const Icon(Icons.translate_rounded, size: 20),
                    label: Text(ref.watch(appLanguageProvider).nativeName),
                  ),
                  const Spacer(),
                  if (!isSetup)
                    TextButton(
                      onPressed: () => _goTo(_setupPage),
                      child: Text(l10n.skip),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (p) => setState(() => _page = p),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: PageContainer(
                maxWidth: 560,
                child: Column(
                  children: [
                    _Dots(count: _pageCount, current: _page),
                    const SizedBox(height: 16),
                    GradientButton(
                      label: isSetup ? l10n.onboardingStart : l10n.tourNext,
                      icon: Icons.arrow_forward_rounded,
                      loading: _saving,
                      onPressed: isSetup ? _finish : () => _goTo(_page + 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        PageContainer(
          maxWidth: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.onboardingSetupTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingSetupMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.currency_exchange_rounded),
                  title: Text(l10n.currency),
                  subtitle: Text(
                    '${capitalize(_currency.displayName)} (${_currency.code})',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickCurrency,
                ),
              ),
              const SizedBox(height: 16),
              if (_restored)
                AppCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.income,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.onboardingRestored)),
                    ],
                  ),
                )
              else
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: l10n.onboardingFirstAccount,
                        subtitle: l10n.onboardingFirstAccountSubtitle,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _accountName,
                        maxLength: 40,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: l10n.onboardingAccountName,
                          hintText: l10n.accountNameHint,
                          counterText: '',
                        ),
                        onChanged: (_) => _nameEdited = true,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _initialBalance,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [
                          TextInputFormatter.withFunction(
                            (oldValue, newValue) =>
                                RegExp(r'^-?\d{0,9}([.,]\d{0,2})?$')
                                    .hasMatch(newValue.text)
                                ? newValue
                                : oldValue,
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.initialBalance,
                          hintText: centsToInput(0),
                          prefixText: '${_currency.symbol} ',
                          errorText: _balanceError,
                          helperText: l10n.initialBalanceHelpNew,
                          helperMaxLines: 2,
                        ),
                        onChanged: (_) {
                          if (_balanceError != null) {
                            setState(() => _balanceError = null);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _restore,
                icon: const Icon(Icons.settings_backup_restore_rounded),
                label: Text(l10n.onboardingHaveBackup),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow {
  const _InfoRow(this.icon, this.text, {this.title});

  final IconData icon;
  final String text;
  final String? title;
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.header,
    required this.title,
    required this.message,
    required this.rows,
  });

  final Widget header;
  final String title;
  final String message;
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        PageContainer(
          maxWidth: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: header),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: muted),
              ),
              const SizedBox(height: 28),
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.indigo.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(row.icon, color: AppColors.indigo),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (row.title case final title?)
                              Text(
                                title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.only(
                                top: row.title == null ? 11 : 2,
                              ),
                              child: Text(
                                row.text,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: row.title == null ? null : muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PageIcon extends StatelessWidget {
  const _PageIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    height: 72,
    decoration: BoxDecoration(
      gradient: AppColors.buttonGradient,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Icon(icon, color: Colors.white, size: 36),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: l10n.tourStepCounter(current + 1, count),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == current ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == current ? AppColors.indigo : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
