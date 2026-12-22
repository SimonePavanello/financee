import 'dart:io';

import 'package:financee/core/theme/app_theme.dart';
import 'package:financee/features/shell/draggable_tab.dart';
import 'package:financee/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:financee/features/shell/nav_tabs.dart';
import 'package:flutter/material.dart';
import 'package:financee/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ordine delle schede', () {
    test('predefinito: Home, Movimenti, Conti, Report, Ricorrenti', () {
      expect(parseTabOrder(null), [
        AppTab.home,
        AppTab.movements,
        AppTab.accounts,
        AppTab.reports,
        AppTab.recurring,
      ]);
    });

    test(
      'salvato: scarta nomi sconosciuti e doppioni, aggiunge i mancanti',
      () {
        expect(
          parseTabOrder(['recurring', 'categories', 'home', 'recurring']),
          [
            AppTab.recurring,
            AppTab.home,
            AppTab.movements,
            AppTab.accounts,
            AppTab.reports,
          ],
        );
      },
    );

    test('spostare una scheda al posto di un\'altra', () {
      const order = kDefaultTabOrder;
      // In avanti: Home al posto di Conti.
      expect(moveTab(order, AppTab.home, AppTab.accounts), [
        AppTab.movements,
        AppTab.accounts,
        AppTab.home,
        AppTab.reports,
        AppTab.recurring,
      ]);
      // All'indietro: Ricorrenti al posto di Movimenti.
      expect(moveTab(order, AppTab.recurring, AppTab.movements), [
        AppTab.home,
        AppTab.recurring,
        AppTab.movements,
        AppTab.accounts,
        AppTab.reports,
      ]);
      expect(moveTab(order, AppTab.home, AppTab.home), order);
    });

    test('lo spostamento viene salvato e si può ripristinare', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);

      final notifier = c.read(tabOrderProvider.notifier);
      expect(notifier.isDefault, isTrue);
      notifier.move(AppTab.recurring, AppTab.home);
      expect(c.read(tabOrderProvider).first, AppTab.recurring);
      expect(prefs.getStringList(TabOrderNotifier.key)?.first, 'recurring');
      expect(notifier.isDefault, isFalse);

      notifier.reset();
      expect(c.read(tabOrderProvider), kDefaultTabOrder);
    });
  });

  testWidgets('tenendo premuta una scheda la si sposta nella barra', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: _Bar()),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_Bar)),
    );

    // Un tocco breve seleziona la scheda e non la sposta.
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(container.read(currentTabProvider), AppTab.reports);
    expect(container.read(tabOrderProvider), kDefaultTabOrder);

    // Pressione lunga su Ricorrenti, trascinata su Home.
    final from = tester.getCenter(find.text('Ricorrenti'));
    final to = tester.getCenter(find.text('Home'));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 600));
    // Nessun tooltip col nome (avrebbe preso lui la pressione lunga): oltre
    // all'etichetta c'è solo la scheda sollevata, che segue il dito.
    expect(find.text('Ricorrenti'), findsNWidgets(2));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(container.read(tabOrderProvider).first, AppTab.recurring);
    expect(prefs.getStringList(TabOrderNotifier.key)?.first, 'recurring');
    // La scheda selezionata resta la stessa.
    expect(container.read(currentTabProvider), AppTab.reports);
  });
  group('etichette della barra su una riga', () {
    setUpAll(() async {
      // Il font vero dell'app, per misurare come sul telefono.
      final loader = FontLoader('PlusJakartaSans');
      for (final w in ['Medium', 'Bold']) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(
              File('assets/fonts/PlusJakartaSans-$w.ttf').readAsBytesSync(),
            ),
          ),
        );
      }
      await loader.load();
    });
    tearDown(() => setAppLanguage(AppLanguage.it));

    test('riduce solo quando serve', () {
      expect(navLabelFit(widest: 60, slot: 69), 1);
      expect(navLabelFit(widest: 80, slot: 64), closeTo(0.8, 1e-9));
    });

    for (final language in AppLanguage.values) {
      for (final (width, scale) in [(375.0, 1.0), (320.0, 1.0), (375.0, 1.3)]) {
        testWidgets('${language.name}, ${width.toInt()} px, testo x$scale', (
          tester,
        ) async {
          setAppLanguage(language);
          late TextScaler scaler;
          late TextStyle style;
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: MaterialApp(
                theme: AppTheme.light,
                home: Builder(
                  builder: (context) {
                    scaler = navLabelScaler(context, kDefaultTabOrder);
                    style = Theme.of(context).navigationBarTheme.labelTextStyle!
                        .resolve({WidgetState.selected})!;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          );
          final slot = width / kDefaultTabOrder.length - kNavLabelMargin;
          for (final tab in kDefaultTabOrder) {
            final painter = TextPainter(
              text: TextSpan(text: tab.label, style: style),
              textDirection: TextDirection.ltr,
              textScaler: scaler,
            )..layout();
            expect(
              painter.width,
              lessThanOrEqualTo(slot + 0.01),
              reason: tab.label,
            );
            painter.dispose();
          }
          // Su un telefono normale, testo normale: nessuna riduzione.
          if (width == 375 && scale == 1) {
            expect(scaler.scale(100), 100);
          }
        });
      }
    }
  });
}

/// La barra come in HomeShell, senza le pagine.
class _Bar extends ConsumerWidget {
  const _Bar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(tabOrderProvider);
    final current = ref.watch(currentTabProvider);
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: order.indexOf(current),
        onDestinationSelected: (i) =>
            ref.read(currentTabProvider.notifier).select(order[i]),
        destinations: [
          for (final t in order)
            DraggableTab(
              tab: t,
              onMove: ref.read(tabOrderProvider.notifier).move,
              child: NavigationDestination(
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
    );
  }
}
