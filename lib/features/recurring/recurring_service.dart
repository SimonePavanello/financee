import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/recurring_expenses.dart';
import '../../providers.dart';
import '../budgets/budget_alerts.dart' show budgetNotificationsSupported;

// -----------------------------------------------------------------------------
// Notifiche programmate
// -----------------------------------------------------------------------------

/// Le notifiche ci sono solo su Android e iOS.
bool get recurringRemindersSupported => budgetNotificationsSupported;

/// Programmazione delle notifiche, astratta per poterla sostituire nei test.
abstract interface class RecurringReminderScheduler {
  /// Chiede il permesso al sistema; `true` se concesso.
  Future<bool> requestPermission();

  Future<void> schedule(PlannedReminder reminder);

  Future<void> cancel(int id);
}

class LocalRecurringReminders implements RecurringReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher_monochrome'),
      // Il permesso si chiede solo quando l'utente sceglie un promemoria.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  @override
  Future<bool> requestPermission() async {
    if (!recurringRemindersSupported) return false;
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
  Future<void> schedule(PlannedReminder reminder) async {
    if (!recurringRemindersSupported) return;
    await _init();
    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      // L'istante giusto basta: l'ora locale è già in [reminder.when].
      scheduledDate: tz.TZDateTime.from(reminder.when, tz.UTC),
      // Un ritardo di qualche minuto va bene: niente permesso per le
      // sveglie esatte.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'recurring',
          'Spese ricorrenti',
          channelDescription:
              'Promemoria delle scadenze delle spese ricorrenti.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!recurringRemindersSupported) return;
    await _init();
    await _plugin.cancel(id: id);
  }
}

final recurringReminderSchedulerProvider = Provider<RecurringReminderScheduler>(
  (ref) => LocalRecurringReminders(),
);

/// Tiene le notifiche programmate allineate alle spese ricorrenti: a ogni
/// modifica (o registrazione) cancella quelle vecchie e programma le
/// prossime. Lo stato è il numero di notifiche programmate.
class RecurringRemindersSync extends Notifier<int> {
  static const _key = 'recurring_reminder_ids';

  Future<void> _last = Future.value();

  @override
  int build() {
    ref.listen(recurringExpensesProvider, (_, next) {
      final items = next.asData?.value;
      if (items == null) return;
      // Una sincronizzazione alla volta, nell'ordine.
      _last = _last.then((_) => _sync(items)).catchError((Object _) {});
    }, fireImmediately: true);
    return 0;
  }

  Future<void> _sync(List<RecurringExpenseItem> items) async {
    if (!ref.mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final scheduler = ref.read(recurringReminderSchedulerProvider);
    final planned = planReminders(items, DateTime.now());
    final previous = <int>[];
    try {
      final raw = prefs.getString(_key);
      if (raw != null) previous.addAll((jsonDecode(raw) as List).cast<int>());
    } catch (_) {}
    for (final id in previous) {
      await scheduler.cancel(id);
    }
    for (final r in planned) {
      await scheduler.schedule(r);
    }
    await prefs.setString(_key, jsonEncode([for (final r in planned) r.id]));
    if (ref.mounted) state = planned.length;
  }
}

final recurringRemindersSyncProvider =
    NotifierProvider<RecurringRemindersSync, int>(RecurringRemindersSync.new);

// -----------------------------------------------------------------------------
// Registrazione automatica
// -----------------------------------------------------------------------------

/// Registra le scadenze arrivate delle spese con la registrazione
/// automatica (all'avvio e quando l'app torna in primo piano) e lo dice con
/// un avviso.
Future<void> runRecurringAutoRecord(
  WidgetRef ref,
  ScaffoldMessengerState? messenger,
) async {
  final count = await recordDueRecurringExpenses(
    ref.read(databaseProvider),
    DateTime.now(),
  );
  if (count == 0 || messenger == null || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          count == 1
              ? 'Registrata 1 spesa ricorrente'
              : 'Registrate $count spese ricorrenti',
        ),
      ),
    );
}
