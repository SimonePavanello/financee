import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../data/sync/sync_code.dart';
import 'sync_types.dart';

const syncSupported = true;

final _cipher = AesGcm.with256bits();
final _context = utf8.encode('financee-sync-1');

/// Comprime e cifra i dati, fuori dal thread dell'interfaccia (con gli
/// allegati possono essere molti MB).
Future<Uint8List> _seal(SyncData data, Uint8List key) => Isolate.run(() async {
  final plain = gzip.encode(
    utf8.encode('${data.currencyCode}\n${data.backup}'),
  );
  final box = await _cipher.encrypt(
    plain,
    secretKey: SecretKey(key),
    aad: _context,
  );
  return box.concatenation();
});

Future<SyncData> _open(Uint8List bytes, Uint8List key) => Isolate.run(() async {
  try {
    final plain = await _cipher.decrypt(
      SecretBox.fromConcatenation(
        bytes,
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      ),
      secretKey: SecretKey(key),
      aad: _context,
    );
    final text = utf8.decode(gzip.decode(plain));
    final end = text.indexOf('\n');
    if (end < 0) throw const SyncException(SyncError.damaged);
    return (currencyCode: text.substring(0, end), backup: text.substring(end + 1));
  } on SyncException {
    rethrow;
  } catch (_) {
    throw const SyncException(SyncError.damaged);
  }
});

/// Reti che non portano a un altro dispositivo vicino: cellulare e VPN.
final _remoteInterface = RegExp(r'^(pdp_ip|rmnet|ccmni|utun|tun|ppp|ipsec)');

/// Indirizzi del dispositivo sulla rete locale (Wi-Fi o hotspot).
Future<List<String>> _localAddresses() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  bool wifi(NetworkInterface i) => i.name == 'en0' || i.name.startsWith('wlan');
  final local = [
    for (final i in interfaces)
      if (!_remoteInterface.hasMatch(i.name)) i,
  ]..sort((a, b) => (wifi(a) ? 0 : 1).compareTo(wifi(b) ? 0 : 1));
  return [
    for (final i in local)
      for (final a in i.addresses)
        if (!a.isLoopback && !a.isLinkLocal) a.address,
  ].take(4).toList();
}

/// Mette a disposizione una copia cifrata dei dati per un solo dispositivo:
/// dopo il primo trasferimento completo non risponde più.
class SyncSender {
  SyncSender._(this._server, this.code, this._sealed) {
    _server.listen(_handle, onError: (_) {});
  }

  /// [hosts] sostituisce gli indirizzi rilevati (nei test).
  static Future<SyncSender> start(SyncData data, {List<String>? hosts}) async {
    final addresses = hosts ?? await _localAddresses();
    if (addresses.isEmpty) throw const SyncException(SyncError.noNetwork);
    final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    try {
      final code = SyncCode.generate(hosts: addresses, port: server.port);
      return SyncSender._(server, code, await _seal(data, code.key));
    } catch (_) {
      await server.close(force: true);
      rethrow;
    }
  }

  final HttpServer _server;
  final SyncCode code;
  final Uint8List _sealed;
  final _sent = Completer<void>();

  /// Si completa quando l'altro dispositivo ha ricevuto tutto.
  Future<void> get sent => _sent.future;

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      final path = '/${code.token}';
      if (_sent.isCompleted) {
        response.statusCode = HttpStatus.notFound;
        await response.close();
      } else if (request.method == 'GET' && request.uri.path == path) {
        response
          ..headers.contentType = ContentType.binary
          ..contentLength = _sealed.length
          ..add(_sealed);
        await response.close();
      } else if (request.method == 'POST' && request.uri.path == path) {
        // Conferma dell'altro dispositivo: ha ricevuto e decifrato i dati.
        await response.close();
        if (!_sent.isCompleted) _sent.complete();
      } else {
        response.statusCode = HttpStatus.notFound;
        await response.close();
      }
    } catch (_) {
      // Connessione caduta a metà: l'altro dispositivo può riprovare.
    }
  }

  Future<void> close() => _server.close(force: true);
}

/// Scarica e decifra i dati dal dispositivo che mostra [code]. Riprova fino
/// a [timeout]: su iOS la prima connessione fallisce finché l'utente non
/// permette l'accesso alla rete locale.
Future<SyncData> receiveSyncData(
  SyncCode code, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3)
    ..idleTimeout = const Duration(seconds: 1)
    // I dispositivi si parlano direttamente, mai attraverso un proxy.
    ..findProxy = (_) => 'DIRECT';
  final watch = Stopwatch()..start();
  try {
    while (true) {
      for (final host in code.hosts) {
        final uri = Uri(
          scheme: 'http',
          host: host,
          port: code.port,
          path: '/${code.token}',
        );
        final Uint8List bytes;
        try {
          final response = await (await client.getUrl(uri))
              .close()
              .timeout(const Duration(seconds: 15));
          if (response.statusCode != HttpStatus.ok) {
            await response.drain<void>();
            throw const SyncException(SyncError.expired);
          }
          final builder = BytesBuilder(copy: false);
          await response.timeout(const Duration(seconds: 15)).forEach(builder.add);
          bytes = builder.takeBytes();
        } on IOException {
          continue;
        } on TimeoutException {
          continue;
        }
        final data = await _open(bytes, code.key);
        try {
          await (await client.postUrl(uri))
              .close()
              .timeout(const Duration(seconds: 5));
        } on Exception {
          // I dati ci sono: la conferma serve solo all'altra schermata.
        }
        return data;
      }
      if (watch.elapsed >= timeout) {
        throw const SyncException(SyncError.unreachable);
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  } finally {
    client.close(force: true);
  }
}
