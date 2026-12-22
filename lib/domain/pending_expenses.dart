import '../core/utils/currency.dart';
import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/default_categories.dart';
import '../l10n/l10n.dart';

/// Da dove arriva una spesa in coda.
enum ExpenseSource {
  siri,
  google,
  link;

  /// "da Siri", per i messaggi ("2 spese aggiunte da Siri").
  String get label => switch (this) {
    ExpenseSource.siri => l10n.fromSiri,
    ExpenseSource.google => l10n.fromGoogleAssistant,
    ExpenseSource.link => l10n.fromLink,
  };

  static ExpenseSource parse(Object? v) => switch (v) {
    'siri' || 'shortcuts' => ExpenseSource.siri,
    'google' || 'gemini' || 'assistant' => ExpenseSource.google,
    _ => ExpenseSource.link,
  };
}

/// Spesa registrata fuori dall'app (Siri, assistente Google, collegamento)
/// in attesa di essere importata.
///
/// Formato nel file della coda (`voice_queue.json`, nella cartella dati
/// dell'app, scritto anche dal codice nativo):
///
/// ```json
/// {"version": 1, "items": [{
///   "id": "…",                    // facoltativo, univoco
///   "amount": 12.5,               // euro, oppure null
///   "description": "Pizza",       // facoltativo
///   "category": "Ristoranti e bar", // facoltativo, nome della categoria
///   "account": "Revolut",         // facoltativo, nome del conto
///   "date": "2026-12-08",         // facoltativo, predefinito: oggi
///   "text": "12 euro di pizza ieri", // testo detto, se manca l'importo
///   "source": "siri",             // siri | google | link
///   "created_at": "2026-12-08T13:00:00Z"
/// }]}
/// ```
///
/// Basta l'importo oppure il testo: il resto viene dedotto all'import.
class PendingExpense {
  const PendingExpense({
    this.id,
    this.amountCents,
    this.description,
    this.category,
    this.account,
    this.date,
    this.text,
    this.source = ExpenseSource.link,
    this.createdAt,
  });

  final String? id;
  final int? amountCents;
  final String? description;
  final String? category;
  final String? account;
  final DateTime? date;
  final String? text;
  final ExpenseSource source;
  final DateTime? createdAt;

  /// `true` se non c'è niente da cui ricavare una spesa.
  bool get isEmpty =>
      amountCents == null &&
      (description?.trim().isEmpty ?? true) &&
      (text?.trim().isEmpty ?? true);

  static String? _str(Object? v) {
    if (v is! String) return null;
    final s = v.trim();
    return s.isEmpty ? null : s;
  }

  static int? _cents(Object? v) {
    if (v is num && v.isFinite && v > 0) return (v * 100).round();
    if (_str(v) case final s?) {
      final c = parseAmountToCents(s);
      if (c != null && c > 0) return c;
    }
    return null;
  }

  static DateTime? _day(Object? v) {
    final d = _str(v) == null ? null : DateTime.tryParse(_str(v)!);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  factory PendingExpense.fromJson(Map<Object?, Object?> json) => PendingExpense(
    id: _str(json['id']),
    amountCents: _cents(json['amount']),
    description: _str(json['description']),
    category: _str(json['category']),
    account: _str(json['account']),
    date: _day(json['date']),
    text: _str(json['text']),
    source: ExpenseSource.parse(json['source']),
    createdAt: DateTime.tryParse('${json['created_at']}'),
  );

  Map<String, Object?> toJson() => {
    'id': ?id,
    if (amountCents != null) 'amount': amountCents! / 100,
    'description': ?description,
    'category': ?category,
    'account': ?account,
    if (date != null) 'date': _iso(date!),
    'text': ?text,
    'source': source.name,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
  };

  /// Le voci di un file della coda. Accetta `{"items": [...]}` o una lista;
  /// le voci non valide vengono saltate.
  static List<PendingExpense> listFromJson(Object? json) {
    final raw = json is Map ? json['items'] : json;
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) PendingExpense.fromJson(item),
    ].where((e) => !e.isEmpty).toList();
  }
}

/// Una spesa pronta da salvare (o da completare nel modulo se manca
/// l'importo).
class ExpenseDraft {
  const ExpenseDraft({
    required this.date,
    this.amountCents,
    this.note = '',
    this.category,
    this.account,
    this.source = ExpenseSource.link,
  });

  final int? amountCents;
  final String note;
  final CategoryEntity? category;
  final AccountEntity? account;
  final DateTime date;
  final ExpenseSource source;

  /// Si può salvare senza chiedere nulla.
  bool get isComplete =>
      amountCents != null &&
      amountCents! > 0 &&
      category != null &&
      account != null;
}

/// Cosa si capisce da una frase come "12 euro di pizza ieri".
typedef ParsedExpense = ({
  int? amountCents,
  String? description,
  String? category,
  DateTime? date,
});

/// Interpretazione semplice del testo, senza AI: importo, data ("oggi",
/// "ieri", "sabato"), categoria per parole chiave e il resto come
/// descrizione.
class QuickExpenseParser {
  const QuickExpenseParser._();

  /// Una qualunque delle valute supportate, detta o col simbolo.
  static final _currency = kCurrencyTokens.map(RegExp.escape).join('|');

  /// Importo, con la valuta prima ("\$ 12") o dopo ("12 dollari") e gli
  /// eventuali centesimi ("12 euro e 50").
  static final _amount = RegExp(
    '(?:(?<![\\p{L}])(?<pre>$_currency)\\s*)?'
    '(?<![\\d.,])(?<num>\\d+(?:[.,]\\d{1,2})?)'
    '(?:\\s*(?<post>$_currency)(?![\\p{L}]))?'
    '(?:\\s+(?:e|and)\\s+(?<cents>\\d{1,2})(?:\\s*(?:centesimi|centesimo|cents|cent|pence|penny))?(?![\\p{L}\\d]))?',
    caseSensitive: false,
    unicode: true,
  );

  static const _weekdays = {
    'lunedì': DateTime.monday,
    'lunedi': DateTime.monday,
    'martedì': DateTime.tuesday,
    'martedi': DateTime.tuesday,
    'mercoledì': DateTime.wednesday,
    'mercoledi': DateTime.wednesday,
    'giovedì': DateTime.thursday,
    'giovedi': DateTime.thursday,
    'venerdì': DateTime.friday,
    'venerdi': DateTime.friday,
    'sabato': DateTime.saturday,
    'domenica': DateTime.sunday,
    'monday': DateTime.monday,
    'tuesday': DateTime.tuesday,
    'wednesday': DateTime.wednesday,
    'thursday': DateTime.thursday,
    'friday': DateTime.friday,
    'saturday': DateTime.saturday,
    'sunday': DateTime.sunday,
  };

  /// Parole (italiane e inglesi) che rimandano a una categoria predefinita
  /// (se esiste ancora con uno dei suoi nomi).
  static const keywords = {
    kRestaurantsCategory: [
      'pizza',
      'pizzeria',
      'ristorante',
      'bar',
      'caffè',
      'caffe',
      'cena',
      'pranzo',
      'aperitivo',
      'sushi',
      'colazione',
      'panino',
      'birra',
      'gelato',
      'trattoria',
      'osteria',
      'restaurant',
      'coffee',
      'dinner',
      'lunch',
      'breakfast',
      'beer',
      'sandwich',
      'pub',
    ],
    kGroceriesCategory: [
      'spesa',
      'supermercato',
      'esselunga',
      'coop',
      'conad',
      'lidl',
      'carrefour',
      'eurospin',
      'alimentari',
      'frutta',
      'pane',
      'groceries',
      'supermarket',
      'grocery',
    ],
    kTransportCategory: [
      'benzina',
      'carburante',
      'diesel',
      'treno',
      'autobus',
      'bus',
      'metro',
      'taxi',
      'uber',
      'parcheggio',
      'autostrada',
      'pedaggio',
      'biglietto',
      'petrol',
      'fuel',
      'train',
      'parking',
      'toll',
      'ticket',
    ],
  };

  /// Parole da togliere dalla descrizione.
  static final _filler = RegExp(
    r"\b(ho speso|ho pagato|spesi|speso|pagato|aggiungi|registra|una spesa|"
    r"spesa di|euro|eur|di|per|al|allo|alla|ai|agli|alle|il|lo|la|i|gli|le|"
    r"un|uno|una|oggi|ieri|l'altro ieri|altroieri|stamattina|stasera|"
    r"centesimi|cent|e|"
    r"i spent|i paid|spent|paid|add|record|an expense|expense of|euros|"
    r"dollars|for|at|the|a|an|on|today|yesterday|the day before yesterday|"
    r"this morning|tonight|cents|and)\b",
    caseSensitive: false,
  );

  /// [w] come parola intera, anche con lettere accentate (`\b` di Dart
  /// considera solo le lettere ASCII).
  static RegExp _word(String w) => RegExp(
    '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
    caseSensitive: false,
    unicode: true,
  );

  static ParsedExpense parse(
    String text, {
    required List<String> categories,
    required DateTime today,
  }) {
    var rest = ' ${text.trim()} ';
    final lower = rest.toLowerCase();

    // Importo: preferisce un numero accompagnato da una valuta ("12 euro",
    // "€ 12", "12 dollari").
    final matches = _amount.allMatches(rest).toList();
    final m =
        matches
            .where(
              (m) => m.namedGroup('pre') != null || m.namedGroup('post') != null,
            )
            .firstOrNull ??
        matches.firstOrNull;
    int? cents;
    if (m != null) {
      final number = m.namedGroup('num')!;
      final extraText = m.namedGroup('cents');
      cents = parseAmountToCents(number);
      final extra = int.tryParse(extraText ?? '');
      if (cents != null &&
          extra != null &&
          !number.contains(RegExp('[.,]'))) {
        cents += extra < 10 && extraText!.length == 1 ? extra * 10 : extra;
      }
      rest = rest.replaceRange(m.start, m.end, ' ');
    }
    if (cents != null && cents <= 0) cents = null;

    // Data.
    final day = DateTime(today.year, today.month, today.day);
    DateTime? date;
    if (lower.contains("l'altro ieri") ||
        lower.contains('altroieri') ||
        lower.contains('day before yesterday')) {
      date = day.subtract(const Duration(days: 2));
    } else if (RegExp(r'\b(ieri|yesterday)\b').hasMatch(lower)) {
      date = day.subtract(const Duration(days: 1));
    } else {
      for (final MapEntry(:key, :value) in _weekdays.entries) {
        final word = _word(key);
        if (word.hasMatch(lower)) {
          var back = (day.weekday - value) % 7;
          if (back == 0) back = 7;
          date = day.subtract(Duration(days: back));
          rest = rest.replaceAll(word, ' ');
          break;
        }
      }
    }

    // Categoria: prima le parole chiave, poi il nome della categoria.
    String? category;
    final words = RegExp(
      r"[\p{L}']+",
      unicode: true,
    ).allMatches(lower).map((w) => w.group(0)!).toSet();
    for (final MapEntry(:key, :value) in keywords.entries) {
      final name = categories.where(key.matches).firstOrNull;
      if (name != null && value.any(words.contains)) {
        category = name;
        break;
      }
    }
    category ??= categories.where((c) {
      final stems = RegExp(r'[\p{L}]{4,}', unicode: true)
          .allMatches(c.toLowerCase())
          .map((w) => w.group(0)!.substring(0, w.group(0)!.length.clamp(4, 6)));
      return stems.any((s) => words.any((w) => w.startsWith(s)));
    }).firstOrNull;

    rest = rest
        .replaceAll(RegExp(r'[€$£¥₹,.;:!?]'), ' ')
        .replaceAll(_filler, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (rest.length > 80) rest = rest.substring(0, 80).trim();

    return (
      amountCents: cents,
      description: rest.isEmpty ? null : capitalize(rest),
      category: category,
      date: date,
    );
  }
}

/// La categoria di spesa con questo nome (anche parziale), oppure quella
/// predefinita: "Altre spese" se c'è, altrimenti la prima.
CategoryEntity? pickExpenseCategory(
  List<CategoryEntity> categories,
  String? name,
) {
  final expense = [
    for (final c in categories)
      if (c.type == TxType.expense) c,
  ];
  final n = name?.trim().toLowerCase();
  if (n != null && n.isNotEmpty) {
    final exact = expense.where((c) => c.name.toLowerCase() == n).firstOrNull;
    if (exact != null) return exact;
    final partial = expense
        .where((c) => c.name.toLowerCase().contains(n))
        .toList();
    if (partial.length == 1) return partial.single;
  }
  return expense.where((c) => kOtherExpensesCategory.matches(c.name)).firstOrNull ??
      expense.firstOrNull;
}

/// Il conto con questo nome, oppure il primo conto normale (non buoni
/// pasto) nell'ordine dell'app.
AccountEntity? pickAccount(List<AccountEntity> accounts, String? name) {
  final n = name?.trim().toLowerCase();
  if (n != null && n.isNotEmpty) {
    final exact = accounts.where((a) => a.name.toLowerCase() == n).firstOrNull;
    if (exact != null) return exact;
    final partial = accounts
        .where((a) => a.name.toLowerCase().contains(n))
        .toList();
    if (partial.length == 1) return partial.single;
  }
  final sorted = [...accounts]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return sorted.where((a) => a.kind == AccountKind.standard).firstOrNull ??
      sorted.firstOrNull;
}

String _two(int n) => n.toString().padLeft(2, '0');
String _iso(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
