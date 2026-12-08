import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/pending_expenses.dart';
import 'package:financee/features/assistant/assistant_providers.dart';
import 'package:financee/features/assistant/openai_client.dart';
import 'package:financee/features/voice/expense_links.dart';
import 'package:financee/features/voice/expense_queue_io.dart';
import 'package:financee/features/voice/expense_queue_stub.dart';
import 'package:financee/features/voice/pending_expense_import.dart';
import 'package:financee/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements SecretStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  group('Collegamenti', () {
    test('spesa nuova, salvataggio subito, assistente e login', () {
      final link = parseFinanceeLink(
        Uri.parse(
          'financee://spesa/nuova?importo=12%2C50&descrizione=Pizza'
          '&categoria=Ristoranti&data=2026-12-07&fonte=google',
        ),
      );
      expect(link, isA<NewExpenseLink>());
      final e = (link! as NewExpenseLink).expense;
      expect(e.amountCents, 1250);
      expect(e.description, 'Pizza');
      expect(e.category, 'Ristoranti');
      expect(e.date, DateTime(2026, 12, 7));
      expect(e.source, ExpenseSource.google);
      expect((link as NewExpenseLink).save, isFalse);

      final save = parseFinanceeLink(
        Uri.parse('financee://spesa/nuova?testo=3%20euro%20caff%C3%A8&salva=1'),
      )! as NewExpenseLink;
      expect(save.save, isTrue);
      expect(save.expense.text, '3 euro caffè');

      expect(
        parseFinanceeLink(Uri.parse('financee://assistente')),
        isA<AssistantLink>(),
      );
      expect(parseFinanceeLink(Uri.parse('financee://auth-done')), isNull);
      expect(parseFinanceeLink(Uri.parse('https://example.com/spesa')), isNull);
    });
  });

  group('Coda su file', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('queue_'));
    tearDown(() => dir.delete(recursive: true));

    test('legge le voci del codice nativo, le tiene fino al commit', () async {
      final queue = FileExpenseQueue(() async => dir);
      // Il codice nativo scrive il file completo.
      File('${dir.path}/voice_queue.json').writeAsStringSync(
        jsonEncode({
          'version': 1,
          'items': [
            {'amount': 12.5, 'description': 'Pizza', 'source': 'siri'},
          ],
        }),
      );
      await queue.add(const PendingExpense(text: '3 euro di caffè'));

      final first = await queue.take();
      expect(first, hasLength(2));
      expect(first.first.source, ExpenseSource.siri);
      expect(File('${dir.path}/voice_queue.json').existsSync(), isFalse);

      // Import interrotto: le voci ricompaiono, insieme a quelle nuove.
      await queue.add(const PendingExpense(amountCents: 100));
      expect(await queue.take(), hasLength(3));
      await queue.commit();
      expect(await queue.take(), isEmpty);
    });

    test('un file rovinato non blocca la coda', () async {
      File('${dir.path}/voice_queue.json').writeAsStringSync('{rotto');
      final queue = FileExpenseQueue(() async => dir);
      expect(await queue.take(), isEmpty);
      await queue.add(const PendingExpense(amountCents: 500));
      expect(await queue.take(), hasLength(1));
    });
  });

  group('Import', () {
    late AppDatabase db;
    late MemoryExpenseQueue queue;
    late ProviderContainer container;
    late List<String> aiReplies;
    final now = DateTime(2026, 12, 8, 13);

    Future<void> setUpContainer({required bool ai}) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mock = MockClient((req) async {
        if (req.url.path.endsWith('/models')) {
          return http.Response('{"data":[]}', 200);
        }
        if (aiReplies.isEmpty) return http.Response('errore', 500);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': aiReplies.removeAt(0),
                  },
                },
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          secretStoreProvider.overrideWithValue(_MemoryStore()),
          expenseQueueProvider.overrideWithValue(queue),
          openAiClientFactoryProvider.overrideWithValue(
            (key) => OpenAiClient(apiKey: key, httpClient: mock),
          ),
        ],
      );
      await container.read(assistantConnectionProvider.future);
      if (ai) {
        await container
            .read(assistantConnectionProvider.notifier)
            .connectApiKey('sk-valid-key-0123456789');
      }
    }

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      queue = MemoryExpenseQueue();
      aiReplies = [];
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<List<TransactionWithCategory>> saved() =>
        db.watchTransactionsBetween(DateTime(2000), DateTime(2100)).first;

    test('senza AI: importo, parser e valori predefiniti', () async {
      await setUpContainer(ai: false);
      await db.createAccount(name: 'Revolut', iconKey: 'card', color: 0);
      queue.items.addAll(const [
        PendingExpense(
          amountCents: 1250,
          description: 'Pizza',
          source: ExpenseSource.siri,
        ),
        PendingExpense(
          text: '45 euro di benzina ieri',
          account: 'revolut',
          source: ExpenseSource.siri,
        ),
        PendingExpense(text: 'regalo per Anna', source: ExpenseSource.siri),
      ]);

      final result = await container
          .read(pendingExpenseImportProvider.notifier)
          .run(now: now);
      expect(result.message, '2 spese aggiunte da Siri, 1 spesa da completare');
      expect(container.read(pendingExpenseImportProvider), same(result));

      final rows = await saved();
      expect(rows, hasLength(2));
      final pizza = rows.firstWhere((t) => t.tx.note == 'Pizza');
      expect(pizza.category.name, 'Ristoranti e bar');
      expect(pizza.account.name, 'Conto principale');
      expect(pizza.tx.date, DateTime(2026, 12, 8));
      final fuel = rows.firstWhere((t) => t.tx.note == 'Benzina');
      expect(fuel.tx.amountCents, 4500);
      expect(fuel.category.name, 'Trasporti');
      expect(fuel.account.name, 'Revolut');
      expect(fuel.tx.date, DateTime(2026, 12, 7));

      final missing = result.incomplete.single;
      expect(missing.amountCents, isNull);
      expect(missing.category!.name, 'Altre spese');
      expect(queue.items, isEmpty);

      // Dal riepilogo si può eliminare una spesa sbagliata.
      await container
          .read(pendingExpenseImportProvider.notifier)
          .undo(result.added.first.id);
      expect(await saved(), hasLength(1));
    });

    test('con l\'AI il testo libero viene interpretato dal modello', () async {
      await setUpContainer(ai: true);
      aiReplies.add(
        '{"amount": 18.4, "date": "2026-12-06", "category": "Spesa", '
        '"description": "Frutta e verdura", "merchant": null}',
      );
      queue.items.add(
        const PendingExpense(
          text: 'diciotto e quaranta di frutta domenica',
          source: ExpenseSource.siri,
        ),
      );
      final result = await container
          .read(pendingExpenseImportProvider.notifier)
          .run(now: now);
      expect(result.added, hasLength(1));
      final tx = (await saved()).single;
      expect(tx.tx.amountCents, 1840);
      expect(tx.category.name, 'Spesa');
      expect(tx.tx.note, 'Frutta e verdura');
      expect(tx.tx.date, DateTime(2026, 12, 6));
    });

    test('se l\'AI non risponde si usa il parser', () async {
      await setUpContainer(ai: true);
      queue.items.add(const PendingExpense(text: '3 euro caffè'));
      final result = await container
          .read(pendingExpenseImportProvider.notifier)
          .run(now: now);
      expect(result.message, '1 spesa aggiunta da un collegamento');
      expect((await saved()).single.category.name, 'Ristoranti e bar');
    });

    test('una voce con lo stesso id non viene importata due volte', () async {
      await setUpContainer(ai: false);
      final importer = container.read(pendingExpenseImportProvider.notifier);
      const pizza = PendingExpense(id: 'siri-1', amountCents: 1200);
      queue.items.add(pizza);
      await importer.run(now: now);
      queue.items.addAll(const [pizza, PendingExpense(id: 'siri-2', amountCents: 300)]);
      final again = await importer.run(now: now);
      expect(again.added, hasLength(1));
      expect(await saved(), hasLength(2));
    });

    test('collegamento con salva=1 e bozza per il modulo', () async {
      await setUpContainer(ai: false);
      final importer = container.read(pendingExpenseImportProvider.notifier);
      final link = parseFinanceeLink(
        Uri.parse('financee://spesa/nuova?importo=7&descrizione=Bus&salva=1'),
      )! as NewExpenseLink;
      final result = await importer.addAndImport(link.expense);
      expect(result.added.single.draft.category!.name, 'Trasporti');

      final draft = await importer.draftFor(
        const PendingExpense(text: '12,50 pizza'),
      );
      expect(draft.amountCents, 1250);
      expect(draft.category!.name, 'Ristoranti e bar');
      expect(draft.account!.name, 'Conto principale');
      expect((await saved()), hasLength(1));
    });
  });
}
