import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/backup/backup.dart';
import 'package:financee/domain/salary.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

SalaryProfileEntity _profile({
  int id = 1,
  int payments = 13,
  int partTime = 100,
  DateTime? validFrom,
  DateTime? hireDate,
  String employer = '',
  String ccnl = '',
  String level = '',
}) => SalaryProfileEntity(
  id: id,
  employer: employer,
  ccnl: ccnl,
  level: level,
  contractType: ContractType.permanent,
  monthlyPayments: payments,
  partTimePercent: partTime,
  hireDate: hireDate,
  validFrom: validFrom ?? DateTime(2026),
  note: '',
  createdAt: DateTime(2026),
  municipalRate: 80,
  municipalExemptionCents: 0,
  spouseDependent: false,
  childrenUnder21: 0,
  childrenOver21: 0,
  otherDependents: 0,
  performanceBonusSubstitute: true,
);

var _nextId = 1;
SalaryItemEntity _item(
  SalaryItemKind kind,
  int cents, {
  int profileId = 1,
  SalaryItemFrequency? frequency,
  String label = '',
}) => SalaryItemEntity(
  id: _nextId++,
  profileId: profileId,
  kind: kind,
  label: label,
  amountCents: cents,
  frequency: frequency ?? kind.defaultFrequency,
  sortOrder: 0,
);

SalaryItemsCompanion _row(
  SalaryItemKind kind,
  int cents, [
  SalaryItemFrequency? frequency,
]) => SalaryItemsCompanion.insert(
  profileId: 0,
  kind: kind,
  amountCents: cents,
  frequency: frequency ?? kind.defaultFrequency,
);

void main() {
  group('calcoli', () {
    test('RAL dalle voci fisse, RAT con variabili e benefit', () {
      final s = SalarySummary(
        profile: _profile(payments: 14),
        items: [
          _item(SalaryItemKind.basePay, 180000),
          _item(SalaryItemKind.contingency, 50000),
          _item(SalaryItemKind.superminimum, 20000),
          // Un'indennità pagata solo 12 volte.
          _item(
            SalaryItemKind.otherFixed,
            5000,
            frequency: SalaryItemFrequency.monthly,
          ),
          _item(SalaryItemKind.performanceBonus, 150000),
          _item(SalaryItemKind.mealVouchers, 176000),
          _item(SalaryItemKind.overtime, 10000),
        ],
      );
      expect(s.ralCents, 250000 * 14 + 5000 * 12);
      expect(s.extrasCents, 150000 + 176000 + 10000 * 12);
      expect(s.ratCents, s.ralCents + s.extrasCents);
      expect(s.monthlyGrossCents, 255000);
      expect(s.fixedItems.map((t) => t.kind), [
        SalaryItemKind.basePay,
        SalaryItemKind.contingency,
        SalaryItemKind.superminimum,
        SalaryItemKind.otherFixed,
      ]);
      // La ripartizione va dalla voce più grande e le quote sommano a 1.
      expect(s.breakdown.first.kind, SalaryItemKind.basePay);
      expect(
        s.breakdown.fold<double>(0, (a, t) => a + t.share),
        closeTo(1, 1e-9),
      );
      expect(s.isPartTime, isFalse);
      expect(s.fullTimeRalCents, s.ralCents);
    });

    test('part-time: RAL riportata al tempo pieno', () {
      final s = SalarySummary(
        profile: _profile(payments: 13, partTime: 50),
        items: [_item(SalaryItemKind.basePay, 100000)],
      );
      expect(s.ralCents, 1300000);
      expect(s.fullTimeRalCents, 2600000);
    });

    test('titolo, anzianità e profilo in vigore', () {
      expect(
        SalarySummary(profile: _profile(), items: []).title,
        'Il mio contratto',
      );
      expect(
        SalarySummary(
          profile: _profile(ccnl: 'Commercio', level: '3°'),
          items: [],
        ).title,
        'CCNL Commercio, livello 3°',
      );
      final s = SalarySummary(
        profile: _profile(
          employer: 'Rossi S.p.A.',
          hireDate: DateTime(2019, 12, 22),
        ),
        items: [],
      );
      expect(s.title, 'Rossi S.p.A.');
      expect(s.seniorityYears(DateTime(2026, 12, 21)), 6);
      expect(s.seniorityYears(DateTime(2026, 12, 22)), 7);

      final history = SalarySummary.combine(
        [
          _profile(id: 1, validFrom: DateTime(2024, 3)),
          _profile(id: 2, validFrom: DateTime(2026, 1)),
          _profile(id: 3, validFrom: DateTime(2027, 2)),
        ],
        [
          _item(SalaryItemKind.basePay, 200000, profileId: 1),
          _item(SalaryItemKind.basePay, 210000, profileId: 2),
          _item(SalaryItemKind.basePay, 230000, profileId: 3),
        ],
      );
      expect(history.map((s) => s.id), [3, 2, 1]);
      final current = currentSalary(history, DateTime(2026, 12, 21))!;
      expect(current.id, 2);
      final previous = previousSalary(history, current)!;
      expect(previous.id, 1);
      expect(
        changeRatio(previous.ralCents, current.ralCents),
        closeTo(0.05, 1e-9),
      );
      expect(previousSalary(history, previous), isNull);
      // Tutti futuri: il primo che inizierà.
      expect(currentSalary(history, DateTime(2020))!.id, 1);
      expect(currentSalary(const [], DateTime(2026)), isNull);
    });
  });

  group('database', () {
    late AppDatabase db;

    setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('salva, modifica sostituendo le voci ed elimina', () async {
      final id = await db.saveSalaryProfile(
        SalaryProfilesCompanion(
          employer: const Value('Rossi S.p.A.'),
          validFrom: Value(DateTime(2026, 3, 15, 18, 30)),
        ),
        [
          _row(SalaryItemKind.basePay, 180000),
          _row(SalaryItemKind.welfare, 50000),
        ],
      );
      var profile = (await db.getSalaryProfiles()).single;
      expect(profile.validFrom, DateTime(2026, 3, 15));
      expect(profile.monthlyPayments, 13);
      expect(profile.partTimePercent, 100);
      var items = await db.getSalaryItems();
      expect(items.map((i) => (i.kind, i.sortOrder)), [
        (SalaryItemKind.basePay, 0),
        (SalaryItemKind.welfare, 1),
      ]);

      await db.saveSalaryProfile(
        SalaryProfilesCompanion(
          employer: const Value('Rossi S.p.A.'),
          monthlyPayments: const Value(14),
          validFrom: Value(DateTime(2026, 3, 15)),
        ),
        [_row(SalaryItemKind.basePay, 190000)],
        id: id,
      );
      profile = (await db.getSalaryProfiles()).single;
      expect(profile.monthlyPayments, 14);
      items = await db.getSalaryItems();
      expect(items.single.amountCents, 190000);
      expect(
        SalarySummary.combine([profile], items).single.ralCents,
        190000 * 14,
      );

      await db.deleteSalaryProfile(id);
      expect(await db.getSalaryProfiles(), isEmpty);
      expect(await db.getSalaryItems(), isEmpty);
    });

    test('profili e voci finiscono nel backup', () async {
      await db.saveSalaryProfile(
        SalaryProfilesCompanion(
          ccnl: const Value('Metalmeccanici'),
          validFrom: Value(DateTime(2025, 1)),
          hireDate: Value(DateTime(2020, 9, 1)),
        ),
        [
          _row(SalaryItemKind.basePay, 200000),
          _row(SalaryItemKind.companyCar, 300000),
        ],
      );
      final text = (await db.createBackup()).encode();

      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      await other.restoreBackup(
        BackupFile.parse(text, currentSchemaVersion: other.schemaVersion),
      );
      final restored = SalarySummary.combine(
        await other.getSalaryProfiles(),
        await other.getSalaryItems(),
      ).single;
      expect(restored.profile.ccnl, 'Metalmeccanici');
      expect(restored.profile.hireDate, DateTime(2020, 9, 1));
      expect(restored.ralCents, 200000 * 13);
      expect(restored.ratCents, 200000 * 13 + 300000);
    });
  });

  test('migrazione v11 -> v12: profili utilizzabili, dati invariati', () async {
    final dir = await Directory.systemTemp.createTemp('financee_migr_');
    final file = File('${dir.path}/v11.sqlite');
    final fresh = AppDatabase(NativeDatabase(file));
    final spesa = (await fresh.getCategories()).firstWhere(
      (c) => c.name == 'Spesa',
    );
    await fresh.addTransaction(
      type: TxType.expense,
      amountCents: 4520,
      categoryId: spesa.id,
      accountId: (await fresh.getAccounts()).single.id,
      date: DateTime(2026, 11, 4),
      note: 'Esselunga',
    );
    await fresh.close();
    final raw = sqlite3.open(file.path);
    raw.execute('DROP TABLE salary_items');
    raw.execute('DROP TABLE salary_profiles');
    raw.execute('PRAGMA user_version = 11');
    raw.close();

    final migrated = AppDatabase(NativeDatabase(file));
    final tx =
        (await migrated
                .watchTransactionsBetween(DateTime(2000), DateTime(2100))
                .first)
            .single;
    expect(tx.tx.note, 'Esselunga');
    expect(await migrated.getSalaryProfiles(), isEmpty);
    await migrated.saveSalaryProfile(
      SalaryProfilesCompanion(validFrom: Value(DateTime(2026))),
      [_row(SalaryItemKind.basePay, 150000)],
    );
    expect((await migrated.getSalaryItems()).single.amountCents, 150000);
    await migrated.close();
    await dir.delete(recursive: true);
  });

  test('migrazione v12 -> v13: dati fiscali con i valori predefiniti', () async {
    final dir = await Directory.systemTemp.createTemp('financee_migr_');
    final file = File('${dir.path}/v12.sqlite');
    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.getCategories();
    await fresh.close();
    // Tabella dei profili come nella v12, senza le colonne fiscali.
    final raw = sqlite3.open(file.path);
    raw.execute('DROP TABLE salary_items');
    raw.execute('DROP TABLE salary_profiles');
    raw.execute('''
      CREATE TABLE salary_profiles (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        employer TEXT NOT NULL DEFAULT '',
        ccnl TEXT NOT NULL DEFAULT '',
        level TEXT NOT NULL DEFAULT '',
        contract_type INTEGER NOT NULL DEFAULT 0,
        monthly_payments INTEGER NOT NULL DEFAULT 13,
        part_time_percent INTEGER NOT NULL DEFAULT 100,
        weekly_hours INTEGER NULL,
        hire_date INTEGER NULL,
        valid_from INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
      )''');
    raw.execute('''
      CREATE TABLE salary_items (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL REFERENCES salary_profiles (id) ON DELETE CASCADE,
        kind INTEGER NOT NULL,
        label TEXT NOT NULL DEFAULT '',
        amount_cents INTEGER NOT NULL,
        frequency INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )''');
    raw.execute(
      "INSERT INTO salary_profiles (employer, valid_from) VALUES ('Rossi', 1767225600)",
    );
    raw.execute('PRAGMA user_version = 12');
    raw.close();

    final migrated = AppDatabase(NativeDatabase(file));
    final p = (await migrated.getSalaryProfiles()).single;
    expect(p.employer, 'Rossi');
    expect(p.taxRegion, isNull);
    expect(p.municipalRate, 80);
    expect(p.employeeInpsRate, isNull);
    expect(p.childrenOver21, 0);
    expect(p.performanceBonusSubstitute, isTrue);
    await migrated.close();
    await dir.delete(recursive: true);
  });
}
