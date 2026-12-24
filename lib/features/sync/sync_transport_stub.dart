import '../../data/sync/sync_code.dart';
import 'sync_types.dart';

const syncSupported = false;

class SyncSender {
  static Future<SyncSender> start(SyncData data, {List<String>? hosts}) =>
      throw UnsupportedError('Sincronizzazione non disponibile sul web');

  SyncCode get code => throw UnimplementedError();

  Future<void> get sent => throw UnimplementedError();

  Future<void> close() async {}
}

Future<SyncData> receiveSyncData(SyncCode code) =>
    throw UnsupportedError('Sincronizzazione non disponibile sul web');
