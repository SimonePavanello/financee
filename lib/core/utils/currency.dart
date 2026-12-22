import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

/// Valuta in cui l'utente tiene i conti. Gli importi nel database restano
/// in centesimi (unità minime): cambiare valuta cambia solo come vengono
/// mostrati, non li converte.
class AppCurrency {
  const AppCurrency(this.code, this.symbol, this.name, this.spokenWords);

  /// Codice ISO 4217 ("EUR").
  final String code;

  /// Simbolo mostrato accanto agli importi ("€").
  final String symbol;

  /// Nome per esteso, al singolare ("euro").
  final String name;

  /// Parole con cui si dice la valuta a voce ("12 dollari"), in minuscolo,
  /// oltre al codice e al simbolo.
  final List<String> spokenWords;

  /// Nome nella lingua dell'app ("dollaro statunitense", "US dollar").
  String get displayName => switch (appLanguage) {
    AppLanguage.it => name,
    AppLanguage.en => _englishNames[code] ?? name,
  };

  @override
  bool operator ==(Object other) => other is AppCurrency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

const kDefaultCurrency = AppCurrency('EUR', '€', 'euro', [
  'euro',
  'euri',
  'euros',
]);

const _englishNames = {
  'EUR': 'euro',
  'USD': 'US dollar',
  'GBP': 'British pound',
  'CHF': 'Swiss franc',
  'CAD': 'Canadian dollar',
  'AUD': 'Australian dollar',
  'SEK': 'Swedish krona',
  'NOK': 'Norwegian krone',
  'DKK': 'Danish krone',
  'PLN': 'Polish złoty',
  'CZK': 'Czech koruna',
  'RON': 'Romanian leu',
  'BRL': 'Brazilian real',
  'MXN': 'Mexican peso',
  'INR': 'Indian rupee',
  'CNY': 'Chinese yuan',
};

/// Valute selezionabili: tutte con due decimali, come i centesimi salvati.
const kCurrencies = <AppCurrency>[
  kDefaultCurrency,
  AppCurrency('USD', r'$', 'dollaro statunitense', ['dollari', 'dollaro', 'dollars', 'dollar']),
  AppCurrency('GBP', '£', 'sterlina britannica', ['sterline', 'sterlina', 'pounds', 'pound']),
  AppCurrency('CHF', 'CHF', 'franco svizzero', ['franchi', 'franco', 'franken', 'francs', 'franc']),
  AppCurrency('CAD', r'CA$', 'dollaro canadese', ['dollari canadesi', 'dollaro canadese']),
  AppCurrency('AUD', r'A$', 'dollaro australiano', ['dollari australiani', 'dollaro australiano']),
  AppCurrency('SEK', 'kr', 'corona svedese', ['corone svedesi', 'corona svedese']),
  AppCurrency('NOK', 'kr', 'corona norvegese', ['corone norvegesi', 'corona norvegese']),
  AppCurrency('DKK', 'kr', 'corona danese', ['corone danesi', 'corona danese']),
  AppCurrency('PLN', 'zł', 'złoty polacco', ['zloty', 'złoty']),
  AppCurrency('CZK', 'Kč', 'corona ceca', ['corone ceche', 'corona ceca', 'koruna']),
  AppCurrency('RON', 'lei', 'leu rumeno', ['lei', 'leu']),
  AppCurrency('BRL', r'R$', 'real brasiliano', ['reais', 'real']),
  AppCurrency('MXN', r'MX$', 'peso messicano', ['pesos', 'peso']),
  AppCurrency('INR', '₹', 'rupia indiana', ['rupie', 'rupia', 'rupees']),
  AppCurrency('CNY', '¥', 'yuan cinese', ['yuan', 'renminbi']),
];

/// Parole generiche per le valute scandinave e ceche, dette senza il paese.
const _sharedSpokenWords = [
  'corone',
  'corona',
  'kronor',
  'krona',
  'kroner',
  'krone',
  'crowns',
];

/// Tutte le parole e i simboli che, accanto a un numero, indicano una valuta
/// (di qualunque valuta supportata, non solo quella scelta): dalla più lunga
/// alla più corta, così "dollari canadesi" vince su "dollari".
final List<String> kCurrencyTokens = () {
  final tokens = <String>{
    for (final c in kCurrencies) ...[
      c.code.toLowerCase(),
      c.symbol.toLowerCase(),
      ...c.spokenWords,
    ],
    ..._sharedSpokenWords,
    'eur',
  }.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  return tokens;
}();

/// La valuta con il codice indicato, `null` se non è tra quelle supportate.
AppCurrency? currencyByCode(String? code) {
  if (code == null) return null;
  for (final c in kCurrencies) {
    if (c.code == code) return c;
  }
  return null;
}

/// Valuta proposta al primo avvio: quella del paese del dispositivo, se è
/// supportata, altrimenti l'euro.
AppCurrency suggestedCurrency(String? deviceLocale) {
  if (deviceLocale == null || deviceLocale.isEmpty) return kDefaultCurrency;
  try {
    final code = NumberFormat.simpleCurrency(locale: deviceLocale).currencyName;
    return currencyByCode(code) ?? kDefaultCurrency;
  } catch (_) {
    return kDefaultCurrency;
  }
}
