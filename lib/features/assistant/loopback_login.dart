/// Login con ritorno su `http://127.0.0.1`: disponibile solo dove l'app può
/// aprire un server locale (Android, iOS, desktop), non sul web.
library;

export 'loopback_login_stub.dart' if (dart.library.io) 'loopback_login_io.dart';
