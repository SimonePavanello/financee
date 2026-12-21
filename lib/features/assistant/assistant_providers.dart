import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/debts.dart';
import '../../domain/finance_context.dart';
import '../../domain/salary.dart';
import '../../domain/movements_filter.dart';
import '../../domain/savings_goals.dart';
import '../../providers.dart';
import 'chatgpt_auth.dart';
import 'loopback_login.dart';
import 'openai_client.dart';
import 'responses_client.dart';

// -----------------------------------------------------------------------------
// Segreti (nel portachiavi del sistema, mai nelle preferenze in chiaro)
// -----------------------------------------------------------------------------

/// Dove salvare chiave e token: astratto per poterlo sostituire nei test.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class _SecureSecretStore implements SecretStore {
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

final secretStoreProvider = Provider<SecretStore>(
  (ref) => _SecureSecretStore(),
);

// -----------------------------------------------------------------------------
// Fabbriche dei client (sostituibili nei test)
// -----------------------------------------------------------------------------

/// Client per la chiave API (Chat Completions).
final openAiClientFactoryProvider =
    Provider<OpenAiClient Function(String apiKey)>(
      (ref) =>
          (apiKey) => OpenAiClient(apiKey: apiKey),
    );

/// Client per il piano ChatGPT (Responses API).
final responsesClientFactoryProvider =
    Provider<ResponsesClient Function(String accessToken)>(
      (ref) =>
          (token) => ResponsesClient(accessToken: token),
    );

final chatGptAuthFactoryProvider = Provider<ChatGptAuth Function()>(
  (ref) => ChatGptAuth.new,
);

/// Apre la pagina di accesso e restituisce i parametri del ritorno.
typedef LoopbackLoginRunner = Future<Map<String, String>> Function({
  required Uri Function(Uri redirectUri) buildAuthorizeUrl,
  required String callbackPath,
});

final loopbackLoginRunnerProvider = Provider<LoopbackLoginRunner>(
  (ref) => runLoopbackLogin,
);

/// `true` se su questa piattaforma si può usare "Continua con ChatGPT"
/// (non sul web: serve un server locale su 127.0.0.1).
final chatGptLoginSupportedProvider = Provider<bool>(
  (ref) => kLoopbackLoginSupported,
);

// -----------------------------------------------------------------------------
// Connessione: chiave API oppure account ChatGPT
// -----------------------------------------------------------------------------

sealed class AssistantConnection {
  const AssistantConnection();
}

/// Chiave API di OpenAI: si paga a consumo sull'account API.
final class ApiKeyConnection extends AssistantConnection {
  const ApiKeyConnection(this.apiKey);

  final String apiKey;
}

/// Account ChatGPT: le richieste usano il piano dell'utente (Go, Plus…).
final class ChatGptConnection extends AssistantConnection {
  const ChatGptConnection(this.session);

  final ChatGptSession session;
}

class AssistantConnectionNotifier extends AsyncNotifier<AssistantConnection?> {
  static const apiKeyKey = 'openai_api_key';
  static const sessionKey = 'chatgpt_session';

  /// Restano anche dopo l'uscita: OpenAI chiede di riusare lo stesso
  /// client_id rilasciato e lo stesso identificativo di installazione.
  static const clientIdKey = 'chatgpt_client_id';
  static const hostIdKey = 'chatgpt_host_id';

  Future<ChatGptSession>? _refreshing;

  SecretStore get _store => ref.read(secretStoreProvider);

  @override
  Future<AssistantConnection?> build() async {
    final session = await _store.read(sessionKey);
    if (session != null) {
      try {
        return ChatGptConnection(
          ChatGptSession.fromJson(
            (jsonDecode(session) as Map).cast<String, Object?>(),
          ),
        );
      } catch (_) {
        await _store.delete(sessionKey);
      }
    }
    final key = await _store.read(apiKeyKey);
    return key == null ? null : ApiKeyConnection(key);
  }

  /// Verifica la chiave con OpenAI e, se valida, la salva.
  /// Lancia [OpenAiException] se non è valida.
  Future<void> connectApiKey(String apiKey) async {
    final key = apiKey.trim();
    final client = ref.read(openAiClientFactoryProvider)(key);
    try {
      await client.verifyKey();
    } finally {
      client.close();
    }
    await _forgetChatGpt();
    await _store.write(apiKeyKey, key);
    _set(ApiKeyConnection(key));
  }

  /// "Continua con ChatGPT": apre la pagina di accesso di OpenAI e salva i
  /// token. Lancia [OpenAiException] se l'accesso non riesce.
  Future<void> connectChatGpt() async {
    var hostId = await _store.read(hostIdKey);
    if (hostId == null) {
      hostId = newHostId();
      await _store.write(hostIdKey, hostId);
    }
    final issuedClientId = await _store.read(clientIdKey);

    ChatGptAuthRequest? request;
    final callback = await ref.read(loopbackLoginRunnerProvider)(
      callbackPath: ChatGptAuth.callbackPath,
      buildAuthorizeUrl: (redirect) {
        request = ChatGptAuth.newRequest(
          redirectUri: redirect,
          hostId: hostId!,
          issuedClientId: issuedClientId,
        );
        return request!.authorizeUrl;
      },
    );

    final auth = ref.read(chatGptAuthFactoryProvider)();
    final ChatGptSession session;
    try {
      session = await auth.completeSignIn(request!, callback);
    } finally {
      auth.close();
    }
    await _store.write(clientIdKey, session.clientId);
    await _store.write(sessionKey, jsonEncode(session.toJson()));
    await _store.delete(apiKeyKey);
    _set(ChatGptConnection(session));
  }

  /// Access token valido per il piano ChatGPT, rinnovato se sta per
  /// scadere. Se la sessione non è più rinnovabile la cancella e lancia
  /// [ChatGptSessionExpired].
  Future<String> chatGptAccessToken() async {
    final current = state.asData?.value;
    if (current is! ChatGptConnection) {
      throw const OpenAiException('Non sei collegato con ChatGPT.');
    }
    if (!current.session.expiresSoon()) return current.session.accessToken;
    final session = await (_refreshing ??= _refresh(current.session)
        .whenComplete(() => _refreshing = null));
    return session.accessToken;
  }

  Future<ChatGptSession> _refresh(ChatGptSession session) async {
    final auth = ref.read(chatGptAuthFactoryProvider)();
    try {
      final fresh = await auth.refresh(session);
      await _store.write(sessionKey, jsonEncode(fresh.toJson()));
      _set(ChatGptConnection(fresh));
      return fresh;
    } on ChatGptSessionExpired {
      await _store.delete(sessionKey);
      _set(null);
      rethrow;
    } finally {
      auth.close();
    }
  }

  /// Scollega l'assistente: revoca la sessione ChatGPT (se c'è), cancella
  /// chiave e token e chiude la conversazione in corso.
  Future<void> disconnect() async {
    await _forgetChatGpt();
    await _store.delete(apiKeyKey);
    _set(null);
    ref.invalidate(assistantChatProvider);
  }

  Future<void> _forgetChatGpt() async {
    final current = state.asData?.value;
    if (current is ChatGptConnection) {
      final auth = ref.read(chatGptAuthFactoryProvider)();
      try {
        await auth.revoke(current.session);
      } finally {
        auth.close();
      }
    }
    await _store.delete(sessionKey);
  }

  void _set(AssistantConnection? connection) {
    if (ref.mounted) state = AsyncData(connection);
  }
}

final assistantConnectionProvider =
    AsyncNotifierProvider<AssistantConnectionNotifier, AssistantConnection?>(
      AssistantConnectionNotifier.new,
    );

/// `true` se l'assistente è collegato (con chiave API o con ChatGPT).
final assistantConnectedProvider = Provider<bool>(
  (ref) => ref.watch(assistantConnectionProvider).asData?.value != null,
);

// -----------------------------------------------------------------------------
// Modelli
// -----------------------------------------------------------------------------

/// Modello predefinito con la chiave API.
const kDefaultOpenAiModel = 'gpt-5-mini';

/// Modelli proposti con la chiave API (se ne può scrivere un altro).
const kSuggestedOpenAiModels = ['gpt-5-mini', 'gpt-5', 'gpt-5-nano'];

class OpenAiModelNotifier extends Notifier<String> {
  static const _key = 'openai_model';

  @override
  String build() =>
      ref.watch(sharedPreferencesProvider).getString(_key) ??
      kDefaultOpenAiModel;

  void set(String model) {
    final m = model.trim();
    if (m.isEmpty) return;
    state = m;
    ref.read(sharedPreferencesProvider).setString(_key, m);
  }
}

final openAiModelProvider = NotifierProvider<OpenAiModelNotifier, String>(
  OpenAiModelNotifier.new,
);

/// Modelli disponibili con il piano ChatGPT dell'utente.
Future<List<String>> fetchChatGptModels(Ref ref) async {
  final token = await ref
      .read(assistantConnectionProvider.notifier)
      .chatGptAccessToken();
  final client = ref.read(responsesClientFactoryProvider)(token);
  try {
    return await client.listModels();
  } finally {
    client.close();
  }
}

final chatGptModelsProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final connection = await ref.watch(assistantConnectionProvider.future);
  if (connection is! ChatGptConnection) return const [];
  return fetchChatGptModels(ref);
});

/// Modello scelto per il piano ChatGPT (`null` finché non se ne sceglie uno).
class ChatGptModelNotifier extends Notifier<String?> {
  static const _key = 'chatgpt_model';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  void set(String model) {
    final m = model.trim();
    if (m.isEmpty) return;
    state = m;
    ref.read(sharedPreferencesProvider).setString(_key, m);
  }

  /// Modello da usare: quello scelto, altrimenti il primo offerto dal piano.
  Future<String> ensureValid() async {
    final current = state;
    if (current != null) return current;
    final models = await fetchChatGptModels(ref);
    if (models.isEmpty) {
      throw const OpenAiException(
        'Nessun modello disponibile con il tuo piano ChatGPT.',
      );
    }
    set(models.first);
    return models.first;
  }
}

final chatGptModelProvider = NotifierProvider<ChatGptModelNotifier, String?>(
  ChatGptModelNotifier.new,
);

// -----------------------------------------------------------------------------
// Dati da dare all'assistente
// -----------------------------------------------------------------------------

/// Legge dal database tutto quello che serve all'assistente, al momento
/// della domanda (così vede sempre i dati aggiornati).
Future<FinanceSnapshot> loadFinanceSnapshot(Ref ref) async {
  final db = ref.read(databaseProvider);
  final from = DateTime(1970);
  final to = DateTime(2200);
  // Letture dirette dal database: i provider senza ascoltatori in Riverpod 3
  // restano in pausa, quindi non si usa `ref.read(...future)`.
  final (
    transactions,
    transfers,
    accounts,
    balances,
    goals,
    goalDeltas,
    debts,
    debtPayments,
    categories,
  ) = await (
    db.watchTransactionsBetween(from, to).first,
    db.watchTransfersBetween(from, to).first,
    db.getAccounts(),
    db.watchAccountBalances().first,
    db.getSavingsGoals(),
    db.watchGoalAccountDeltas().first,
    db.getDebts(),
    db.watchDebtPayments().first,
    db.getCategories(),
  ).wait;
  final budgets = await db.getBudgets();
  final recurring = await watchRecurringItems(db).first;
  final salary = SalarySummary.combine(
    await db.getSalaryProfiles(),
    await db.getSalaryItems(),
  );
  final today = DateTime.now();
  return FinanceSnapshot(
    today: today,
    transactions: transactions,
    transfers: transfers,
    accounts: accounts,
    categories: categories,
    balances: balances,
    goals: GoalSummary.combine(
      goals: goals,
      accounts: accounts,
      deltas: goalDeltas,
      today: today,
    ),
    debts: DebtSummary.combine(debts, debtPayments),
    budgets: budgets,
    budgetWarningPercent: ref.read(budgetWarningPercentProvider),
    recurring: recurring,
    salary: salary,
  );
}

// -----------------------------------------------------------------------------
// Conversazione
// -----------------------------------------------------------------------------

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage(
    this.role,
    this.text, {
    this.isError = false,
    this.added = const [],
    this.links = const [],
  });

  final ChatRole role;
  final String text;

  /// Messaggio di errore (non viene rimandato al modello).
  final bool isError;

  /// Movimenti registrati dall'assistente durante questa risposta.
  final List<AddedMovement> added;

  /// Movimenti filtrati da aprire con "Vedi movimenti" (show_transactions).
  final List<MovementsFilter> links;

  ChatMessage withAdded(List<AddedMovement> added) =>
      ChatMessage(role, text, isError: isError, added: added, links: links);
}

/// Movimento registrato dall'assistente, annullabile dall'utente.
class AddedMovement {
  const AddedMovement({
    required this.id,
    required this.tx,
    this.undone = false,
  });

  final int id;
  final NewTransaction tx;
  final bool undone;

  AddedMovement markUndone() => AddedMovement(id: id, tx: tx, undone: true);
}

class AssistantChatState {
  const AssistantChatState({
    this.messages = const [],
    this.busy = false,
    this.status,
    this.partial = '',
  });

  final List<ChatMessage> messages;
  final bool busy;

  /// Cosa sta facendo l'assistente (es. "Analizzo i tuoi dati…").
  final String? status;

  /// Testo della risposta arrivato finora (in streaming).
  final String partial;

  AssistantChatState copyWith({String? status, String? partial}) =>
      AssistantChatState(
        messages: messages,
        busy: busy,
        status: status ?? this.status,
        partial: partial ?? this.partial,
      );
}

/// Conversazione con l'assistente. Resta in memoria finché l'app è aperta;
/// niente viene salvato sul dispositivo.
class AssistantChatNotifier extends Notifier<AssistantChatState> {
  /// Massimo di giri di strumenti per domanda (evita cicli infiniti).
  static const maxToolRounds = 8;

  @override
  AssistantChatState build() => const AssistantChatState();

  void clear() {
    if (state.busy) return;
    state = const AssistantChatState();
  }

  /// Movimenti registrati durante la risposta in corso.
  final _added = <AddedMovement>[];

  /// Filtri preparati con show_transactions durante la risposta in corso.
  final _links = <MovementsFilter>[];

  /// Elimina un movimento registrato dall'assistente.
  Future<void> undo(int id) async {
    await ref.read(databaseProvider).deleteTransaction(id);
    if (!ref.mounted) return;
    state = AssistantChatState(
      messages: [
        for (final m in state.messages)
          m.added.any((a) => a.id == id)
              ? m.withAdded([
                  for (final a in m.added) a.id == id ? a.markUndone() : a,
                ])
              : m,
      ],
      busy: state.busy,
      status: state.status,
      partial: state.partial,
    );
  }

  /// Esegue uno strumento: quelli di sola lettura sulla fotografia dei dati,
  /// show_transactions preparando il pulsante "Vedi movimenti",
  /// add_transaction scrivendo nel database.
  Future<Map<String, Object?>> _runTool(
    FinanceSnapshot snapshot,
    String name,
    Map<String, Object?> args,
  ) async {
    final tool = FinanceSnapshot.toolName(name);
    if (tool == 'show_transactions') {
      _status('Preparo i movimenti…');
      final prepared = snapshot.prepareMovementsFilter(args);
      final filter = prepared.filter;
      if (filter != null && !_links.any((l) => l.label == filter.label)) {
        _links.add(filter);
      }
      return prepared.result;
    }
    if (tool == 'set_budget') {
      final prepared = snapshot.prepareBudget(args);
      final category = prepared.category;
      if (category == null) return prepared.result;
      _status('Salvo il budget…');
      final db = ref.read(databaseProvider);
      final cents = prepared.cents;
      if (cents == null) {
        await db.deleteBudget(category.id);
      } else {
        await db.setBudget(category.id, cents);
      }
      return prepared.result;
    }
    if (tool != 'add_transaction') {
      return snapshot.runTool(name, args);
    }
    final prepared = snapshot.prepareTransaction(args);
    final tx = prepared.tx;
    if (tx == null) return prepared.error!;
    _status('Registro il movimento…');
    final id = await ref
        .read(databaseProvider)
        .addTransaction(
          type: tx.type,
          amountCents: tx.amountCents,
          categoryId: tx.category.id,
          accountId: tx.account.id,
          date: tx.date,
          note: tx.note,
        );
    _added.add(AddedMovement(id: id, tx: tx));
    final budget = snapshot.budgetAfter(tx, id);
    return {...tx.toJson(id), 'budget': ?budget};
  }

  Future<void> send(String text) async {
    final question = text.trim();
    if (question.isEmpty || state.busy) return;
    final connection = ref.read(assistantConnectionProvider).asData?.value;
    if (connection == null) return;

    final history = [...state.messages, ChatMessage(ChatRole.user, question)];
    state = AssistantChatState(
      messages: history,
      busy: true,
      status: 'Leggo i tuoi movimenti…',
    );

    _added.clear();
    _links.clear();
    try {
      final snapshot = await loadFinanceSnapshot(ref);
      final answer = switch (connection) {
        ApiKeyConnection(:final apiKey) => await _runChatCompletions(
          apiKey,
          snapshot,
          history,
        ),
        ChatGptConnection() => await _runResponses(snapshot, history),
      };
      if (!ref.mounted) return;
      state = AssistantChatState(
        messages: [
          ...history,
          ChatMessage(
            ChatRole.assistant,
            answer,
            added: [..._added],
            links: [..._links],
          ),
        ],
      );
    } catch (e) {
      if (!ref.mounted) return;
      // Anche se la risposta fallisce, i movimenti già registrati restano
      // visibili (e annullabili).
      state = AssistantChatState(
        messages: [
          ...history,
          ChatMessage(
            ChatRole.assistant,
            '$e',
            isError: true,
            added: [..._added],
          ),
        ],
      );
    }
  }

  void _status(String status, {String partial = ''}) {
    if (ref.mounted) state = state.copyWith(status: status, partial: partial);
  }

  static Map<String, Object?> _args(Object? raw) {
    try {
      return (jsonDecode(raw as String? ?? '{}') as Map)
          .cast<String, Object?>();
    } catch (_) {
      return const {};
    }
  }

  /// Chiave API: Chat Completions con function calling.
  Future<String> _runChatCompletions(
    String apiKey,
    FinanceSnapshot snapshot,
    List<ChatMessage> history,
  ) async {
    final client = ref.read(openAiClientFactoryProvider)(apiKey);
    final model = ref.read(openAiModelProvider);
    final messages = <Map<String, Object?>>[
      {'role': 'system', 'content': snapshot.systemPrompt()},
      for (final m in history)
        if (!m.isError) {'role': m.role.name, 'content': m.text},
    ];
    try {
      for (var round = 0; round <= maxToolRounds; round++) {
        _status(round == 0 ? 'Sto pensando…' : 'Analizzo i tuoi dati…');
        final reply = await client.chat(
          model: model,
          messages: messages,
          // All'ultimo giro niente strumenti: deve rispondere.
          tools: round < maxToolRounds ? FinanceSnapshot.toolDefinitions : null,
        );
        final calls = (reply['tool_calls'] as List<Object?>?) ?? const [];
        if (calls.isEmpty) {
          final content = (reply['content'] as String?)?.trim();
          if (content == null || content.isEmpty) {
            throw const OpenAiException('OpenAI non ha dato una risposta.');
          }
          return content;
        }
        messages.add({
          'role': 'assistant',
          'content': reply['content'],
          'tool_calls': calls,
        });
        for (final raw in calls) {
          final call = (raw! as Map).cast<String, Object?>();
          final fn = (call['function']! as Map).cast<String, Object?>();
          final result = await _runTool(
            snapshot,
            fn['name']! as String,
            _args(fn['arguments']),
          );
          messages.add({
            'role': 'tool',
            'tool_call_id': call['id'],
            'content': jsonEncode(result),
          });
        }
      }
    } finally {
      client.close();
    }
    throw const OpenAiException('L\'assistente non è riuscito a rispondere.');
  }

  /// Piano ChatGPT: Responses API in streaming, strumenti in un namespace.
  Future<String> _runResponses(
    FinanceSnapshot snapshot,
    List<ChatMessage> history,
  ) async {
    final connection = ref.read(assistantConnectionProvider.notifier);
    final token = await connection.chatGptAccessToken();
    final model = await ref.read(chatGptModelProvider.notifier).ensureValid();
    final client = ref.read(responsesClientFactoryProvider)(token);
    final instructions = snapshot.systemPrompt();
    final input = <Map<String, Object?>>[
      for (final m in history)
        if (!m.isError) {'role': m.role.name, 'content': m.text},
    ];
    try {
      for (var round = 0; round <= maxToolRounds; round++) {
        _status(round == 0 ? 'Sto pensando…' : 'Analizzo i tuoi dati…');
        var partial = '';
        final turn = await client.create(
          model: model,
          instructions: instructions,
          input: input,
          tools: round < maxToolRounds
              ? FinanceSnapshot.responsesTools
              : const [],
          onText: (delta) {
            partial += delta;
            _status('Scrivo…', partial: partial);
          },
        );
        if (turn.functionCalls.isEmpty) {
          final text = turn.text.trim();
          if (text.isEmpty) {
            throw const OpenAiException('OpenAI non ha dato una risposta.');
          }
          return text;
        }
        if (turn.text.trim().isNotEmpty) {
          input.add({'role': 'assistant', 'content': turn.text});
        }
        for (final call in turn.functionCalls) {
          // Con store: false gli elementi non restano sui server: si
          // rimanda la chiamata senza il suo id.
          input.add({...call}..remove('id'));
          input.add({
            'type': 'function_call_output',
            'call_id': call['call_id'],
            'output': jsonEncode(
              await _runTool(
                snapshot,
                call['name'] as String? ?? '',
                _args(call['arguments']),
              ),
            ),
          });
        }
      }
    } finally {
      client.close();
    }
    throw const OpenAiException('L\'assistente non è riuscito a rispondere.');
  }
}

final assistantChatProvider =
    NotifierProvider<AssistantChatNotifier, AssistantChatState>(
      AssistantChatNotifier.new,
    );
