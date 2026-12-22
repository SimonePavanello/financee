import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/currency.dart';
import 'core/utils/formatters.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/onboarding/onboarding_state.dart';
import 'features/shell/home_shell.dart';
import 'l10n/l10n.dart';
import 'providers.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    // I formattatori sono funzioni globali: la valuta va impostata prima
    // che qualunque schermata costruisca i suoi testi.
    setDisplayCurrency(currency);
    // Lo stesso per la lingua dei testi, delle date e dei numeri.
    final language = ref.watch(appLanguageProvider);
    setAppLanguage(language);
    return MaterialApp(
      title: 'Financee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) =>
          _RebuildScope(currency: currency, language: language, child: child!),
      home: ref.watch(onboardingDoneProvider)
          ? const HomeShell()
          : const OnboardingScreen(),
    );
  }
}

/// Quando cambiano la valuta o la lingua ricostruisce tutte le schermate
/// aperte (anche quelle sotto nello stack di navigazione), così nessun
/// importo resta col simbolo vecchio e nessun testo nella lingua di prima.
/// Lo stato delle schermate non si perde.
class _RebuildScope extends StatefulWidget {
  const _RebuildScope({
    required this.currency,
    required this.language,
    required this.child,
  });

  final AppCurrency currency;
  final AppLanguage language;
  final Widget child;

  @override
  State<_RebuildScope> createState() => _RebuildScopeState();
}

class _RebuildScopeState extends State<_RebuildScope> {
  @override
  void didUpdateWidget(_RebuildScope old) {
    super.didUpdateWidget(old);
    if (old.currency != widget.currency || old.language != widget.language) {
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
