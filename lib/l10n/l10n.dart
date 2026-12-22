import 'package:flutter/widgets.dart';

import '../core/utils/formatters.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Lingue dell'app: codice e nome nella lingua stessa.
enum AppLanguage {
  it('Italiano', Locale('it', 'IT'), 'it_IT'),
  en('English', Locale('en', 'GB'), 'en_GB');

  const AppLanguage(this.nativeName, this.locale, this.intlLocale);

  final String nativeName;
  final Locale locale;

  /// Locale di `intl` per date e numeri.
  final String intlLocale;

  static AppLanguage? fromCode(String? code) =>
      values.where((l) => l.name == code).firstOrNull;

  /// Lingua per il dispositivo: l'italiano se è la sua lingua, altrimenti
  /// l'inglese.
  static AppLanguage forDevice(Locale device) =>
      fromCode(device.languageCode) ?? AppLanguage.en;
}

var _language = AppLanguage.it;
var _l10n = lookupAppLocalizations(AppLanguage.it.locale);

/// I testi dell'app nella lingua scelta. Sono globali come i formattatori:
/// li usano anche calcoli e servizi senza un `BuildContext`. L'app imposta
/// la lingua con [setAppLanguage] prima di costruire le schermate; nei test
/// resta l'italiano.
AppLocalizations get l10n => _l10n;

/// Lingua in uso.
AppLanguage get appLanguage => _language;

void setAppLanguage(AppLanguage language) {
  if (language == _language) return;
  _language = language;
  _l10n = lookupAppLocalizations(language.locale);
  setFormattingLocale(language.intlLocale);
}
