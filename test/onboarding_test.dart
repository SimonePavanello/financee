import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/backup/backup.dart';
import 'package:financee/features/onboarding/app_tour.dart';
import 'package:financee/features/onboarding/onboarding_screen.dart';
import 'package:financee/features/onboarding/onboarding_state.dart';
import 'package:financee/features/onboarding/section_hints.dart';
import 'package:financee/l10n/l10n.dart';
import 'package:financee/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container([
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(p)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('stato della guida', () {
    test('installazione nuova: benvenuto da fare', () async {
      final c = await _container();
      expect(c.read(onboardingDoneProvider), isFalse);
      expect(c.read(tourPendingProvider), isFalse);
    });

    test('chi aveva già scelto la valuta non rivede il benvenuto', () async {
      final c = await _container({'currency_code': 'EUR'});
      expect(c.read(onboardingDoneProvider), isTrue);
    });

    test('completato e tour richiesto restano salvati', () async {
      final c = await _container();
      c.read(onboardingDoneProvider.notifier).complete();
      c.read(tourPendingProvider.notifier).request();
      final prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getBool(kOnboardingDoneKey), isTrue);
      expect(prefs.getBool(kTourPendingKey), isTrue);

      c.read(tourPendingProvider.notifier).complete();
      expect(c.read(tourPendingProvider), isFalse);
      expect(prefs.getBool(kTourPendingKey), isFalse);
    });

    test('suggerimenti chiusi e fatti ricomparire', () async {
      final c = await _container();
      final hints = c.read(dismissedHintsProvider.notifier);
      hints.dismiss(SectionHint.budgets.name);
      hints.dismiss(SectionHint.budgets.name);
      hints.dismiss(SectionHint.salary.name);
      expect(c.read(dismissedHintsProvider), {'budgets', 'salary'});
      expect(
        c.read(sharedPreferencesProvider).getStringList(kDismissedHintsKey),
        ['budgets', 'salary'],
      );
      hints.reset();
      expect(c.read(dismissedHintsProvider), isEmpty);
    });

    test('lo stato della guida non entra nel backup', () {
      for (final key in [
        kOnboardingDoneKey,
        kTourPendingKey,
        kDismissedHintsKey,
      ]) {
        expect(kBackupSettingKeys, isNot(contains(key)));
      }
    });

    test('ogni suggerimento ha titolo e testo in tutte e due le lingue', () {
      for (final language in AppLanguage.values) {
        setAppLanguage(language);
        for (final hint in SectionHint.values) {
          expect(hint.title, isNotEmpty);
          expect(hint.message, isNotEmpty);
        }
      }
      setAppLanguage(AppLanguage.it);
    });
  });

  group('posizione del riquadro del tour', () {
    const screen = Size(400, 800);

    test('sotto un elemento in alto, sopra uno in basso', () {
      expect(
        tourCardSide(const Rect.fromLTWH(16, 80, 368, 200), screen),
        TourCardSide.below,
      );
      expect(
        tourCardSide(const Rect.fromLTWH(0, 720, 400, 80), screen),
        TourCardSide.above,
      );
    });

    test('accanto a un elemento alto quanto lo schermo', () {
      expect(
        tourCardSide(const Rect.fromLTWH(0, 0, 80, 800), const Size(1200, 800)),
        TourCardSide.right,
      );
    });
  });

  group('tour', () {
    final first = GlobalKey(), missing = GlobalKey(), last = GlobalKey();
    final steps = [
      TourStep(target: first, icon: Icons.star, title: 'Uno', message: 'a'),
      TourStep(target: missing, icon: Icons.star, title: 'Due', message: 'b'),
      TourStep(target: last, icon: Icons.star, title: 'Tre', message: 'c'),
    ];

    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                SizedBox(key: first, height: 100),
                const SizedBox(height: 300),
                SizedBox(key: last, height: 100),
                TextButton(
                  onPressed: () => showAppTour(context, steps),
                  child: const Text('apri'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    testWidgets('salta i passi senza elemento e si chiude alla fine', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();
      expect(find.text('Uno'), findsOneWidget);
      expect(find.text('1 di 2'), findsOneWidget);

      await tester.tap(find.text('Avanti'));
      await tester.pumpAndSettle();
      expect(find.text('Tre'), findsOneWidget);
      expect(find.text('2 di 2'), findsOneWidget);
      expect(find.text('Salta'), findsNothing);

      await tester.tap(find.text('Indietro'));
      await tester.pumpAndSettle();
      expect(find.text('Uno'), findsOneWidget);

      await tester.tap(find.text('Salta'));
      await tester.pumpAndSettle();
      expect(find.byType(AppTourView), findsNothing);
    });
  });

  group('primo conto', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('nome e saldo iniziale sul conto creato in automatico', () async {
      expect(
        await setUpFirstAccount(
          db,
          name: ' Banca ',
          initialBalanceCents: 125050,
        ),
        isTrue,
      );
      final account = (await db.getAccounts()).single;
      expect(account.name, 'Banca');
      expect(account.initialBalanceCents, 125050);
    });

    test('senza nome resta quello predefinito', () async {
      await setUpFirstAccount(db, name: '  ', initialBalanceCents: 0);
      expect((await db.getAccounts()).single.name, 'Conto principale');
    });

    test('con più conti (es. dopo un ripristino) non tocca niente', () async {
      await db.createAccount(name: 'Contanti', iconKey: 'cash', color: 0);
      expect(
        await setUpFirstAccount(db, name: 'Banca', initialBalanceCents: 100),
        isFalse,
      );
      expect((await db.getAccounts()).map((a) => a.name), [
        'Conto principale',
        'Contanti',
      ]);
    });
  });

  testWidgets('benvenuto: si può saltare fino alla configurazione', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          deviceLocaleProvider.overrideWithValue(const Locale('it', 'IT')),
        ],
        child: MaterialApp(
          locale: const Locale('it', 'IT'),
          supportedLocales: [for (final l in AppLanguage.values) l.locale],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const OnboardingScreen(),
        ),
      ),
    );
    expect(find.text('Benvenuto in Financee'), findsOneWidget);

    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    expect(find.text('Come sono organizzati i dati'), findsOneWidget);

    await tester.tap(find.text('Salta'));
    await tester.pumpAndSettle();
    expect(find.text('Prepariamo i conti'), findsOneWidget);
    expect(find.text('Salta'), findsNothing);
    expect(find.text('Inizia'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Conto principale'), findsOneWidget);
  });
}
