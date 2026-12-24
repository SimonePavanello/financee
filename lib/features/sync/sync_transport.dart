/// Trasferimento dei dati tra due dispositivi sulla stessa rete locale. Sul
/// web non è disponibile: un browser non può accettare connessioni.
library;

export 'sync_transport_stub.dart'
    if (dart.library.io) 'sync_transport_io.dart';
