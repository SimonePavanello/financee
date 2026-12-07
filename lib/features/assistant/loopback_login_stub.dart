/// Sul web non si può ascoltare su 127.0.0.1.
const bool kLoopbackLoginSupported = false;

/// Vedi la versione `io`.
Future<Map<String, String>> runLoopbackLogin({
  required Uri Function(Uri redirectUri) buildAuthorizeUrl,
  required String callbackPath,
}) => throw UnsupportedError('Login ChatGPT non disponibile sul web');
