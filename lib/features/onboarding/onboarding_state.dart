import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';

// Stato della guida: benvenuto, tour e suggerimenti. Sta nelle preferenze
// del dispositivo e non entra nel backup (non è in kBackupSettingKeys):
// ripristinando i dati su un telefono nuovo la guida resta com'è lì.

/// Chiavi delle preferenze usate dalla guida.
const kOnboardingDoneKey = 'onboarding_done';
const kTourPendingKey = 'tour_pending';
const kDismissedHintsKey = 'dismissed_hints';

/// `true` quando il benvenuto è stato completato. Chi aveva già scelto la
/// valuta (installazioni precedenti alla guida) lo ha già fatto.
class OnboardingDoneNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(kOnboardingDoneKey) ??
        ref.watch(currencyChosenProvider);
  }

  void complete() {
    ref.read(sharedPreferencesProvider).setBool(kOnboardingDoneKey, true);
    state = true;
  }
}

final onboardingDoneProvider = NotifierProvider<OnboardingDoneNotifier, bool>(
  OnboardingDoneNotifier.new,
);

/// `true` se il tour della Home va mostrato: dopo il benvenuto o quando lo
/// si chiede dalle impostazioni. Resta salvato finché non lo si finisce o
/// lo si salta, così se l'app si chiude a metà si ripresenta.
class TourPendingNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(kTourPendingKey) ?? false;

  void request() => _set(true);

  void complete() => _set(false);

  void _set(bool value) {
    ref.read(sharedPreferencesProvider).setBool(kTourPendingKey, value);
    state = value;
  }
}

final tourPendingProvider = NotifierProvider<TourPendingNotifier, bool>(
  TourPendingNotifier.new,
);

/// Suggerimenti già chiusi (nomi di [SectionHint]).
class DismissedHintsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {
    ...?ref.watch(sharedPreferencesProvider).getStringList(kDismissedHintsKey),
  };

  bool isDismissed(String hint) => state.contains(hint);

  void dismiss(String hint) {
    if (state.contains(hint)) return;
    _save({...state, hint});
  }

  /// Fa ricomparire tutti i suggerimenti.
  void reset() => _save(const {});

  void _save(Set<String> hints) {
    state = hints;
    ref
        .read(sharedPreferencesProvider)
        .setStringList(kDismissedHintsKey, hints.toList()..sort());
  }
}

final dismissedHintsProvider =
    NotifierProvider<DismissedHintsNotifier, Set<String>>(
      DismissedHintsNotifier.new,
    );
