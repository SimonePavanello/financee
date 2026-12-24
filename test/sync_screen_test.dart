import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/backup/backup.dart';
import 'package:financee/data/sync/sync_code.dart';
import 'package:financee/features/sync/sync_screens.dart';
import 'package:financee/features/sync/sync_types.dart';
import 'package:financee/l10n/l10n.dart';
import 'package:financee/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => initializeDateFormatting('it_IT'));

  late AppDatabase here;
  late BackupFile there;
  late ProviderContainer container;
  final saved = <BackupFile>[];
  Object? copyError;

  Future<void> addExpense(AppDatabase db, String note) async {
    final category = (await db.getCategories()).firstWhere(
      (c) => c.type == TxType.expense,
    );
    await db.addTransaction(
      type: TxType.expense,
      amountCents: 1000,
      categoryId: category.id,
      accountId: (await db.getAccounts()).first.id,
      date: DateTime(2026, 12, 20),
      note: note,
    );
  }

  Future<List<String>> notes() async => [
    for (final r in (await here.createBackup()).tables['transactions']!.column(
      'note',
    ))
      '$r',
  ];

  Future<void> pump(WidgetTester tester, {Object? receiveError}) async {
    saved.clear();
    copyError = null;
    await tester.runAsync(() async {
      here = AppDatabase(NativeDatabase.memory());
      await addExpense(here, 'qui');
      final other = AppDatabase(NativeDatabase.memory());
      await addExpense(other, 'altro');
      await addExpense(other, 'altro 2');
      there = await other.createBackup();
      await other.close();
    });
    SharedPreferences.setMockInitialValues({'currency_code': 'EUR'});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(here),
        qrReaderProvider.overrideWithValue(
          (onCode) => Column(
            children: [
              TextButton(
                onPressed: () => onCode('https://example.com'),
                child: const Text('altro qr'),
              ),
              TextButton(
                onPressed: () => onCode(
                  SyncCode.generate(hosts: ['192.168.1.2'], port: 80).encode(),
                ),
                child: const Text('qr giusto'),
              ),
            ],
          ),
        ),
        syncReceiverProvider.overrideWithValue((_) async {
          if (receiveError != null) throw receiveError;
          return (backup: there.encode(), currencyCode: 'USD');
        }),
        syncSafetyCopyProvider.overrideWithValue((b) async {
          if (copyError case final e?) throw e;
          saved.add(b);
          return 'copia.json';
        }),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SyncScanScreen()),
      ),
    );
  }

  /// Lascia lavorare il database vero e aggiorna la schermata: ogni
  /// interrogazione ha bisogno di qualche giro.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  /// Descrizioni dei movimenti su questo dispositivo.
  Future<List<String>> notesHere(WidgetTester tester) async {
    List<String>? result;
    notes().then((v) => result = v).ignore();
    await settle(tester);
    return result!;
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    here.close().ignore();
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  testWidgets('scansione, anteprima, conferma: salva una copia e allinea', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'altro qr');
    expect(find.text(l10n.syncNotACode), findsOneWidget);

    await tap(tester, 'qr giusto');
    expect(find.text(l10n.syncReceivedData), findsOneWidget);
    // Fin qui non è cambiato niente.
    expect(await notesHere(tester), ['qui']);

    await tap(tester, l10n.syncAlign);
    await tap(tester, l10n.replaceData);
    expect(find.text(l10n.syncDone), findsOneWidget);
    expect(await notesHere(tester), ['altro', 'altro 2']);
    expect(saved.single.tables['transactions']!.column('note'), ['qui']);
    expect(container.read(currencyProvider).code, 'USD');
    await finish(tester);
  });

  testWidgets('annullando i dati restano quelli di prima', (tester) async {
    await pump(tester);
    await tap(tester, 'qr giusto');
    await tap(tester, l10n.syncAlign);
    await tap(tester, l10n.cancel);
    expect(await notesHere(tester), ['qui']);
    expect(saved, isEmpty);
    await finish(tester);
  });

  testWidgets('se la copia di sicurezza fallisce non sostituisce niente', (
    tester,
  ) async {
    await pump(tester);
    copyError = StateError('disco pieno');
    await tap(tester, 'qr giusto');
    await tap(tester, l10n.syncAlign);
    await tap(tester, l10n.replaceData);
    expect(find.text(l10n.syncDone), findsNothing);
    expect(await notesHere(tester), ['qui']);
    expect(container.read(currencyProvider).code, 'EUR');
    await finish(tester);
  });

  testWidgets('se l\'altro dispositivo non risponde si può riprovare', (
    tester,
  ) async {
    await pump(
      tester,
      receiveError: const SyncException(SyncError.unreachable),
    );
    await tap(tester, 'qr giusto');
    expect(find.text(l10n.syncUnreachable), findsOneWidget);
    await tap(tester, l10n.syncRetry);
    expect(find.text('qr giusto'), findsOneWidget);
    await finish(tester);
  });
}
