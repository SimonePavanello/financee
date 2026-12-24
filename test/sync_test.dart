import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/backup/backup.dart';
import 'package:financee/data/sample_data.dart';
import 'package:financee/data/sync/sync_code.dart';
import 'package:financee/features/sync/sync_transport_io.dart';
import 'package:financee/features/sync/sync_types.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:test/test.dart';

const _data = (backup: '{"prova": "è €"}', currencyCode: 'EUR');

Matcher _fails(SyncError error) => throwsA(
  isA<SyncException>().having((e) => e.error, 'error', error),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => initializeDateFormatting('it_IT'));

  Future<SyncSender> start([SyncData data = _data]) async {
    final sender = await SyncSender.start(data, hosts: ['127.0.0.1']);
    addTearDown(sender.close);
    return sender;
  }

  test('il codice QR si rilegge uguale', () {
    final code = SyncCode.generate(hosts: ['192.168.1.5', '10.0.0.2'], port: 5);
    final read = SyncCode.tryParse(code.encode())!;
    expect(read.hosts, code.hosts);
    expect(read.port, 5);
    expect(read.token, code.token);
    expect(read.key, code.key);
  });

  test('i codici non validi vengono rifiutati', () {
    final good = SyncCode.generate(hosts: ['192.168.1.5'], port: 80).encode();
    expect(SyncCode.tryParse(good), isNotNull);
    for (final bad in [
      '',
      'https://example.com',
      good.replaceFirst('192.168.1.5', 'example.com'),
      good.replaceFirst('192.168.1.5', '192.168.1.500'),
      good.replaceFirst(':80:', ':0:'),
      good.substring(0, good.length - 6),
      '$good:x',
    ]) {
      expect(SyncCode.tryParse(bad), isNull, reason: bad);
    }
  });

  test('tutti i dati arrivano identici sull\'altro dispositivo', () async {
    final from = AppDatabase(NativeDatabase.memory());
    final to = AppDatabase(NativeDatabase.memory());
    addTearDown(from.close);
    addTearDown(to.close);
    await insertSampleData(from);
    final original = await from.createBackup();

    final sender = await start((backup: original.encode(), currencyCode: 'USD'));
    final received = await receiveSyncData(
      SyncCode.tryParse(sender.code.encode())!,
    );
    await sender.sent.timeout(const Duration(seconds: 2));

    expect(received.currencyCode, 'USD');
    await to.restoreBackup(
      BackupFile.parse(received.backup, currentSchemaVersion: to.schemaVersion),
    );
    expect(original.hasSameData(await to.createBackup()), isTrue);
  });

  test('il codice vale una volta sola', () async {
    final sender = await start();
    expect(await receiveSyncData(sender.code), _data);
    await expectLater(receiveSyncData(sender.code), _fails(SyncError.expired));
  });

  test('sulla rete passano solo dati cifrati, e solo col percorso giusto',
      () async {
    final sender = await start();
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final base = 'http://127.0.0.1:${sender.code.port}';
    final wrong = await (await client.getUrl(Uri.parse('$base/altro'))).close();
    expect(wrong.statusCode, 404);
    await wrong.drain<void>();
    final right =
        await (await client.getUrl(Uri.parse('$base/${sender.code.token}')))
            .close();
    final bytes = [for (final c in await right.toList()) ...c];
    expect(String.fromCharCodes(bytes), isNot(contains('prova')));
  });

  test('con una chiave diversa i dati vengono rifiutati', () async {
    final sender = await start();
    final other = SyncCode.generate(hosts: ['127.0.0.1'], port: 1);
    await expectLater(
      receiveSyncData(
        SyncCode(
          hosts: sender.code.hosts,
          port: sender.code.port,
          token: sender.code.token,
          key: other.key,
        ),
      ),
      _fails(SyncError.damaged),
    );
  });

  test('se l\'altro dispositivo non risponde lo dice', () async {
    final sender = await start();
    final code = sender.code;
    await sender.close();
    await expectLater(
      receiveSyncData(code, timeout: Duration.zero),
      _fails(SyncError.unreachable),
    );
  });
}
