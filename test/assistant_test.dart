import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/models.dart';
import 'package:financee/domain/finance_context.dart';
import 'package:financee/domain/salary.dart';
import 'package:financee/features/assistant/assistant_providers.dart';
import 'package:financee/features/assistant/chatgpt_auth.dart';
import 'package:financee/features/assistant/openai_client.dart';
import 'package:financee/features/assistant/receipt_scanner.dart';
import 'package:financee/features/assistant/responses_client.dart';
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
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('it_IT'));
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> add(
    String category,
    int cents,
    DateTime date, {
    String note = '',
  }) async {
    final cat = (await db.getCategories()).firstWhere(
      (c) => c.name == category,
    );
    final account = (await db.getAccounts()).first;
    await db.addTransaction(
      type: cat.type,
      amountCents: cents,
      categoryId: cat.id,
      accountId: account.id,
      date: date,
      note: note,
    );
  }

  Future<FinanceSnapshot> snapshot() async => FinanceSnapshot(
    today: DateTime(2026, 12, 6),
    transactions: await db
        .watchTransactionsBetween(DateTime(2000), DateTime(2100))
        .first,
    accounts: await db.getAccounts(),
    categories: await db.getCategories(),
    balances: await db.watchAccountBalances().first,
  );

  Future<void> seed() async {
    await add('Stipendio', 200000, DateTime(2026, 10, 27));
    await add('Spesa', 4520, DateTime(2026, 10, 4));
    await add('Ristoranti e bar', 8000, DateTime(2026, 10, 12), note: 'Pizza');
    await add('Spesa', 6000, DateTime(2026, 11, 3));
    await add('Ristoranti e bar', 2500, DateTime(2026, 11, 20), note: 'Pizza');
    await add('Spesa', 1000, DateTime(2026, 12, 1));
  }

  group('FinanceSnapshot', () {
    test('etichette: totali per etichetta, ricerca e filtro della pagina', () async {
      await seed();
      final trip = await db.createTag(name: 'Vacanza Sardegna', color: 1);
      final work = await db.createTag(name: 'Lavoro', color: 2);
      final txs = await db
          .watchTransactionsBetween(DateTime(2000), DateTime(2100))
          .first;
      final pizzas = txs.where((t) => t.tx.note == 'Pizza').toList();
      await db.setTransactionTags(pizzas[0].tx.id, [trip, work]);
      await db.setTransactionTags(pizzas[1].tx.id, [trip]);
      final snap = await snapshot();

      expect(snap.systemPrompt(), contains('Vacanza Sardegna'));
      final totals = snap.runTool('get_totals', {
        'from': '2026-10-01',
        'to': '2026-12-31',
        'group_by': 'tag',
      });
      expect(totals['groups'], [
        {'key': 'Vacanza Sardegna', 'amount': 105.0, 'count': 2},
        {'key': 'Lavoro', 'amount': 25.0, 'count': 1},
      ]);

      final found = snap.runTool('search_transactions', {'tag': 'sardegna'});
      expect(found['count'], 2);
      expect(
        (found['transactions']! as List).first,
        containsPair('tags', ['Lavoro', 'Vacanza Sardegna']),
      );
      expect(
        snap.runTool('search_transactions', {'query': 'lavoro'})['count'],
        1,
      );
      expect(
        snap.runTool('search_transactions', {'tag': 'Montagna'}),
        contains('error'),
      );

      final prepared = snap.prepareMovementsFilter({'tag': 'Lavoro'});
      expect(prepared.filter!.tag!.name, 'Lavoro');
      expect(prepared.result['count'], 1);
    });

    test('get_totals per categoria ordina dalla spesa più alta', () async {
      await seed();
      final r = (await snapshot()).runTool('get_totals', {
        'from': '2026-10-01',
        'to': '2026-11-30',
        'group_by': 'category',
      });
      final groups = r['groups']! as List;
      expect(groups.first, {'key': 'Spesa', 'amount': 105.2, 'count': 2});
      expect(groups.last, {
        'key': 'Ristoranti e bar',
        'amount': 105.0,
        'count': 2,
      });
      expect(r['total'], {'amount': 210.2, 'count': 4});
    });

    test('get_totals per mese, solo entrate e uscite insieme', () async {
      await seed();
      final r = (await snapshot()).runTool('get_totals', {
        'from': '2026-10-01',
        'to': '2026-12-31',
        'group_by': 'month',
        'type': 'all',
      });
      final groups = r['groups']! as List;
      expect(groups.map((g) => (g as Map)['key']), [
        '2026-10',
        '2026-11',
        '2026-12',
      ]);
      expect((groups.first as Map)['net'], 2000 - 45.2 - 80);
    });

    test('search_transactions filtra per testo e ordina per importo', () async {
      await seed();
      final r = (await snapshot()).runTool('search_transactions', {
        'query': 'pizza',
        'sort': 'amount',
      });
      expect(r['count'], 2);
      final txs = r['transactions']! as List;
      expect((txs.first as Map)['amount'], 80.0);
      expect((txs.first as Map)['description'], 'Pizza');
    });

    test('date non valide restituiscono un errore leggibile', () async {
      final r = (await snapshot()).runTool('get_totals', {
        'from': 'ieri',
        'to': '2026-12-01',
        'group_by': 'month',
      });
      expect(r['error'], contains('from'));
    });

    test('find_recurring_expenses trova gli abbonamenti', () async {
      for (var m = 7; m <= 11; m++) {
        await add('Abbonamenti', 1299, DateTime(2026, m, 5), note: 'Netflix');
      }
      await add('Spesa', 3000, DateTime(2026, 11, 5), note: 'Netflix gift');
      final r = (await snapshot()).runTool('find_recurring_expenses', {});
      final list = r['recurring']! as List;
      expect(list, hasLength(1));
      expect((list.single as Map)['description'], 'Netflix');
      expect((list.single as Map)['typical_amount'], 12.99);
    });

    test('add_transaction con un conto solo: categoria e data', () async {
      final r = (await snapshot()).prepareTransaction({
        'type': 'expense',
        'amount': '12,50',
        'category': 'ristoranti e bar',
        'date': '2026-12-05',
        'description': 'Pizza',
      });
      expect(r.error, isNull);
      expect(r.tx!.amountCents, 1250);
      expect(r.tx!.category.name, 'Ristoranti e bar');
      expect(r.tx!.account.name, 'Conto principale');
      expect(r.tx!.date, DateTime(2026, 12, 5));
      expect(r.tx!.note, 'Pizza');
    });

    test('add_transaction con più conti chiede quale', () async {
      await db.createAccount(name: 'Revolut', iconKey: 'card', color: 0);
      final s = await snapshot();
      final missing = s.prepareTransaction({'amount': 20, 'category': 'Spesa'});
      expect(missing.tx, isNull);
      expect(missing.error!['ask_user'], isTrue);
      expect(missing.error!['accounts'], ['Conto principale', 'Revolut']);

      final ok = s.prepareTransaction({
        'amount': 20,
        'category': 'Spesa',
        'account': 'revolut',
      });
      expect(ok.tx!.account.name, 'Revolut');
      expect(ok.tx!.date, DateTime(2026, 12, 6));
    });

    test(
      'add_transaction rifiuta categorie, importi e date sbagliati',
      () async {
        final s = await snapshot();
        final category = s.prepareTransaction({
          'amount': 5,
          'category': 'Gelati',
        });
        expect(category.error!['error'], contains('Gelati'));
        expect(category.error!['categories'], contains('Ristoranti e bar'));
        expect(category.error!['categories'], isNot(contains('Stipendio')));

        expect(
          s.prepareTransaction({'category': 'Spesa'}).error!['error'],
          contains('Importo'),
        );
        expect(
          s.prepareTransaction({
            'amount': 5,
            'category': 'Spesa',
            'date': '2026-12-07',
          }).error!['error'],
          contains('futuro'),
        );
        // Una spesa non può avere una categoria di entrata.
        expect(
          s.prepareTransaction({'amount': 5, 'category': 'Stipendio'}).error,
          isNotNull,
        );
      },
    );

    group('check_affordability', () {
      // Sei mesi (giugno-novembre) con 2.000 € di entrate e 1.500 € di
      // spese: margine medio 500 €/mese. Saldo: 3.000 € iniziali + 6 × 500.
      Future<FinanceSnapshot> base() async {
        final account = (await db.getAccounts()).first;
        await db.updateAccount(account.copyWith(initialBalanceCents: 300000));
        for (var m = 6; m <= 11; m++) {
          await add('Stipendio', 200000, DateTime(2026, m, 27));
          await add('Spesa', 150000, DateTime(2026, m, 10));
        }
        return snapshot();
      }

      test('spesa piccola: sostenibile', () async {
        final r = (await base()).runTool('check_affordability', {
          'amount': 200,
        });
        expect(r['liquid_balance'], 6000.0);
        expect(r['avg_monthly_margin'], 500.0);
        expect(r['balance_after'], 5800.0);
        expect(r['months_of_expenses_covered_after'], 3.9);
        expect(r['verdict_hint'], 'ok');
      });

      test('spesa che intacca la riserva: cautela', () async {
        final r = (await base()).runTool('check_affordability', {
          'amount': 2000,
        });
        expect(r['verdict_hint'], 'caution');
        expect(r['months_of_saving_to_pay_it'], 4.0);
        expect((r['reasons']! as List).join(), contains('3 mesi'));
      });

      test('più del saldo: no', () async {
        final r = (await base()).runTool('check_affordability', {
          'amount': 7000,
        });
        expect(r['balance_after'], -1000.0);
        expect(r['verdict_hint'], 'no');
      });

      test('costo mensile e rate pesano sul margine', () async {
        final s = await base();
        final rent = s.runTool('check_affordability', {
          'amount': 600,
          'monthly': true,
        });
        expect(rent['monthly_margin_after'], -100.0);
        expect(rent['verdict_hint'], 'no');

        final phone = s.runTool('check_affordability', {
          'amount': 1200,
          'installments': 12,
        });
        expect(phone['monthly_cost'], 100.0);
        expect(phone['monthly_margin_after'], 400.0);
        expect(phone['verdict_hint'], 'ok');
      });

      test('senza importo chiede la cifra', () async {
        final r = (await snapshot()).runTool('check_affordability', {});
        expect(r['error'], contains('Importo'));
      });

      test('usa la previsione dei prossimi mesi', () async {
        // Affitto di 2.000 € al mese: il margine diventa -1.500 € e il
        // saldo previsto (6.500 € a fine dicembre) finisce sotto zero.
        final r = (await base()).runTool('check_affordability', {
          'amount': 2000,
          'monthly': true,
        });
        final forecast = r['forecast_after_purchase']! as Map;
        expect(forecast['end_of_this_month'], 4500.0);
        expect(forecast['in_3_months'], 0.0);
        expect(forecast['lowest'], -13500.0);
        expect(forecast['lowest_month'], '2027-12');
        expect((r['reasons']! as List).join(), contains('sotto zero'));
      });
    });

    test('get_forecast: saldo previsto a fine mese', () async {
      final account = (await db.getAccounts()).first;
      await db.updateAccount(account.copyWith(initialBalanceCents: 300000));
      for (var m = 6; m <= 11; m++) {
        await add('Stipendio', 200000, DateTime(2026, m, 27));
        await add('Spesa', 150000, DateTime(2026, m, 10));
      }
      final s = await snapshot();

      final r = s.runTool('get_forecast', {});
      expect(r['months_averaged'], 3);
      expect(r['total'], {
        'today': 6000.0,
        'end_of_2026-12': 6500.0,
        'end_of_2027-03': 8000.0,
        'end_of_2027-06': 9500.0,
        'end_of_2027-12': 12500.0,
      });
      expect(r['monthly_average'], containsPair('net', 500.0));
      expect(r['going_below_zero'], isEmpty);

      final june = s.runTool('get_forecast', {
        'month': '2027-06',
        'account': account.name.toLowerCase(),
      });
      expect(june['account'], {
        'name': account.name,
        'today': 6000.0,
        'end_of_2027-06': 9500.0,
      });
      expect(s.runTool('get_forecast', {'month': '2028-06'}), contains('error'));
      expect(s.runTool('get_forecast', {'account': 'Boh'}), contains('error'));
    });

    test('get_salary: netto stimato, simulazione e stipendi ricevuti', () async {
      final empty = await snapshot();
      expect(empty.runTool('get_salary', {}), contains('error'));

      await db.saveSalaryProfile(
        SalaryProfilesCompanion.insert(
          validFrom: DateTime(2026, 1, 1),
          employer: const Value('Rossi S.p.A.'),
          monthlyPayments: const Value(12),
          taxRegion: const Value(ItalianRegion.lombardia),
        ),
        [
          SalaryItemsCompanion.insert(
            profileId: 0,
            kind: SalaryItemKind.basePay,
            amountCents: 250000,
            frequency: SalaryItemFrequency.perPayment,
          ),
          SalaryItemsCompanion.insert(
            profileId: 0,
            kind: SalaryItemKind.welfare,
            amountCents: 50000,
            frequency: SalaryItemFrequency.yearly,
          ),
        ],
      );
      await add('Stipendio', 180000, DateTime(2026, 11, 27));
      final s = FinanceSnapshot(
        today: DateTime(2026, 12, 6),
        transactions: await db
            .watchTransactionsBetween(DateTime(2000), DateTime(2100))
            .first,
        salary: SalarySummary.combine(
          await db.getSalaryProfiles(),
          await db.getSalaryItems(),
        ),
      );
      final r = s.runTool('financee.get_salary', {});
      expect(r['ral'], 30000.0);
      expect(r['rat'], 30500.0);
      expect((r['profile']! as Map)['title'], 'Rossi S.p.A.');
      final net = r['net_estimate']! as Map;
      expect(net['region'], 'Lombardia');
      expect(net['net_yearly'], closeTo(23425.52, 0.02));
      expect(net['net_per_payment'], closeTo(23425.52 / 12, 0.01));
      expect(net['exempt_benefits'], 500.0);
      expect(r['received_last_12_months'], [
        {'month': '2026-11', 'amount': 1800.0},
      ]);

      final sim = s.runTool('get_salary', {'ral': 35000});
      expect(sim['ral'], 35000.0);
      expect(sim['rat'], 35500.0);
      expect(
        (sim['net_estimate']! as Map)['net_yearly'] as double,
        greaterThan(net['net_yearly'] as double),
      );
    });

    test('show_transactions prepara il filtro con numero e totale', () async {
      await seed();
      final s = await snapshot();
      final r = s.prepareMovementsFilter({
        'categories': ['ristoranti'],
        'from': '2026-11-01',
        'to': '2026-11-30',
      });
      final f = r.filter!;
      expect(f.categories.single.name, 'Ristoranti e bar');
      expect(f.type, TxType.expense);
      expect(f.from, DateTime(2026, 11));
      expect(f.end, DateTime(2026, 12));
      expect(f.label, 'Ristoranti e bar · Novembre 2026');
      expect(r.result['count'], 1);
      expect(r.result['total'], {'amount': 25.0, 'count': 1});
      expect(s.runTool('financee.show_transactions', {
        'category': 'Spesa',
        'from': '2026-01-01',
        'to': '2026-12-31',
      })['count'], 3);

      final all = s.prepareMovementsFilter({});
      expect(all.filter!.label, 'Tutti i movimenti · Tutto il periodo');
      expect(all.result['count'], 6);

      final wrong = s.prepareMovementsFilter({'categories': ['Gelati']});
      expect(wrong.filter, isNull);
      expect(wrong.result['error'], contains('Gelati'));
      expect(
        s.prepareMovementsFilter({
          'from': '2026-11-30',
          'to': '2026-11-01',
        }).filter,
        isNull,
      );
    });

    test('budget: get_budgets, set_budget e stato dopo una spesa', () async {
      await seed();
      final cats = await db.getCategories();
      final food = cats.firstWhere((c) => c.name == 'Ristoranti e bar');
      await db.setBudget(food.id, 3000);
      final s = FinanceSnapshot(
        today: DateTime(2026, 11, 25),
        transactions: await db
            .watchTransactionsBetween(DateTime(2000), DateTime(2100))
            .first,
        accounts: await db.getAccounts(),
        categories: cats,
        budgets: await db.getBudgets(),
      );

      final now = s.runTool('get_budgets', {});
      final b = (now['budgets']! as List).single as Map;
      expect(b['category'], 'Ristoranti e bar');
      expect(b['spent'], 25.0);
      expect(b['percent'], 83);
      expect(b['level'], 'warning');
      expect(b['projected_end_of_month'], 30.0);
      final october = s.runTool('get_budgets', {'month': '2026-10'});
      expect(
        ((october['budgets']! as List).single as Map)['level'],
        'over',
      );
      expect(
        s.systemPrompt(),
        contains(RegExp(r'Ristoranti e bar: 25,00.€ / 30,00.€ \[oltre')),
      );

      final set = s.prepareBudget({'category': 'spesa', 'amount': 250});
      expect(set.category!.name, 'Spesa');
      expect(set.cents, 25000);
      expect(set.result['spent_this_month'], 60.0);
      expect(s.prepareBudget({'category': 'Stipendio', 'amount': 5}).category,
          isNull);
      expect(s.prepareBudget({'category': 'Spesa'}).result['error'],
          contains('Importo'));
      final remove = s.prepareBudget({'category': food.name, 'remove': true});
      expect(remove.category, isNotNull);
      expect(remove.cents, isNull);

      final tx = s.prepareTransaction({
        'amount': 10,
        'category': 'Ristoranti e bar',
        'date': '2026-11-24',
      }).tx!;
      expect(s.budgetAfter(tx, 99)!['level'], 'over');
    });

    test('il prompt di sistema riassume conti e mesi', () async {
      await seed();
      final prompt = (await snapshot()).systemPrompt();
      expect(prompt, contains('Oggi è 2026-12-06'));
      expect(prompt, contains('Conto principale'));
      expect(
        prompt.replaceAll('\u00a0', ' '),
        contains('2026-11: 0,00 € / 85,00 €'),
      );
    });
  });

  group('Assistente', () {
    late ProviderContainer container;
    late _MemoryStore store;
    late List<Map<String, dynamic>> requests;
    late List<Map<String, Object?>> replies;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = _MemoryStore();
      requests = [];
      replies = [];
      final mock = MockClient((req) async {
        if (req.url.path.endsWith('/models')) {
          return req.headers['Authorization'] ==
                  'Bearer sk-valid-key-0123456789'
              ? http.Response('{"data":[]}', 200)
              : http.Response('{"error":{"message":"bad key"}}', 401);
        }
        requests.add(jsonDecode(req.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {'message': replies.removeAt(0)},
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
          secretStoreProvider.overrideWithValue(store),
          openAiClientFactoryProvider.overrideWithValue(
            (key) => OpenAiClient(apiKey: key, httpClient: mock),
          ),
        ],
      );
    });

    tearDown(() => container.dispose());

    test('una chiave non valida non viene salvata', () async {
      await container.read(assistantConnectionProvider.future);
      await expectLater(
        container
            .read(assistantConnectionProvider.notifier)
            .connectApiKey('sk-wrong'),
        throwsA(isA<OpenAiException>()),
      );
      expect(store.values, isEmpty);
      expect(container.read(assistantConnectedProvider), isFalse);
    });

    test('scontrino con la chiave API: foto inviata come immagine', () async {
      await container.read(assistantConnectionProvider.future);
      await container
          .read(assistantConnectionProvider.notifier)
          .connectApiKey('sk-valid-key-0123456789');
      replies.add({
        'role': 'assistant',
        'content':
            '{"total": 8.5, "merchant": "Bar Roma", '
            '"category": "Ristoranti e bar", "description": "Colazione"}',
      });
      final data = await container
          .read(receiptScannerProvider)
          .scan(
            Uint8List.fromList([1, 2, 3]),
            mimeType: 'image/jpeg',
            categories: const ['Spesa', 'Ristoranti e bar'],
          );
      expect(data.amountCents, 850);
      expect(data.category, 'Ristoranti e bar');
      final body = requests.single;
      expect(body['response_format'], {'type': 'json_object'});
      final content = (body['messages'] as List).last['content'] as List;
      expect(content.last['image_url']['url'], 'data:image/jpeg;base64,AQID');
    });

    test('collega, usa gli strumenti e risponde; scollega', () async {
      await seed();
      await container.read(assistantConnectionProvider.future);
      await container
          .read(assistantConnectionProvider.notifier)
          .connectApiKey(' sk-valid-key-0123456789 ');
      expect(store.values.values.single, 'sk-valid-key-0123456789');
      expect(container.read(assistantConnectedProvider), isTrue);

      replies.addAll([
        {
          'role': 'assistant',
          'content': null,
          'tool_calls': [
            {
              'id': 'call_1',
              'type': 'function',
              'function': {
                'name': 'get_totals',
                'arguments': jsonEncode({
                  'from': '2026-11-01',
                  'to': '2026-11-30',
                  'group_by': 'category',
                }),
              },
            },
          ],
        },
        {'role': 'assistant', 'content': 'Hai speso di più in **Spesa**.'},
      ]);

      await container
          .read(assistantChatProvider.notifier)
          .send('In cosa ho speso di più a novembre?');

      final chat = container.read(assistantChatProvider);
      expect(chat.busy, isFalse);
      expect(chat.messages.last.text, 'Hai speso di più in **Spesa**.');
      expect(chat.messages.last.isError, isFalse);

      expect(requests, hasLength(2));
      expect(requests.first['model'], kDefaultOpenAiModel);
      expect(requests.first['store'], false);
      final second = requests.last['messages'] as List;
      final toolMsg = second.last as Map;
      expect(toolMsg['role'], 'tool');
      expect(toolMsg['tool_call_id'], 'call_1');
      final result = jsonDecode(toolMsg['content'] as String) as Map;
      expect((result['groups'] as List).first['key'], 'Spesa');

      await container.read(assistantConnectionProvider.notifier).disconnect();
      expect(store.values, isEmpty);
      expect(container.read(assistantChatProvider).messages, isEmpty);
    });
  });

  group('Assistente che registra', () {
    late ProviderContainer container;
    late List<Map<String, Object?>> replies;
    late List<Map<String, dynamic>> requests;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      replies = [];
      requests = [];
      final mock = MockClient((req) async {
        if (req.url.path.endsWith('/models')) {
          return http.Response('{"data":[]}', 200);
        }
        requests.add(jsonDecode(req.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {'message': replies.removeAt(0)},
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
          openAiClientFactoryProvider.overrideWithValue(
            (key) => OpenAiClient(apiKey: key, httpClient: mock),
          ),
        ],
      );
      await container.read(assistantConnectionProvider.future);
      await container
          .read(assistantConnectionProvider.notifier)
          .connectApiKey('sk-valid-key-0123456789');
    });

    tearDown(() => container.dispose());

    Map<String, Object?> call(String id, Map<String, Object?> args) => {
      'role': 'assistant',
      'content': null,
      'tool_calls': [
        {
          'id': id,
          'type': 'function',
          'function': {
            'name': 'add_transaction',
            'arguments': jsonEncode(args),
          },
        },
      ],
    };

    Future<List<TransactionWithCategory>> saved() =>
        db.watchTransactionsBetween(DateTime(2000), DateTime(2100)).first;

    test('chiede il conto, poi registra e si può annullare', () async {
      await db.createAccount(name: 'Revolut', iconKey: 'card', color: 0);
      final chat = container.read(assistantChatProvider.notifier);

      // Primo giro: manca il conto, lo strumento lo segnala e il modello
      // chiede all'utente.
      replies.addAll([
        call('c1', {'amount': 12, 'category': 'Ristoranti e bar'}),
        {
          'role': 'assistant',
          'content': 'Da quale conto? Conto principale o Revolut?',
        },
      ]);
      await chat.send('Aggiungi una spesa di 12 euro per la pizza');
      final toolResult = jsonDecode(
        ((requests.last['messages'] as List).last as Map)['content'] as String,
      ) as Map;
      expect(toolResult['ask_user'], isTrue);
      expect(await saved(), isEmpty);
      expect(
        container.read(assistantChatProvider).messages.last.added,
        isEmpty,
      );

      // Secondo giro: l'utente risponde e la spesa viene registrata.
      replies.addAll([
        call('c2', {
          'amount': 12,
          'category': 'Ristoranti e bar',
          'account': 'Revolut',
          'description': 'Pizza',
        }),
        {'role': 'assistant', 'content': 'Fatto: 12,00 € di pizza su Revolut.'},
      ]);
      await chat.send('Revolut');
      final rows = await saved();
      expect(rows, hasLength(1));
      expect(rows.single.tx.amountCents, 1200);
      expect(rows.single.account.name, 'Revolut');
      expect(rows.single.category.name, 'Ristoranti e bar');
      expect(rows.single.tx.note, 'Pizza');

      final added = container.read(assistantChatProvider).messages.last.added;
      expect(added, hasLength(1));
      expect(added.single.undone, isFalse);

      await chat.undo(added.single.id);
      expect(await saved(), isEmpty);
      expect(
        container.read(assistantChatProvider).messages.last.added.single.undone,
        isTrue,
      );
    });
  });

  group('Assistente che mostra i movimenti', () {
    late ProviderContainer container;
    late List<Map<String, Object?>> replies;
    late List<Map<String, dynamic>> requests;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      replies = [];
      requests = [];
      final mock = MockClient((req) async {
        if (req.url.path.endsWith('/models')) {
          return http.Response('{"data":[]}', 200);
        }
        requests.add(jsonDecode(req.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {'message': replies.removeAt(0)},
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
          openAiClientFactoryProvider.overrideWithValue(
            (key) => OpenAiClient(apiKey: key, httpClient: mock),
          ),
        ],
      );
      await container.read(assistantConnectionProvider.future);
      await container
          .read(assistantConnectionProvider.notifier)
          .connectApiKey('sk-valid-key-0123456789');
    });

    tearDown(() => container.dispose());

    test('show_transactions aggiunge "Vedi movimenti" alla risposta', () async {
      await seed();
      final chat = container.read(assistantChatProvider.notifier);
      replies.addAll([
        {
          'role': 'assistant',
          'content': null,
          'tool_calls': [
            {
              'id': 'c1',
              'type': 'function',
              'function': {
                'name': 'show_transactions',
                'arguments': jsonEncode({
                  'categories': ['Ristoranti e bar'],
                  'from': '2026-11-01',
                  'to': '2026-11-30',
                }),
              },
            },
          ],
        },
        {'role': 'assistant', 'content': 'Ecco 1 movimento, 25,00 €.'},
      ]);
      await chat.send('Mostrami i movimenti');
      final last = container.read(assistantChatProvider).messages.last;
      expect(last.text, 'Ecco 1 movimento, 25,00 €.');
      expect(last.links, hasLength(1));
      expect(last.links.single.label, 'Ristoranti e bar · Novembre 2026');
      // Annullare un movimento non fa sparire il pulsante.
      expect(last.withAdded(const []).links, hasLength(1));
    });

    test('crea un budget e avvisa quando una spesa lo sfora', () async {
      Map<String, Object?> tool(String name, Map<String, Object?> args) => {
        'role': 'assistant',
        'content': null,
        'tool_calls': [
          {
            'id': name,
            'type': 'function',
            'function': {'name': name, 'arguments': jsonEncode(args)},
          },
        ],
      };
      final chat = container.read(assistantChatProvider.notifier);
      replies.addAll([
        tool('set_budget', {'category': 'Ristoranti e bar', 'amount': 20}),
        {'role': 'assistant', 'content': 'Budget di 20 € impostato.'},
      ]);
      await chat.send('Metti un budget di 20 euro per i ristoranti');
      expect((await db.getBudgets()).single.amountCents, 2000);

      replies.addAll([
        tool('add_transaction', {
          'amount': 25,
          'category': 'Ristoranti e bar',
        }),
        {'role': 'assistant', 'content': 'Fatto, ma hai superato il budget.'},
      ]);
      await chat.send('Aggiungi 25 euro di pizza');
      final result = jsonDecode(
        ((requests.last['messages'] as List).last as Map)['content'] as String,
      ) as Map;
      expect((result['budget'] as Map)['level'], 'over');
    });
  });

  test('elenco modelli: formato del piano ChatGPT e formato API', () {
    // Risposta reale di /v1/models con il piano ChatGPT (ridotta).
    expect(
      ResponsesClient.parseModelList({
        'models': [
          {'slug': 'gpt-reserve', 'visibility': 'hide', 'context_window': 1},
          {'slug': 'modello-a', 'visibility': 'list'},
          {'slug': 'modello-b', 'visibility': 'list'},
        ],
      }),
      ['modello-a', 'modello-b'],
    );
    expect(
      ResponsesClient.parseModelList({
        'data': [
          {'id': 'gpt-5-mini'},
          {'id': 'gpt-5'},
        ],
      }),
      ['gpt-5-mini', 'gpt-5'],
    );
    expect(ResponsesClient.parseModelList({'models': []}), isEmpty);
  });

  group('Scontrino', () {
    final today = DateTime(2026, 12, 7);
    const cats = ['Spesa', 'Ristoranti e bar'];

    test('legge totale, data, negozio e categoria', () {
      final r = ReceiptData.parse(
        'Ecco: {"total": 23.45, "date": "2026-12-05", '
        '"merchant": "Esselunga", "category": "spesa", '
        '"description": "Spesa Esselunga"}',
        categories: cats,
        today: today,
      );
      expect(r.amountCents, 2345);
      expect(r.date, DateTime(2026, 12, 5));
      expect(r.merchant, 'Esselunga');
      expect(r.category, 'Spesa');
      expect(r.description, 'Spesa Esselunga');
    });

    test('importo come testo, data futura e categoria inventata scartate', () {
      final r = ReceiptData.parse(
        '{"total": "12,50", "date": "2027-01-01", "category": "Benzina"}',
        categories: cats,
        today: today,
      );
      expect(r.amountCents, 1250);
      expect(r.date, isNull);
      expect(r.category, isNull);
    });

    test('risposta senza JSON: errore leggibile', () {
      expect(
        () => ReceiptData.parse('non so', categories: cats, today: today),
        throwsA(isA<OpenAiException>()),
      );
    });
  });

  group('Continua con ChatGPT', () {
    late ProviderContainer container;
    late _MemoryStore store;
    late List<Uri> authorizeUrls;
    late List<http.Request> requests;
    late List<String> sseReplies;
    late String nonce;
    var expiresIn = 3600;

    String jwt(Map<String, Object?> claims) {
      String part(Object o) =>
          base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
      return '${part({'alg': 'none'})}.${part(claims)}.sig';
    }

    String sse(List<Map<String, Object?>> events) => events
        .map((e) => 'event: ${e['type']}\ndata: ${jsonEncode(e)}\n\n')
        .join();

    Map<String, String> form(http.Request r) => Uri.splitQueryString(r.body);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = _MemoryStore();
      authorizeUrls = [];
      requests = [];
      sseReplies = [];
      expiresIn = 3600;
      var tokenCount = 0;

      final mock = MockClient((req) async {
        requests.add(req);
        final url = req.url.toString();
        if (url == ChatGptAuth.tokenUri.toString()) {
          final f = form(req);
          tokenCount++;
          return http.Response(
            jsonEncode({
              'access_token': 'access-$tokenCount',
              'refresh_token': 'refresh-$tokenCount',
              if (f['grant_type'] == 'authorization_code')
                'id_token': jwt({
                  'iss': 'https://auth.openai.com',
                  'aud': f['client_id'],
                  'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
                  'nonce': nonce,
                  'email': 'me@example.com',
                  'https://api.openai.com/auth': {'chatgpt_plan_type': 'plus'},
                }),
              'token_type': 'Bearer',
              'expires_in': expiresIn,
              'scope': ChatGptAuth.scopes,
            }),
            200,
          );
        }
        if (url == ChatGptAuth.discoveryUri.toString()) {
          return http.Response(
            '{"revocation_endpoint":"https://auth.openai.com/oauth/revoke"}',
            200,
          );
        }
        if (url == 'https://auth.openai.com/oauth/revoke') {
          return http.Response('', 200);
        }
        if (req.url.path == '/v1/models') {
          return http.Response(
            jsonEncode({
              'data': [
                {'slug': 'gpt-6.1-sol', 'visibility': 'list'},
                {'slug': 'nascosto', 'visibility': 'hide'},
              ],
            }),
            200,
          );
        }
        if (req.url.path == '/v1/responses') {
          return http.Response.bytes(
            utf8.encode(sseReplies.removeAt(0)),
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }
        return http.Response('not found', 404);
      });

      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          secretStoreProvider.overrideWithValue(store),
          chatGptAuthFactoryProvider.overrideWithValue(
            () => ChatGptAuth(httpClient: mock),
          ),
          responsesClientFactoryProvider.overrideWithValue(
            (token) => ResponsesClient(accessToken: token, httpClient: mock),
          ),
          loopbackLoginRunnerProvider.overrideWithValue(({
            required buildAuthorizeUrl,
            required callbackPath,
          }) async {
            final url = buildAuthorizeUrl(
              Uri.parse('http://127.0.0.1:1455$callbackPath'),
            );
            authorizeUrls.add(url);
            nonce = url.queryParameters['nonce']!;
            return {
              'code': 'code-123',
              'state': url.queryParameters['state']!,
              if (url.queryParameters['client_id'] ==
                  ChatGptAuth.dynamicClientId)
                'client_id': 'oaiapp_123',
            };
          }),
        ],
      );
      await container.read(assistantConnectionProvider.future);
    });

    tearDown(() => container.dispose());

    Future<void> login() =>
        container.read(assistantConnectionProvider.notifier).connectChatGpt();

    test('primo accesso: registrazione dinamica con PKCE', () async {
      await login();
      final url = authorizeUrls.single;
      final q = url.queryParameters;
      expect(url.host, 'auth.openai.com');
      expect(q['client_id'], 'dynamic_agent_client');
      expect(q['agent_name_hint'], 'Financee');
      expect(q['ext_agent_host_id'], startsWith('urn:uuid:'));
      expect(q['scope'], contains('chatgpt.tokens.use.direct'));
      expect(q['code_challenge_method'], 'S256');
      expect(q['resource'], 'https://api.openai.com/v1');
      expect(q['redirect_uri'], 'http://127.0.0.1:1455/auth/callback');

      final exchange = form(requests.first);
      expect(exchange['grant_type'], 'authorization_code');
      expect(exchange['client_id'], 'oaiapp_123');
      expect(exchange['code_verifier'], isNotEmpty);
      expect(exchange['redirect_uri'], q['redirect_uri']);

      final connection = container.read(assistantConnectionProvider).value;
      expect(connection, isA<ChatGptConnection>());
      final session = (connection! as ChatGptConnection).session;
      expect(session.email, 'me@example.com');
      expect(session.planType, 'plus');
      expect(store.values['chatgpt_client_id'], 'oaiapp_123');
    });

    test('dopo l\'uscita riusa client e host, e revoca il token', () async {
      await login();
      final hostId = store.values['chatgpt_host_id'];
      await container.read(assistantConnectionProvider.notifier).disconnect();
      final revoke = requests.last;
      expect(revoke.url.path, '/oauth/revoke');
      expect(form(revoke)['token'], 'refresh-1');
      expect(store.values.containsKey('chatgpt_session'), isFalse);
      expect(container.read(assistantConnectedProvider), isFalse);

      await login();
      final q = authorizeUrls.last.queryParameters;
      expect(q['client_id'], 'oaiapp_123');
      expect(q.containsKey('agent_name_hint'), isFalse);
      expect(q['ext_agent_host_id'], hostId);
    });

    test('state diverso: il codice non viene scambiato', () async {
      final request = ChatGptAuth.newRequest(
        redirectUri: Uri.parse('http://127.0.0.1:1455/auth/callback'),
        hostId: newHostId(),
      );
      final auth = ChatGptAuth(
        httpClient: MockClient((_) async {
          fail('non deve chiamare OpenAI');
        }),
      );
      await expectLater(
        auth.completeSignIn(request, {
          'code': 'x',
          'state': 'altro',
          'client_id': 'oaiapp_1',
        }),
        throwsA(isA<OpenAiException>()),
      );
    });

    test(
      'domanda: streaming, strumenti nel namespace e rinnovo del token',
      () async {
        await seed();
        expiresIn = 60; // scade subito: la domanda rinnova il token
        await login();
        expiresIn = 3600;

        sseReplies.addAll([
          sse([
            {
              'type': 'response.output_item.done',
              'item': {
                'type': 'function_call',
                'id': 'fc_1',
                'call_id': 'call_1',
                'name': 'get_totals',
                'arguments': jsonEncode({
                  'from': '2026-11-01',
                  'to': '2026-11-30',
                  'group_by': 'category',
                }),
              },
            },
            {
              'type': 'response.completed',
              'response': {'output': []},
            },
          ]),
          sse([
            {
              'type': 'response.output_text.delta',
              'delta': 'Hai speso di più ',
            },
            {'type': 'response.output_text.delta', 'delta': 'in **Spesa**.'},
            {
              'type': 'response.completed',
              'response': {'output': []},
            },
          ]),
        ]);

        await container
            .read(assistantChatProvider.notifier)
            .send('In cosa ho speso di più a novembre?');

        final chat = container.read(assistantChatProvider);
        expect(
          chat.messages.last.isError,
          isFalse,
          reason: chat.messages.last.text,
        );
        expect(chat.messages.last.text, 'Hai speso di più in **Spesa**.');

        final refresh = requests
            .where((r) => r.url == ChatGptAuth.tokenUri)
            .map(form)
            .last;
        expect(refresh['grant_type'], 'refresh_token');
        expect(refresh['client_id'], 'oaiapp_123');
        expect(refresh['refresh_token'], 'refresh-1');
        expect(refresh.containsKey('scope'), isFalse);
        expect(store.values['chatgpt_session'], contains('refresh-2'));

        final calls = requests
            .where((r) => r.url.path == '/v1/responses')
            .toList();
        expect(calls, hasLength(2));
        expect(calls.first.headers['Authorization'], 'Bearer access-2');
        final first = jsonDecode(calls.first.body) as Map;
        expect(first['model'], 'gpt-6.1-sol');
        expect(first['store'], false);
        expect(first['stream'], true);
        expect(first['instructions'], contains('Financee'));
        expect((first['tools'] as List).single['type'], 'namespace');
        expect(
          (first['input'] as List).every((i) => (i as Map)['role'] != 'system'),
          isTrue,
        );

        final input = (jsonDecode(calls.last.body) as Map)['input'] as List;
        final call =
            input.firstWhere((i) => i['type'] == 'function_call') as Map;
        expect(call.containsKey('id'), isFalse);
        expect(call['call_id'], 'call_1');
        final output = input.last as Map;
        expect(output['type'], 'function_call_output');
        expect(output['call_id'], 'call_1');
        expect(
          ((jsonDecode(output['output'] as String) as Map)['groups'] as List)
              .first['key'],
          'Spesa',
        );
      },
    );

    test(
      'scontrino con il piano ChatGPT: input_image nella Responses API',
      () async {
        await login();
        sseReplies.add(
          sse([
            {
              'type': 'response.output_text.delta',
              'delta':
                  '{"total": 42.1, "date": "2026-11-30", '
                  '"merchant": "Coop", "category": "Spesa"}',
            },
            {
              'type': 'response.completed',
              'response': {'output': []},
            },
          ]),
        );
        final data = await container
            .read(receiptScannerProvider)
            .scan(
              Uint8List.fromList([1, 2, 3]),
              mimeType: 'image/png',
              categories: const ['Spesa'],
            );
        expect(data.amountCents, 4210);
        expect(data.date, DateTime(2026, 11, 30));
        expect(data.merchant, 'Coop');

        final call = requests.lastWhere((r) => r.url.path == '/v1/responses');
        final body = jsonDecode(call.body) as Map;
        expect(body.containsKey('tools'), isFalse);
        expect(body['instructions'], contains('Spesa'));
        final content = (body['input'] as List).single['content'] as List;
        expect(content.last, {
          'type': 'input_image',
          'image_url': 'data:image/png;base64,AQID',
        });
      },
    );

    test('limite del piano raggiunto: errore chiaro', () async {
      await login();
      sseReplies.add(
        sse([
          {
            'type': 'response.failed',
            'response': {
              'error': {
                'code': 'subscription_sharing_usage_limit_exceeded',
                'message': 'limit',
              },
            },
          },
        ]),
      );
      await container.read(assistantChatProvider.notifier).send('Ciao');
      final last = container.read(assistantChatProvider).messages.last;
      expect(last.isError, isTrue);
      expect(last.text, contains('limite d\'uso del tuo piano ChatGPT'));
    });
  });
}
