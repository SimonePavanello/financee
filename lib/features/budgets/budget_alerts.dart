import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/formatters.dart';
import '../../domain/budgets.dart';
import '../../providers.dart';

/// Testo di un avviso, senza importi (le notifiche si vedono anche a
/// telefono bloccato).
String budgetAlertMessage(BudgetStatus s) {
  final percent = '${(s.ratio * 100).round()}%';
  final month = formatMonthName(s.month);
  return s.level == BudgetLevel.over
      ? '${s.category.name}: hai superato il budget di $month ($percent).'
      : '${s.category.name}: hai usato il $percent del budget di $month.';
}

// -----------------------------------------------------------------------------
// Livelli già segnalati
// -----------------------------------------------------------------------------

/// Ricorda, mese per mese, il livello di ogni budget già segnalato, così
/// ogni soglia si segnala una volta sola (anche dopo aver riaperto l'app).
class BudgetAlertTracker {
  BudgetAlertTracker(this._prefs);

  static const _prefix = 'budget_alerts_';

  final SharedPreferences _prefs;

  static String _key(DateTime month) =>
      '$_prefix${month.year}-${month.month.toString().padLeft(2, '0')}';

  /// Registra i livelli attuali e restituisce i budget saliti di livello
  /// (da ok ad avviso, o a superato) rispetto all'ultima volta. Se un budget
  /// scende (es. lo si alza o si elimina un movimento) lo ricorda, così una
  /// nuova salita viene segnalata di nuovo.
  List<BudgetStatus> update(List<BudgetStatus> statuses, DateTime month) {
    final key = _key(month);
    final saved = <String, int>{};
    try {
      final raw = _prefs.getString(key);
      if (raw != null) {
        saved.addAll((jsonDecode(raw) as Map).cast<String, int>());
      }
    } catch (_) {}

    final rises = <BudgetStatus>[];
    final now = <String, int>{};
    for (final s in statuses) {
      final id = '${s.category.id}';
      final level = s.level.index;
      if (level > (saved[id] ?? BudgetLevel.ok.index)) rises.add(s);
      now[id] = level;
    }
    _prefs.setString(key, jsonEncode(now));
    // I mesi passati non servono più.
    for (final k in _prefs.getKeys().toList()) {
      if (k.startsWith(_prefix) && k != key) _prefs.remove(k);
    }
    return rises;
  }
}

final budgetAlertTrackerProvider = Provider<BudgetAlertTracker>(
  (ref) => BudgetAlertTracker(ref.watch(sharedPreferencesProvider)),
);

// -----------------------------------------------------------------------------
// Notifiche locali
// -----------------------------------------------------------------------------

/// Le notifiche dei budget ci sono solo su Android e iOS.
bool get budgetNotificationsSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Invio delle notifiche, astratto per poterlo sostituire nei test.
abstract interface class BudgetNotifications {
  /// Chiede il permesso al sistema; `true` se concesso.
  Future<bool> requestPermission();

  Future<void> show(int id, String title, String body);
}

class LocalBudgetNotifications implements BudgetNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher_monochrome'),
      // Il permesso si chiede solo quando l'utente attiva le notifiche.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  @override
  Future<bool> requestPermission() async {
    if (!budgetNotificationsSupported) return false;
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> show(int id, String title, String body) async {
    if (!budgetNotificationsSupported) return;
    await _init();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget',
          'Budget',
          channelDescription:
              'Avvisi quando una categoria si avvicina al budget o lo supera.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}

final budgetNotificationsProvider = Provider<BudgetNotifications>(
  (ref) => LocalBudgetNotifications(),
);

/// Impostazione: notifiche dei budget attive (spente finché l'utente non le
/// attiva e concede il permesso).
class BudgetNotificationsEnabledNotifier extends Notifier<bool> {
  static const key = 'budget_notifications';

  @override
  bool build() =>
      budgetNotificationsSupported &&
      (ref.watch(sharedPreferencesProvider).getBool(key) ?? false);

  /// Attiva le notifiche chiedendo il permesso. Restituisce `false` se il
  /// permesso è stato negato (e le notifiche restano spente).
  Future<bool> enable() async {
    final granted = await ref
        .read(budgetNotificationsProvider)
        .requestPermission();
    if (!ref.mounted) return granted;
    _save(granted);
    return granted;
  }

  void disable() => _save(false);

  void _save(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setBool(key, value);
  }
}

final budgetNotificationsEnabledProvider =
    NotifierProvider<BudgetNotificationsEnabledNotifier, bool>(
      BudgetNotificationsEnabledNotifier.new,
    );

/// Manda una notifica per ogni budget salito di livello, se attive.
Future<void> notifyBudgetRises(Ref ref, List<BudgetStatus> rises) async {
  if (rises.isEmpty || !ref.read(budgetNotificationsEnabledProvider)) return;
  final notifications = ref.read(budgetNotificationsProvider);
  for (final s in rises) {
    await notifications.show(
      s.category.id * 100 + s.month.month,
      s.level == BudgetLevel.over ? 'Budget superato' : 'Budget quasi finito',
      budgetAlertMessage(s),
    );
  }
}

// -----------------------------------------------------------------------------
// Osservatore
// -----------------------------------------------------------------------------

/// Segue i budget del mese in corso: quando uno sale di livello (per un
/// movimento salvato dal modulo, dall'assistente o in qualsiasi altro modo)
/// manda le notifiche e pubblica l'elenco, che la Home mostra in un banner.
class BudgetRisesNotifier extends Notifier<List<BudgetStatus>> {
  @override
  List<BudgetStatus> build() {
    ref.listen(currentBudgetStatusesProvider, (_, next) {
      final statuses = next.asData?.value;
      if (statuses == null) return;
      final now = DateTime.now();
      final rises = ref
          .read(budgetAlertTrackerProvider)
          .update(statuses, DateTime(now.year, now.month));
      if (rises.isEmpty) return;
      // Fuori da build: lo stato non si può cambiare mentre si costruisce.
      Future.microtask(() {
        if (!ref.mounted) return;
        state = rises;
        notifyBudgetRises(ref, rises);
      });
    }, fireImmediately: true);
    return const [];
  }
}

final budgetRisesProvider =
    NotifierProvider<BudgetRisesNotifier, List<BudgetStatus>>(
      BudgetRisesNotifier.new,
    );
