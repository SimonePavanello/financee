import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import 'currency.dart';

var _locale = 'it_IT';

var _displayCurrency = kDefaultCurrency;
var _currency = _currencyFormat(kDefaultCurrency);
var _percent = NumberFormat('#,##0.0', _locale);

/// `true` se la lingua usa la virgola per i decimali ("12,50").
bool get _decimalComma => !_locale.startsWith('en');

/// Locale di `intl` per date e numeri ("it_IT", "en_GB"). La imposta
/// `setAppLanguage`; nei test resta l'italiano.
void setFormattingLocale(String locale) {
  if (locale == _locale) return;
  _locale = locale;
  Intl.defaultLocale = locale;
  _currency = _currencyFormat(_displayCurrency);
  _percent = NumberFormat('#,##0.0', locale);
}

NumberFormat _currencyFormat(AppCurrency c) => NumberFormat.currency(
      locale: _locale,
      name: c.code,
      symbol: c.symbol,
      decimalDigits: 2,
    );

/// Valuta usata da [formatMoney] e dagli altri testi con importi.
/// La imposta l'app (vedi `currencyProvider`); nei test resta l'euro.
AppCurrency get displayCurrency => _displayCurrency;

/// "€", "$", "CHF"…
String get currencySymbol => _displayCurrency.symbol;

void setDisplayCurrency(AppCurrency currency) {
  if (currency == _displayCurrency) return;
  _displayCurrency = currency;
  _currency = _currencyFormat(currency);
}

/// "1.240,50 €"
String formatMoney(int cents) => _currency.format(cents / 100);

/// "+ 1.240,50 €" / "− 45,20 €"
String formatSignedMoney(int cents, {required bool isIncome}) =>
    '${isIncome ? '+' : '−'} ${formatMoney(cents.abs())}';

/// Formato compatto per gli assi dei grafici: "850", "1,2k", "15k".
String formatCompactAmount(double amount) {
  final v = amount.abs();
  if (v >= 1000000) return '${_trim(amount / 1000000)}M';
  if (v >= 1000) return '${_trim(amount / 1000)}k';
  return amount.round().toString();
}

String _trim(double v) {
  final s = v.toStringAsFixed(v.abs() >= 10 ? 0 : 1);
  if (s.endsWith('.0')) return s.substring(0, s.length - 2);
  return _decimalComma ? s.replaceAll('.', ',') : s;
}

/// 0.443 -> "44,3%"
String formatPercent(double ratio) => '${_percent.format(ratio * 100)}%';

/// "1 movimento" / "3 movimenti"
String plural(int n, String one, String many) => '$n ${n == 1 ? one : many}';

String capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// "Novembre 2026"
String formatMonthYear(DateTime d) =>
    capitalize(DateFormat('MMMM yyyy', _locale).format(d));

/// "novembre"
String formatMonthName(DateTime d) => DateFormat('MMMM', _locale).format(d);

/// "nov"
String formatShortMonth(DateTime d) =>
    capitalize(DateFormat('MMM', _locale).format(d));

/// "06/11/2026"
String formatDate(DateTime d) => DateFormat('dd/MM/yyyy', _locale).format(d);

/// "6 nov"
String formatShortDate(DateTime d) => DateFormat('d MMM', _locale).format(d);

/// "Venerdì"
String formatWeekday(DateTime d) =>
    capitalize(DateFormat('EEEE', _locale).format(d));

/// Intestazione dei gruppi giornalieri: "Oggi", "Ieri", "Lunedì 3 novembre".
String formatDayHeader(DateTime d, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final day = _dateOnly(d);
  if (day == today) return l10n.today;
  if (day == today.subtract(const Duration(days: 1))) return l10n.yesterday;
  final pattern = day.year == today.year ? 'EEEE d MMMM' : 'EEEE d MMMM yyyy';
  return capitalize(DateFormat(pattern, _locale).format(day));
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Converte l'input dell'utente ("12,50", "12.5", "1.200,00") in centesimi.
/// In inglese la virgola separa le migliaia ("1,200.50").
/// Restituisce `null` se l'input non è un importo valido.
int? parseAmountToCents(String input) {
  var s = input
      .trim()
      .replaceAll(RegExp(r'[\s€]'), '')
      .replaceAll(_displayCurrency.symbol, '');
  if (s.isEmpty) return null;

  final hasComma = s.contains(',');
  final hasDot = s.contains('.');
  if (hasComma && hasDot) {
    // Il separatore che compare per ultimo è quello decimale.
    if (s.lastIndexOf(',') > s.lastIndexOf('.')) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
  } else if (hasComma) {
    // "1,200" in inglese sono milleduecento; "12,5" resta 12,50.
    final thousands =
        !_decimalComma && RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(s);
    s = thousands ? s.replaceAll(',', '') : s.replaceAll(',', '.');
  }
  if ('.'.allMatches(s).length > 1) s = s.replaceAll('.', '');

  final value = double.tryParse(s);
  if (value == null || value.isNaN || value.isInfinite || value < 0) {
    return null;
  }
  return (value * 100).round();
}

/// Come [parseAmountToCents] ma accetta un segno meno iniziale
/// (es. saldo iniziale negativo di una carta di credito).
int? parseSignedAmountToCents(String input) {
  final s = input.trim();
  final negative = s.startsWith('-') || s.startsWith('−');
  final cents = parseAmountToCents(negative ? s.substring(1) : s);
  if (cents == null) return null;
  return negative ? -cents : cents;
}

/// Centesimi -> testo modificabile nel campo importo ("12,50"; in inglese
/// "12.50").
String centsToInput(int cents) {
  final s = (cents / 100).toStringAsFixed(2);
  return _decimalComma ? s.replaceAll('.', ',') : s;
}

/// Dimensione di un file: "820 KB", "2,4 MB".
String formatFileSize(int bytes) {
  if (bytes < 1024) return l10n.fileSizeBytes(bytes);
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = bytes / (1024 * 1024);
  return '${NumberFormat('0.#', _locale).format(mb)} MB';
}
