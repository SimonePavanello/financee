import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:financee/core/utils/formatters.dart';
import 'package:financee/data/app_database.dart';
import 'package:financee/data/default_categories.dart';
import 'package:financee/domain/pending_expenses.dart';
import 'package:financee/features/reports/csv_report_builder.dart';
import 'package:financee/l10n/l10n.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Map<String, Object?> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> _placeholders(String text) =>
    RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();

void main() {
  setUpAll(() async {
    for (final l in AppLanguage.values) {
      await initializeDateFormatting(l.intlLocale);
    }
  });
  tearDown(() => setAppLanguage(AppLanguage.it));

  test('italiano e inglese hanno le stesse chiavi e gli stessi segnaposto', () {
    final it = _arb('it'), en = _arb('en');
    final keys = {
      for (final k in it.keys)
        if (!k.startsWith('@')) k,
    };
    expect({
      for (final k in en.keys)
        if (!k.startsWith('@')) k,
    }, keys);
    for (final k in keys) {
      expect(
        _placeholders(en[k]! as String),
        _placeholders(it[k]! as String),
        reason: k,
      );
      expect((en[k]! as String).trim(), isNotEmpty, reason: k);
    }
  });

  test('lingua del dispositivo: italiano se è italiano, altrimenti inglese', () {
    expect(AppLanguage.forDevice(const Locale('it', 'CH')), AppLanguage.it);
    expect(AppLanguage.forDevice(const Locale('en', 'US')), AppLanguage.en);
    expect(AppLanguage.forDevice(const Locale('de')), AppLanguage.en);
  });

  test('testi, date e numeri seguono la lingua', () {
    expect(l10n.today, 'Oggi');
    expect(formatMoney(124050), '1.240,50\u00a0€');
    expect(centsToInput(1250), '12,50');

    setAppLanguage(AppLanguage.en);
    expect(l10n.today, 'Today');
    expect(l10n.fromTo('Cash', 'Savings'), 'From Cash to Savings');
    expect(formatMoney(124050), '€1,240.50');
    expect(formatPercent(0.443), '44.3%');
    expect(formatMonthYear(DateTime(2026, 11)), 'November 2026');
    expect(formatDate(DateTime(2026, 11, 6)), '06/11/2026');
    expect(centsToInput(1250), '12.50');
    expect(parseAmountToCents('12.5'), 1250);
    expect(parseAmountToCents('1,200'), 120000);
    expect(parseAmountToCents('1,200.50'), 120050);
    expect(parseAmountToCents('12,5'), 1250);
    expect(CsvReportBuilder.separator, ',');

    setAppLanguage(AppLanguage.it);
    expect(l10n.fromTo('Contanti', 'Risparmi'), 'Da Contanti a Risparmi');
    expect(parseAmountToCents('1.200,50'), 120050);
    expect(CsvReportBuilder.separator, ';');
  });

  group('nomi predefiniti', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('si traducono se non sono stati cambiati', () async {
      final categories = await db.getCategories();
      final groceries = categories.firstWhere((c) => c.name == 'Spesa');
      final home = categories.firstWhere((c) => c.name == 'Casa');
      await db.updateCategory(home.copyWith(name: 'Casa al mare'));

      await db.translateDefaultNames(AppLanguage.it, AppLanguage.en);
      final after = {for (final c in await db.getCategories()) c.id: c.name};
      expect(after[groceries.id], 'Groceries');
      expect(after[home.id], 'Casa al mare');
      expect(after.values, contains('Other expenses'));
      expect((await db.getAccounts()).single.name, 'Main account');

      await db.translateDefaultNames(AppLanguage.en, AppLanguage.it);
      expect(
        {for (final c in await db.getCategories()) c.id: c.name}[groceries.id],
        'Spesa',
      );
      expect((await db.getAccounts()).single.name, 'Conto principale');
    });

    test('un database nuovo nasce nella lingua dell\'app', () async {
      setAppLanguage(AppLanguage.en);
      final english = AppDatabase(NativeDatabase.memory());
      addTearDown(english.close);
      final names = [for (final c in await english.getCategories()) c.name];
      expect(names, contains('Restaurants & bars'));
      expect((await english.getAccounts()).single.name, 'Main account');
    });

    test('i buoni pasto si ritrovano anche col nome nell\'altra lingua', () async {
      final id = await db.enableMealVouchers();
      final category = await db.ensureMealVoucherCategory();
      setAppLanguage(AppLanguage.en);
      expect(await db.enableMealVouchers(), id);
      expect(await db.ensureMealVoucherCategory(), category);
    });
  });

  test('spese dette a voce in inglese', () {
    final today = DateTime(2026, 12, 10); // giovedì
    final english = [
      for (final c in kDefaultCategories)
        if (c.type == TxType.expense) c.englishName,
    ];
    final r = QuickExpenseParser.parse(
      'I spent 12 euros on pizza yesterday',
      categories: english,
      today: today,
    );
    expect(r.amountCents, 1200);
    expect(r.date, DateTime(2026, 12, 9));
    expect(r.category, 'Restaurants & bars');
    expect(r.description, 'Pizza');

    final monday = QuickExpenseParser.parse(
      'petrol 45.50 on monday',
      categories: english,
      today: today,
    );
    expect(monday.amountCents, 4550);
    expect(monday.date, DateTime(2026, 12, 7));
    expect(monday.category, 'Transport');
  });
}
