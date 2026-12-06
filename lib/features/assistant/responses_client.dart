import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'openai_client.dart';

/// Risultato di una chiamata a `/v1/responses`: testo e chiamate a
/// strumenti (elementi `function_call`).
class ResponsesTurn {
  const ResponsesTurn({required this.text, required this.functionCalls});

  final String text;
  final List<Map<String, Object?>> functionCalls;
}

/// Client della Responses API in streaming, usato con il piano ChatGPT.
///
/// Regole del flusso "ChatGPT plan usage" (anteprima): `store: false`,
/// `stream: true`, cronologia intera in `input` a ogni richiesta, istruzioni
/// in `instructions` (niente messaggi con ruolo system), strumenti raccolti
/// in un namespace e niente temperature, max_output_tokens, ecc.
class ResponsesClient {
  ResponsesClient({
    required this.accessToken,
    http.Client? httpClient,
    Uri? baseUri,
  }) : _http = httpClient ?? http.Client(),
       _base = baseUri ?? Uri.parse('https://api.openai.com/v1/');

  final String accessToken;
  final http.Client _http;
  final Uri _base;

  static const _timeout = Duration(seconds: 120);

  /// Modelli disponibili con il piano (quelli con `visibility == "list"`).
  Future<List<String>> listModels() async {
    final http.Response res;
    try {
      res = await _http
          .get(
            _base.resolve('models'),
            headers: {'Authorization': 'Bearer $accessToken'},
          )
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const OpenAiException(
        'Impossibile contattare OpenAI. Controlla la connessione e riprova.',
      );
    }
    final body = utf8.decode(res.bodyBytes);
    // TEMPORANEO: per capire il formato della risposta sul piano ChatGPT.
    // Stampa solo l'elenco dei modelli (mai il token).
    debugPrint(
      '[Financee] GET /models -> ${res.statusCode}: '
      '${body.length > 3000 ? '${body.substring(0, 3000)}…' : body}',
    );
    if (res.statusCode != 200) throw _httpError(res.statusCode, body);
    return parseModelList(jsonDecode(body));
  }

  /// Estrae i nomi dei modelli dalla risposta di `/models`, accettando sia
  /// `{"data": [...]}` sia `{"models": [...]}` sia una lista semplice, con il
  /// nome in `slug`, `id` o `model`. Preferisce quelli con
  /// `visibility == "list"`; se nessuno lo indica, li tiene tutti tranne
  /// quelli nascosti.
  static List<String> parseModelList(Object? json) {
    final Object? raw = json is Map
        ? (json['data'] ?? json['models'] ?? json['items'])
        : json;
    final items = raw is List ? raw : const [];
    final visible = <String>[];
    final others = <String>[];
    for (final m in items) {
      final String? slug;
      Object? visibility;
      if (m is String) {
        slug = m;
      } else if (m is Map) {
        final name = m['slug'] ?? m['id'] ?? m['model'] ?? m['name'];
        slug = name is String ? name : null;
        visibility = m['visibility'];
      } else {
        slug = null;
      }
      if (slug == null || slug.isEmpty) continue;
      if (visibility == 'list') {
        if (!visible.contains(slug)) visible.add(slug);
      } else if (visibility == null ||
          visibility is! String ||
          !const {'hide', 'hidden', 'none'}.contains(visibility)) {
        if (!others.contains(slug)) others.add(slug);
      }
    }
    return visible.isNotEmpty ? visible : others;
  }

  /// Una risposta del modello. [onText] riceve il testo man mano che arriva.
  Future<ResponsesTurn> create({
    required String model,
    required String instructions,
    required List<Map<String, Object?>> input,
    List<Map<String, Object?>> tools = const [],
    void Function(String delta)? onText,
  }) async {
    final req = http.Request('POST', _base.resolve('responses'))
      ..headers.addAll({
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
      })
      ..body = jsonEncode({
        'model': model,
        'instructions': instructions,
        'input': input,
        if (tools.isNotEmpty) 'tools': tools,
        'store': false,
        'stream': true,
      });

    final http.StreamedResponse res;
    try {
      res = await _http.send(req).timeout(_timeout);
    } catch (_) {
      throw const OpenAiException(
        'Impossibile contattare OpenAI. Controlla la connessione e riprova.',
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final body = await res.stream.bytesToString();
      throw _httpError(res.statusCode, body);
    }

    final text = StringBuffer();
    final calls = <Map<String, Object?>>[];
    var completed = false;

    await for (final event in parseSse(res.stream).timeout(_timeout)) {
      final type = event['type'];
      switch (type) {
        case 'response.output_text.delta':
          final delta = event['delta'] as String? ?? '';
          text.write(delta);
          onText?.call(delta);
        case 'response.output_item.done':
          final item = event['item'];
          if (item is Map && item['type'] == 'function_call') {
            calls.add(item.cast<String, Object?>());
          }
        case 'response.completed':
          completed = true;
          // Se lo stream non ha mandato gli elementi uno per uno, si
          // leggono dalla risposta finale.
          final output = (event['response'] as Map?)?['output'];
          if (output is List) {
            if (calls.isEmpty) {
              calls.addAll(
                output
                    .whereType<Map>()
                    .where((i) => i['type'] == 'function_call')
                    .map((i) => i.cast<String, Object?>()),
              );
            }
            if (text.isEmpty) text.write(_outputText(output));
          }
        case 'response.failed' || 'response.incomplete' || 'error':
          final error =
              (event['response'] as Map?)?['error'] ?? event['error'] ?? event;
          throw _inferenceError(error is Map ? error : const {}, type);
      }
    }
    if (!completed) {
      throw const OpenAiException('La risposta di OpenAI si è interrotta.');
    }
    return ResponsesTurn(text: text.toString(), functionCalls: calls);
  }

  void close() => _http.close();

  static String _outputText(List<Object?> output) {
    final b = StringBuffer();
    for (final item in output.whereType<Map>()) {
      if (item['type'] != 'message') continue;
      for (final part
          in (item['content'] as List? ?? const []).whereType<Map>()) {
        if (part['type'] == 'output_text') b.write(part['text'] ?? '');
      }
    }
    return b.toString();
  }

  static OpenAiException _httpError(int status, String body) {
    Map<Object?, Object?> error = const {};
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        final e = json['error'];
        error = e is Map ? e : {'message': json['detail'] ?? e};
      }
    } catch (_) {}
    return _inferenceError(error, null, status: status);
  }

  /// Traduce gli errori del piano ChatGPT
  /// (https://developers.openai.com/siwc/token-sharing-open-source/errors-and-recovery).
  static OpenAiException _inferenceError(
    Map<Object?, Object?> error,
    Object? eventType, {
    int? status,
  }) {
    final code = error['code'] as String?;
    final detail = error['message'] as String?;
    final message = switch (code) {
      'subscription_sharing_usage_limit_exceeded' =>
        'Hai raggiunto il limite d\'uso del tuo piano ChatGPT per Financee. '
            'Puoi controllarlo in ChatGPT, Impostazioni > Utilizzo.',
      'subscription_sharing_usage_unavailable' ||
      'subscription_sharing_user_unavailable' => 'Il piano ChatGPT non è disponibile in questo momento. Riprova tra poco.',
      'subscription_sharing_user_not_eligible' =>
        'Il tuo account ChatGPT non può usare il piano in app esterne '
            '(serve Go, Plus, Pro o Business).',
      'subscription_sharing_unsupported_capability' =>
        'Richiesta non supportata dal piano ChatGPT'
            '${error['param'] == null ? '' : ' (${error['param']})'}: '
            'prova un altro modello.',
      'subscription_sharing_invalid_user' =>
        'La sessione ChatGPT non è più valida: accedi di nuovo.',
      _ when eventType == 'response.incomplete' =>
        'La risposta è stata interrotta prima della fine. Riprova.',
      _ => switch (status) {
        401 => 'La sessione ChatGPT non è più valida: accedi di nuovo.',
        403 => 'Il piano ChatGPT non è utilizzabile per questa richiesta.',
        404 => 'Modello non trovato: scegline un altro nelle impostazioni.',
        429 => 'Limite d\'uso raggiunto. Riprova più tardi.',
        final s? when s >= 500 =>
          'OpenAI non risponde in questo momento. Riprova tra poco.',
        _ => 'Errore OpenAI${code == null ? '' : ' ($code)'}.',
      },
    };
    return OpenAiException(
      detail == null || detail.isEmpty ? message : '$message\n$detail',
      statusCode: status,
    );
  }
}

/// Legge uno stream Server-Sent Events e restituisce il JSON di ogni
/// evento `data:` (ignora `[DONE]` e le righe non JSON).
Stream<Map<String, Object?>> parseSse(Stream<List<int>> bytes) async* {
  final data = StringBuffer();
  await for (final line
      in bytes.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        final event = _decode(data.toString());
        data.clear();
        if (event != null) yield event;
      }
      continue;
    }
    if (line.startsWith('data:')) {
      if (data.isNotEmpty) data.write('\n');
      data.write(line.substring(5).trimLeft());
    }
  }
  if (data.isNotEmpty) {
    final event = _decode(data.toString());
    if (event != null) yield event;
  }
}

Map<String, Object?>? _decode(String data) {
  if (data == '[DONE]') return null;
  try {
    final json = jsonDecode(data);
    return json is Map ? json.cast<String, Object?>() : null;
  } catch (_) {
    return null;
  }
}
