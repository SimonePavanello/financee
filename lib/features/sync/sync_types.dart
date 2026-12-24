/// Dati passati da un dispositivo all'altro: il backup completo e la valuta
/// (che nel file di backup non c'è).
typedef SyncData = ({String backup, String currencyCode});

enum SyncError {
  /// Il dispositivo che invia non è collegato a nessuna rete locale.
  noNetwork,

  /// Il dispositivo del QR non risponde (rete diversa, app chiusa).
  unreachable,

  /// Il codice non è più valido: già usato o scaduto.
  expired,

  /// I dati ricevuti non si possono decifrare.
  damaged,
}

class SyncException implements Exception {
  const SyncException(this.error);

  final SyncError error;

  @override
  String toString() => 'SyncException($error)';
}
