import 'package:financee/core/utils/currency.dart';
import 'package:financee/core/utils/formatters.dart';
import 'package:financee/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));
  tearDown(() => setDisplayCurrency(kDefaultCurrency));

  group('formattazione', () {
    test('di base è in euro', () {
      expect(formatMoney(124050), '1.240,50 €');
    });

    test('segue la valuta scelta', () {
      setDisplayCurrency(currencyByCode('USD')!);
      expect(formatMoney(124050), '1.240,50 \$');
      expect(currencySymbol, r'$');
      setDisplayCurrency(currencyByCode('CHF')!);
      expect(formatMoney(-500), '-5,00 CHF');
    });

    test("l'input accetta il simbolo della valuta", () {
      setDisplayCurrency(currencyByCode('GBP')!);
      expect(parseAmountToCents('£ 12,50'), 1250);
      expect(parseAmountToCents('12,50 €'), 1250);
    });
  });

  group('valute', () {
    test('codici unici', () {
      final codes = kCurrencies.map((c) => c.code).toSet();
      expect(codes.length, kCurrencies.length);
    });

    test('proposta dal paese del dispositivo', () {
      expect(suggestedCurrency('en_US').code, 'USD');
      expect(suggestedCurrency('de_CH').code, 'CHF');
      expect(suggestedCurrency('it_IT').code, 'EUR');
      expect(suggestedCurrency('ja_JP').code, 'EUR'); // non supportata
      expect(suggestedCurrency(null).code, 'EUR');
    });
  });

  group('provider', () {
    Future<ProviderContainer> container(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('al primo avvio la valuta non è scelta', () async {
      final c = await container({});
      expect(c.read(currencyChosenProvider), isFalse);
      expect(c.read(currencyProvider), kDefaultCurrency);
    });

    test('la scelta viene salvata', () async {
      final c = await container({});
      c.read(currencyProvider.notifier).set(currencyByCode('GBP')!);
      expect(c.read(currencyProvider).code, 'GBP');
      expect(c.read(currencyChosenProvider), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('currency_code'), 'GBP');
    });

    test(
      'un codice sconosciuto torna all\'euro e richiede la scelta',
      () async {
        final c = await container({'currency_code': 'XYZ'});
        expect(c.read(currencyProvider), kDefaultCurrency);
        expect(c.read(currencyChosenProvider), isFalse);
      },
    );
  });
}
