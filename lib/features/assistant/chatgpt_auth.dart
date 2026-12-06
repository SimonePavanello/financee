import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'openai_client.dart';

/// "Sign in with ChatGPT" per app locali (flusso documentato da OpenAI in
/// https://developers.openai.com/siwc/token-sharing-open-source): OAuth 2.0
/// con PKCE, client pubblico registrato dinamicamente al primo accesso e
/// ritorno su un server locale `http://127.0.0.1:<porta>/auth/callback`.
///
/// Le richieste di inferenza usano poi il piano ChatGPT dell'utente (Go,
/// Plus, Pro…) invece della fatturazione API.
class ChatGptAuth {
  ChatGptAuth({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  static final authorizeUri = Uri.parse(
    'https://auth.openai.com/api/accounts/authorize',
  );
  static final tokenUri = Uri.parse(
    'https://auth.openai.com/api/accounts/oauth/token',
  );
  static final discoveryUri = Uri.parse(
    'https://auth.openai.com/.well-known/openid-configuration',
  );
  static const issuer = 'https://auth.openai.com';
  static const resource = 'https://api.openai.com/v1';
  static const appName = 'Financee';

  /// Client da usare la prima volta: OpenAI ne rilascia uno nostro.
  static const dynamicClientId = 'dynamic_agent_client';

  /// Scope per l'identità e per usare il piano ChatGPT.
  static const scopes =
      'openid profile email offline_access resource.invoke '
      'chatgpt.tokens.use.direct';
  static const planScope = 'chatgpt.tokens.use.direct';

  /// Percorso del ritorno: deve restare identico tra un accesso e l'altro
  /// (può cambiare solo la porta).
  static const callbackPath = '/auth/callback';

  /// Prepara un tentativo di accesso (PKCE, state, nonce).
  static ChatGptAuthRequest newRequest({
    required Uri redirectUri,
    required String hostId,
    String? issuedClientId,
    String? idTokenHint,
  }) {
    final verifier = randomToken(48);
    final challenge = base64Url
        .encode(sha256.convert(ascii.encode(verifier)).bytes)
        .replaceAll('=', '');
    final state = randomToken(24);
    final nonce = randomToken(24);
    final clientId = issuedClientId ?? dynamicClientId;
    final uri = authorizeUri.replace(
      queryParameters: {
        'client_id': clientId,
        // Il nome serve solo alla prima registrazione.
        if (issuedClientId == null) 'agent_name_hint': appName,
        'ext_agent_host_id': hostId,
        'id_token_hint': ?idTokenHint,
        'response_type': 'code',
        'redirect_uri': redirectUri.toString(),
        'scope': scopes,
        'resource': resource,
        'state': state,
        'nonce': nonce,
        'code_challenge_method': 'S256',
        'code_challenge': challenge,
      },
    );
    return ChatGptAuthRequest(
      authorizeUrl: uri,
      redirectUri: redirectUri,
      clientId: clientId,
      verifier: verifier,
      state: state,
      nonce: nonce,
    );
  }

  /// Controlla i parametri del ritorno e scambia il codice con i token.
  Future<ChatGptSession> completeSignIn(
    ChatGptAuthRequest request,
    Map<String, String> callback,
  ) async {
    if (callback['state'] != request.state) {
      throw const OpenAiException(
        'Risposta di accesso non valida (state diverso). Riprova.',
      );
    }
    if (callback['error'] != null) {
      throw OpenAiException(
        callback['error'] == 'access_denied'
            ? 'Accesso annullato.'
            : 'Accesso non riuscito: ${callback['error_description'] ?? callback['error']}',
      );
    }
    final code = callback['code'];
    if (code == null || code.isEmpty) {
      throw const OpenAiException('Accesso non riuscito: codice mancante.');
    }

    // Alla prima registrazione OpenAI rilascia il nostro client_id.
    final returnedClientId = callback['client_id'];
    final String clientId;
    if (request.clientId == dynamicClientId) {
      if (returnedClientId == null || returnedClientId.isEmpty) {
        throw const OpenAiException(
          'Accesso non riuscito: OpenAI non ha rilasciato un client ID.',
        );
      }
      clientId = returnedClientId;
    } else {
      if (returnedClientId != null && returnedClientId != request.clientId) {
        throw const OpenAiException(
          'Risposta di accesso non valida (client diverso). Riprova.',
        );
      }
      clientId = request.clientId;
    }

    final json = await _postToken({
      'grant_type': 'authorization_code',
      'client_id': clientId,
      'code': code,
      'code_verifier': request.verifier,
      'redirect_uri': request.redirectUri.toString(),
      'resource': resource,
    });
    final session = ChatGptSession.fromTokenResponse(json, clientId: clientId);
    _validateIdToken(session.idToken, clientId: clientId, nonce: request.nonce);
    if (!session.scope.split(' ').contains(planScope)) {
      throw const OpenAiException(
        'Non hai autorizzato l\'uso del piano ChatGPT per Financee. '
        'Riprova e accetta tutte le autorizzazioni.',
      );
    }
    return session;
  }

  /// Rinnova i token (l'access token dura un'ora). Il refresh token ruota:
  /// va salvato quello nuovo.
  Future<ChatGptSession> refresh(ChatGptSession session) async {
    final json = await _postToken({
      'grant_type': 'refresh_token',
      'client_id': session.clientId,
      'refresh_token': session.refreshToken,
      'resource': resource,
    }, refreshing: true);
    return ChatGptSession.fromTokenResponse(
      json,
      clientId: session.clientId,
      previous: session,
    );
  }

  /// Revoca il refresh token (all'uscita). Gli errori vengono ignorati: i
  /// token locali si cancellano comunque.
  Future<void> revoke(ChatGptSession session) async {
    try {
      final res = await _http
          .get(discoveryUri)
          .timeout(const Duration(seconds: 15));
      final endpoint =
          (jsonDecode(res.body) as Map)['revocation_endpoint'] as String?;
      if (endpoint == null) return;
      await _http
          .post(
            Uri.parse(endpoint),
            body: {
              'token': session.refreshToken,
              'token_type_hint': 'refresh_token',
              'client_id': session.clientId,
            },
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {}
  }

  void close() => _http.close();

  Future<Map<String, Object?>> _postToken(
    Map<String, String> form, {
    bool refreshing = false,
  }) async {
    final http.Response res;
    try {
      res = await _http
          .post(tokenUri, body: form)
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const OpenAiException(
        'Impossibile contattare OpenAI. Controlla la connessione e riprova.',
      );
    }
    Map<String, Object?> json;
    try {
      json = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)
          .cast<String, Object?>();
    } catch (_) {
      json = const {};
    }
    if (res.statusCode == 200) return json;

    final error = json['error'];
    final code = error is String
        ? error
        : (error is Map ? error['code'] as String? : null);
    if (refreshing && (res.statusCode == 400 || res.statusCode == 401)) {
      throw ChatGptSessionExpired(code ?? 'refresh_failed');
    }
    throw OpenAiException(
      'Accesso a ChatGPT non riuscito (${code ?? res.statusCode}). Riprova.',
      statusCode: res.statusCode,
    );
  }

  /// Controlli dell'ID token. Arriva direttamente dall'endpoint dei token
  /// via HTTPS, quindi (OpenID Connect Core, 3.1.3.7) basta TLS al posto
  /// della firma; si verificano emittente, destinatario, scadenza e nonce.
  static void _validateIdToken(
    String? idToken, {
    required String clientId,
    required String nonce,
  }) {
    if (idToken == null) return;
    final claims = decodeJwtPayload(idToken);
    if (claims == null) {
      throw const OpenAiException('ID token non valido.');
    }
    final aud = claims['aud'];
    final audOk = aud == clientId || (aud is List && aud.contains(clientId));
    final exp = claims['exp'];
    final expired =
        exp is num &&
        DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000)
            .isBefore(DateTime.now().subtract(const Duration(minutes: 5)));
    if (claims['iss'] != issuer ||
        !audOk ||
        expired ||
        claims['nonce'] != nonce) {
      throw const OpenAiException(
        'ID token non valido (emittente, destinatario, scadenza o nonce).',
      );
    }
  }
}

/// Il refresh token non è più utilizzabile: serve un nuovo accesso.
class ChatGptSessionExpired extends OpenAiException {
  const ChatGptSessionExpired(this.code)
    : super('La sessione ChatGPT è scaduta: accedi di nuovo.');

  final String code;
}

/// Un tentativo di accesso in corso.
class ChatGptAuthRequest {
  const ChatGptAuthRequest({
    required this.authorizeUrl,
    required this.redirectUri,
    required this.clientId,
    required this.verifier,
    required this.state,
    required this.nonce,
  });

  final Uri authorizeUrl;
  final Uri redirectUri;
  final String clientId;
  final String verifier;
  final String state;
  final String nonce;
}

/// Token di accesso al piano ChatGPT, salvati nel portachiavi.
class ChatGptSession {
  const ChatGptSession({
    required this.clientId,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.idToken,
    this.scope = '',
    this.email,
    this.planType,
  });

  factory ChatGptSession.fromTokenResponse(
    Map<String, Object?> json, {
    required String clientId,
    ChatGptSession? previous,
  }) {
    final access = json['access_token'] as String?;
    if (access == null || access.isEmpty) {
      throw const OpenAiException('OpenAI non ha restituito un token.');
    }
    final idToken = json['id_token'] as String? ?? previous?.idToken;
    final claims = idToken == null ? null : decodeJwtPayload(idToken);
    final scope = json['scope'] ?? json['scopes'];
    return ChatGptSession(
      clientId: clientId,
      accessToken: access,
      refreshToken:
          json['refresh_token'] as String? ?? previous?.refreshToken ?? '',
      expiresAt: DateTime.now().add(
        Duration(seconds: (json['expires_in'] as num?)?.toInt() ?? 3600),
      ),
      idToken: idToken,
      scope: scope is List
          ? scope.join(' ')
          : (scope as String? ?? previous?.scope ?? ''),
      email: claims?['email'] as String? ?? previous?.email,
      planType: _planType(claims) ?? previous?.planType,
    );
  }

  factory ChatGptSession.fromJson(Map<String, Object?> json) => ChatGptSession(
    clientId: json['client_id']! as String,
    accessToken: json['access_token']! as String,
    refreshToken: json['refresh_token']! as String,
    expiresAt: DateTime.parse(json['expires_at']! as String),
    idToken: json['id_token'] as String?,
    scope: json['scope'] as String? ?? '',
    email: json['email'] as String?,
    planType: json['plan_type'] as String?,
  );

  final String clientId;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String? idToken;
  final String scope;
  final String? email;

  /// Piano ChatGPT ("plus", "go", …) se OpenAI lo indica nell'ID token.
  final String? planType;

  /// `true` se l'access token scade entro [margin].
  bool expiresSoon([Duration margin = const Duration(minutes: 5)]) =>
      DateTime.now().add(margin).isAfter(expiresAt);

  Map<String, Object?> toJson() => {
    'client_id': clientId,
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toIso8601String(),
    'id_token': ?idToken,
    'scope': scope,
    'email': ?email,
    'plan_type': ?planType,
  };

  static String? _planType(Map<String, Object?>? claims) {
    final auth = claims?['https://api.openai.com/auth'];
    if (auth is Map && auth['chatgpt_plan_type'] is String) {
      return auth['chatgpt_plan_type'] as String;
    }
    return null;
  }
}

/// Payload di un JWT senza verificarne la firma (`null` se malformato).
Map<String, Object?>? decodeJwtPayload(String jwt) {
  final parts = jwt.split('.');
  if (parts.length < 2) return null;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    return (jsonDecode(payload) as Map).cast<String, Object?>();
  } catch (_) {
    return null;
  }
}

final _random = Random.secure();

/// Stringa casuale sicura in base64url (per PKCE, state, nonce).
String randomToken(int bytes) => base64Url
    .encode(List<int>.generate(bytes, (_) => _random.nextInt(256)))
    .replaceAll('=', '');

/// Identificativo stabile di questa installazione (`urn:uuid:` v4).
String newHostId() {
  final b = List<int>.generate(16, (_) => _random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String hex(int from, int to) => b
      .sublist(from, to)
      .map((x) => x.toRadixString(16).padLeft(2, '0'))
      .join();
  return 'urn:uuid:${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}
