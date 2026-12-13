import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/currency.dart';
import 'core/utils/formatters.dart';
import 'features/settings/currency_widgets.dart';
import 'features/shell/home_shell.dart';
import 'providers.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    // I formattatori sono funzioni globali: la valuta va impostata prima
    // che qualunque schermata costruisca i suoi testi.
    setDisplayCurrency(currency);
    return MaterialApp(
      title: 'Financee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) =>
          _CurrencyScope(currency: currency, child: child!),
      home: ref.watch(currencyChosenProvider)
          ? const HomeShell()
          : const CurrencySetupScreen(),
    );
  }
}

/// Quando cambia la valuta ricostruisce tutte le schermate aperte (anche
/// quelle sotto nello stack di navigazione), così nessun importo resta
/// col simbolo vecchio. Lo stato delle schermate non si perde.
class _CurrencyScope extends StatefulWidget {
  const _CurrencyScope({required this.currency, required this.child});

  final AppCurrency currency;
  final Widget child;

  @override
  State<_CurrencyScope> createState() => _CurrencyScopeState();
}

class _CurrencyScopeState extends State<_CurrencyScope> {
  @override
  void didUpdateWidget(_CurrencyScope old) {
    super.didUpdateWidget(old);
    if (old.currency != widget.currency) {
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
