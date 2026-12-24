import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Contenuto del codice QR mostrato dal dispositivo che invia i dati: dove
/// raggiungerlo sulla rete locale e la chiave con cui sono cifrati.
///
/// La chiave passa solo dal QR, mai dalla rete: chi intercetta il
/// trasferimento non può leggere i dati.
class SyncCode {
  const SyncCode({
    required this.hosts,
    required this.port,
    required this.token,
    required this.key,
  });

  /// Nuovo codice con chiave e percorso casuali.
  factory SyncCode.generate({required List<String> hosts, required int port}) =>
      SyncCode(
        hosts: hosts,
        port: port,
        token: _encode(_randomBytes(16)),
        key: _randomBytes(kKeyLength),
      );

  static const _prefix = 'financee-sync:1:';

  /// AES-256.
  static const kKeyLength = 32;

  /// Indirizzi IPv4 del dispositivo, dal più probabile.
  final List<String> hosts;
  final int port;

  /// Percorso da chiedere: senza il QR non si ottiene nemmeno il file cifrato.
  final String token;
  final Uint8List key;

  String encode() => '$_prefix${hosts.join(',')}:$port:$token:${_encode(key)}';

  /// `null` se [text] non è un codice di sincronizzazione valido.
  static SyncCode? tryParse(String text) {
    if (!text.startsWith(_prefix)) return null;
    final parts = text.substring(_prefix.length).split(':');
    if (parts.length != 4) return null;
    final hosts = parts[0].split(',');
    final port = int.tryParse(parts[1]);
    if (!hosts.every(_isIPv4) || port == null || port < 1 || port > 65535) {
      return null;
    }
    if (!RegExp(r'^[A-Za-z0-9_-]{16,}$').hasMatch(parts[2])) return null;
    final Uint8List key;
    try {
      key = base64Url.decode(base64Url.normalize(parts[3]));
    } on FormatException {
      return null;
    }
    if (key.length != kKeyLength) return null;
    return SyncCode(hosts: hosts, port: port, token: parts[2], key: key);
  }

  static bool _isIPv4(String s) {
    final parts = s.split('.');
    return parts.length == 4 &&
        parts.every((p) {
          final n = RegExp(r'^\d{1,3}$').hasMatch(p) ? int.parse(p) : 256;
          return n <= 255;
        });
  }

  static String _encode(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }
}
