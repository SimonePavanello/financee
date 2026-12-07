import 'dart:convert';

import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/domain/finance_context.dart';
import 'package:financee/features/assistant/assistant_providers.dart';
import 'package:financee/features/assistant/chatgpt_auth.dart';
import 'package:financee/features/assistant/openai_client.dart';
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
