import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../providers.dart';

/// Schede della barra di navigazione. L'ordine lo sceglie l'utente (tenendo
/// premuta una scheda e trascinandola), la scheda selezionata è condivisa
/// così anche le card della Home possono aprirne una.
enum AppTab {
  home(Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  movements(Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  accounts(
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
  ),
  reports(Icons.insights_outlined, Icons.insights_rounded),
  recurring(Icons.calendar_month_outlined, Icons.calendar_month_rounded);

  const AppTab(this.icon, this.selectedIcon);

  String get label => switch (this) {
    AppTab.home => l10n.tabHome,
    AppTab.movements => l10n.tabMovements,
    AppTab.accounts => l10n.tabAccounts,
    AppTab.reports => l10n.tabReports,
    AppTab.recurring => l10n.tabRecurring,
  };

  final IconData icon;
  final IconData selectedIcon;
}

/// Margine lasciato a ogni etichetta della barra in basso.
const kNavLabelMargin = 6.0;

/// Fattore (al massimo 1) per cui ridurre le etichette perché la più larga,
/// [widest], stia su una riga nello spazio di una scheda, [slot].
double navLabelFit({required double widest, required double slot}) =>
    widest <= slot || widest <= 0 ? 1 : slot / widest;

/// Scala del testo per le etichette della barra in basso: quella del
/// sistema (con lo stesso limite della barra), ridotta se un'etichetta
/// andrebbe a capo (schermi stretti, testo grande, parole lunghe).
TextScaler navLabelScaler(BuildContext context, List<AppTab> order) {
  final media = MediaQuery.of(context);
  final scaler = media.textScaler.clamp(maxScaleFactor: 1.3);
  final style = Theme.of(
    context,
  ).navigationBarTheme.labelTextStyle?.resolve({WidgetState.selected});
  var widest = 0.0;
  for (final tab in order) {
    final painter = TextPainter(
      text: TextSpan(text: tab.label, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    widest = widest < painter.width ? painter.width : widest;
    painter.dispose();
  }
  final width = media.size.width - media.padding.horizontal;
  final fit = navLabelFit(
    widest: widest,
    slot: width / order.length - kNavLabelMargin,
  );
  if (fit == 1) return scaler;
  // Il testo non si restringe in modo esattamente proporzionale (i glifi si
  // arrotondano): un po' di margine in più.
  return TextScaler.linear(scaler.scale(100) / 100 * fit * 0.96);
}

/// Ordine predefinito delle schede.
const kDefaultTabOrder = AppTab.values;

/// Ordine salvato ([names]) reso valido: nomi sconosciuti o ripetuti
/// scartati, schede mancanti (es. aggiunte in una versione nuova) in fondo.
List<AppTab> parseTabOrder(List<String>? names) {
  final order = <AppTab>[];
  for (final name in names ?? const <String>[]) {
    final tab = AppTab.values.where((t) => t.name == name).firstOrNull;
    if (tab != null && !order.contains(tab)) order.add(tab);
  }
  return [...order, ...kDefaultTabOrder.where((t) => !order.contains(t))];
}

/// Sposta [dragged] al posto di [target]: le schede in mezzo scorrono di
/// una posizione.
List<AppTab> moveTab(List<AppTab> order, AppTab dragged, AppTab target) {
  if (dragged == target) return order;
  final to = order.indexOf(target);
  return [...order]
    ..remove(dragged)
    ..insert(to, dragged);
}

class TabOrderNotifier extends Notifier<List<AppTab>> {
  static const key = 'nav_tab_order';

  @override
  List<AppTab> build() =>
      parseTabOrder(ref.watch(sharedPreferencesProvider).getStringList(key));

  void move(AppTab dragged, AppTab target) =>
      _save(moveTab(state, dragged, target));

  void reset() => _save(kDefaultTabOrder);

  bool get isDefault => _sameOrder(state, kDefaultTabOrder);

  void _save(List<AppTab> order) {
    if (_sameOrder(order, state)) return;
    state = order;
    ref.read(sharedPreferencesProvider).setStringList(key, [
      for (final t in order) t.name,
    ]);
  }

  static bool _sameOrder(List<AppTab> a, List<AppTab> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((s) => s);
}

final tabOrderProvider = NotifierProvider<TabOrderNotifier, List<AppTab>>(
  TabOrderNotifier.new,
);

/// Scheda selezionata (all'avvio sempre la Home).
class CurrentTabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.home;

  void select(AppTab tab) => state = tab;
}

final currentTabProvider = NotifierProvider<CurrentTabNotifier, AppTab>(
  CurrentTabNotifier.new,
);
