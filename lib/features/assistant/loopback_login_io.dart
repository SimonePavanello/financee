import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'openai_client.dart';

const bool kLoopbackLoginSupported = true;

/// Schema con cui la pagina locale chiude il browser e torna all'app
/// (registrato in AndroidManifest; su iOS lo gestisce
/// ASWebAuthenticationSession).
const _returnScheme = 'financee';

/// Porta preferita (quella degli esempi di OpenAI); se è occupata se ne usa
/// un'altra: per OpenAI può cambiare solo la porta.
const _preferredPort = 1455;

/// Apre la pagina di accesso di OpenAI nel browser di sistema (dentro
/// l'app: ASWebAuthenticationSession su iOS, Custom Tab su Android) e
/// aspetta il ritorno su `http://127.0.0.1:<porta><callbackPath>`.
///
/// Il server locale vive solo durante l'accesso. Quando riceve il ritorno
/// risponde con un rimando a `financee://`, che chiude il browser.
/// Restituisce i parametri del ritorno (code, state, client_id…).
Future<Map<String, String>> runLoopbackLogin({
  required Uri Function(Uri redirectUri) buildAuthorizeUrl,
  required String callbackPath,
}) async {
  HttpServer server;
  try {
    server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      _preferredPort,
    );
  } on SocketException {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  }

  final result = Completer<Map<String, String>>();
  final sub = server.listen((req) async {
    if (req.uri.path != callbackPath) {
      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
      return;
    }
    if (!result.isCompleted) result.complete(req.uri.queryParameters);
    const back = '$_returnScheme://auth-done';
    req.response
      ..statusCode = HttpStatus.found
      ..headers.set(HttpHeaders.locationHeader, back)
      ..headers.contentType = ContentType.html
      ..write(
        '<!doctype html><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width">'
        '<body style="font-family:sans-serif;text-align:center;padding:48px">'
        '<p>Accesso completato.</p>'
        '<p><a href="$back">Torna a Financee</a></p></body>',
      );
    await req.response.close();
  });

  try {
    final redirect = Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: server.port,
      path: callbackPath,
    );
    final browser = FlutterWebAuth2.authenticate(
      url: buildAuthorizeUrl(redirect).toString(),
      callbackUrlScheme: _returnScheme,
      options: const FlutterWebAuth2Options(
        // Mantiene la sessione di Safari/Chrome: se sei già entrato in
        // ChatGPT nel browser non devi rifare il login.
        preferEphemeral: false,
      ),
    );

    // Finisce quando arriva il ritorno sul server locale, oppure con un
    // errore se l'utente chiude il browser prima.
    final closed = browser.then<Map<String, String>>(
      (_) async {
        // Il browser si chiude subito dopo il rimando: il ritorno è già
        // arrivato (o arriva a momenti).
        return result.future.timeout(const Duration(seconds: 5));
      },
      onError: (Object e) {
        if (result.isCompleted) return result.future;
        if (e is PlatformException && e.code == 'CANCELED') {
          throw const OpenAiException('Accesso annullato.');
        }
        throw OpenAiException('Accesso non riuscito: $e');
      },
    );
    return await Future.any([result.future, closed]).timeout(
      const Duration(minutes: 10),
      onTimeout: () => throw const OpenAiException('Accesso scaduto. Riprova.'),
    );
  } on TimeoutException {
    throw const OpenAiException('Accesso non completato. Riprova.');
  } finally {
    await sub.cancel();
    await server.close(force: true);
  }
}
