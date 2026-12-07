import 'dart:convert';

import 'package:http/http.dart' as http;

/// Errore leggibile dall'utente restituito dalle chiamate a OpenAI.
class OpenAiException implements Exception {
  const OpenAiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Client minimo per l'API di OpenAI: verifica della chiave e Chat
/// Completions con gli strumenti (function calling).
///
/// Le richieste partono direttamente dal dispositivo verso api.openai.com,
/// con la chiave dell'utente: nessun server intermedio.
class OpenAiClient {
  OpenAiClient({required this.apiKey, http.Client? httpClient, Uri? baseUri})
    : _http = httpClient ?? http.Client(),
      _base = baseUri ?? Uri.parse('https://api.openai.com/v1/');

  final String apiKey;
  final http.Client _http;
  final Uri _base;

  static const _timeout = Duration(seconds: 90);

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $apiKey',
    'Content-Type': 'application/json',
  };

  /// Controlla che la chiave sia valida (elenco modelli).
  Future<void> verifyKey() async {
    final res = await _send(
      () => _http.get(_base.resolve('models'), headers: _headers),
    );
    _check(res);
  }

  /// Una chiamata a Chat Completions. Restituisce il messaggio
  /// dell'assistente (con `content` e/o `tool_calls`).
  Future<Map<String, Object?>> chat({
    required String model,
    required List<Map<String, Object?>> messages,
    List<Map<String, Object?>>? tools,
    bool jsonOutput = false,
  }) async {
    final body = jsonEncode({
      'model': model,
      if (jsonOutput) 'response_format': {'type': 'json_object'},
      'messages': messages,
      if (tools != null && tools.isNotEmpty) 'tools': tools,
      // Non conservare le conversazioni sui server di OpenAI.
      'store': false,
    });
    final res = await _send(
      () => _http.post(
        _base.resolve('chat/completions'),
        headers: _headers,
        body: body,
      ),
    );
    _check(res);
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
    final choices = json['choices'] as List<Object?>?;
    if (choices == null || choices.isEmpty) {
      throw const OpenAiException('Risposta vuota da OpenAI.');
    }
    final message = (choices.first! as Map<String, Object?>)['message'];
    return (message as Map).cast<String, Object?>();
  }

  void close() => _http.close();

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on OpenAiException {
      rethrow;
    } catch (e) {
      throw OpenAiException(
        'Impossibile contattare OpenAI. Controlla la connessione e riprova.',
      );
    }
  }

  void _check(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    String? detail;
    try {
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      detail = ((json as Map)['error'] as Map?)?['message'] as String?;
    } catch (_) {}
    final message = switch (res.statusCode) {
      401 => 'Chiave API non valida o revocata.',
      403 => 'La chiave non ha accesso a questa risorsa o al modello scelto.',
      404 => 'Modello non trovato: controlla il nome nelle impostazioni.',
      429 => 'Limite raggiunto o credito esaurito sull\'account OpenAI. Riprova più tardi o controlla la fatturazione.',
      >= 500 => 'OpenAI non risponde in questo momento. Riprova tra poco.',
      _ => 'Errore OpenAI (${res.statusCode}).',
    };
    throw OpenAiException(
      detail == null || res.statusCode == 401 ? message : '$message\n$detail',
      statusCode: res.statusCode,
    );
  }
}
