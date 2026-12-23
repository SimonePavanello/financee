import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/utils/currency.dart';
import 'core/utils/period.dart';
import 'core/utils/streams.dart';
import 'data/app_database.dart';
import 'data/backup/backup.dart' show AutoBackupFrequency;
import 'data/connection.dart';
import 'data/models.dart';
import 'domain/analytics.dart';
import 'domain/budgets.dart';
import 'domain/debts.dart';
import 'domain/forecast.dart';
import 'domain/meal_vouchers.dart';
import 'domain/recurring_expenses.dart';
import 'domain/salary.dart';
import 'domain/savings_goals.dart';
import 'l10n/l10n.dart';

// -----------------------------------------------------------------------------
// Infrastruttura
// -----------------------------------------------------------------------------

/// Nome del database da aprire (vedi [prepareAppDatabase], in `main()`).
final databaseNameProvider = Provider<String>((ref) => kDatabaseName);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(
    openAppDatabaseConnection(ref.watch(databaseNameProvider)),
  );
  ref.onDispose(db.close);
  return db;
});

/// Sovrascritto in `main()` con l'istanza già caricata.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences non inizializzate'),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  void set(ThemeMode mode) {
    state = mode;
    ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

// -----------------------------------------------------------------------------
// Valuta
// -----------------------------------------------------------------------------

const _currencyKey = 'currency_code';

/// Valuta scelta dall'utente (al primo avvio o nelle impostazioni).
/// Finché non l'ha scelta vale l'euro e [currencyChosenProvider] è `false`.
class CurrencyNotifier extends Notifier<AppCurrency> {
  @override
  AppCurrency build() =>
      currencyByCode(
        ref.watch(sharedPreferencesProvider).getString(_currencyKey),
      ) ??
      kDefaultCurrency;

  void set(AppCurrency currency) {
    ref.read(sharedPreferencesProvider).setString(_currencyKey, currency.code);
    state = currency;
    ref.invalidate(currencyChosenProvider);
  }
}

final currencyProvider =
    NotifierProvider<CurrencyNotifier, AppCurrency>(CurrencyNotifier.new);

/// `false` finché l'utente non ha scelto la valuta: l'app mostra il primo
/// setup al posto della home.
final currencyChosenProvider = Provider<bool>(
  (ref) => currencyByCode(
        ref.watch(sharedPreferencesProvider).getString(_currencyKey),
      ) !=
      null,
);

// -----------------------------------------------------------------------------
// Lingua
// -----------------------------------------------------------------------------

const _languageKey = 'language';

/// Lingua scelta nelle impostazioni (`null` = quella del dispositivo).
class LanguageChoiceNotifier extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => AppLanguage.fromCode(
    ref.watch(sharedPreferencesProvider).getString(_languageKey),
  );

  void set(AppLanguage? language) {
    final prefs = ref.read(sharedPreferencesProvider);
    if (language == null) {
      prefs.remove(_languageKey);
    } else {
      prefs.setString(_languageKey, language.name);
    }
    state = language;
  }
}

final languageChoiceProvider =
    NotifierProvider<LanguageChoiceNotifier, AppLanguage?>(
      LanguageChoiceNotifier.new,
    );

/// Lingua del dispositivo, aggiornata se cambia mentre l'app è aperta.
final deviceLocaleProvider = Provider<Locale>(
  (ref) => WidgetsBinding.instance.platformDispatcher.locale,
);

/// Lingua in uso: quella scelta o, se non c'è, quella del dispositivo.
final appLanguageProvider = Provider<AppLanguage>(
  (ref) =>
      ref.watch(languageChoiceProvider) ??
      AppLanguage.forDevice(ref.watch(deviceLocaleProvider)),
);

const _dataLanguageKey = 'data_language';

/// Tiene i nomi predefiniti di categorie e conti ("Spesa", "Conto
/// principale"…) nella lingua dell'app: quando la lingua cambia li traduce,
/// se l'utente non li ha rinominati. I dati creati prima del multilingua
/// sono in italiano.
final defaultNamesSyncProvider = FutureProvider<void>((ref) async {
  final language = ref.watch(appLanguageProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  final saved =
      AppLanguage.fromCode(prefs.getString(_dataLanguageKey)) ?? AppLanguage.it;
  if (saved != language) {
    await ref.read(databaseProvider).translateDefaultNames(saved, language);
  }
  await prefs.setString(_dataLanguageKey, language.name);
});

// -----------------------------------------------------------------------------
// Privacy: saldi nascosti
// -----------------------------------------------------------------------------

const _hideOnStartKey = 'hide_balances_on_start';

/// Impostazione salvata: all'apertura dell'app saldi e conti sono nascosti.
class HideBalancesOnStartNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(_hideOnStartKey) ?? true;

  void set(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setBool(_hideOnStartKey, value);
    // Applica subito la scelta anche alla sessione in corso.
    ref.read(balancesHiddenProvider.notifier).set(value);
  }
}

final hideBalancesOnStartProvider =
    NotifierProvider<HideBalancesOnStartNotifier, bool>(
  HideBalancesOnStartNotifier.new,
);

/// Stato della sessione: `true` se saldi e conti sono coperti da "••••".
/// Parte dall'impostazione salvata; l'icona a occhio lo inverte.
class BalancesHiddenNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_hideOnStartKey) ?? true;

  void toggle() => state = !state;
  void set(bool value) => state = value;
}

final balancesHiddenProvider =
    NotifierProvider<BalancesHiddenNotifier, bool>(BalancesHiddenNotifier.new);

// -----------------------------------------------------------------------------
// Backup
// -----------------------------------------------------------------------------

/// Data dell'ultimo backup esportato (o ripristinato), `null` se mai fatto.
class LastBackupNotifier extends Notifier<DateTime?> {
  static const _key = 'last_backup_at';

  @override
  DateTime? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return saved == null ? null : DateTime.tryParse(saved);
  }

  void set(DateTime date) {
    state = date;
    ref.read(sharedPreferencesProvider).setString(_key, date.toIso8601String());
  }
}

final lastBackupProvider =
    NotifierProvider<LastBackupNotifier, DateTime?>(LastBackupNotifier.new);

/// Fino a quando non mostrare il promemoria del backup in dashboard.
class BackupReminderSnoozeNotifier extends Notifier<DateTime?> {
  static const _key = 'backup_reminder_snoozed_until';

  @override
  DateTime? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return saved == null ? null : DateTime.tryParse(saved);
  }

  void snooze(Duration duration) {
    final until = DateTime.now().add(duration);
    state = until;
    ref.read(sharedPreferencesProvider).setString(_key, until.toIso8601String());
  }
}

final backupReminderSnoozeProvider =
    NotifierProvider<BackupReminderSnoozeNotifier, DateTime?>(
  BackupReminderSnoozeNotifier.new,
);

/// Impostazione salvata: backup automatico (senza chiedere nulla) ogni volta
/// che si apre l'app, se è passato il tempo scelto dall'ultimo backup.
class AutoBackupEnabledNotifier extends Notifier<bool> {
  static const _key = 'auto_backup_enabled';

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  void set(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setBool(_key, value);
  }
}

/// Impostazione salvata: includere gli allegati nei backup (predefinito sì;
/// senza, il file è molto più leggero).
class BackupAttachmentsNotifier extends Notifier<bool> {
  static const _key = 'backup_include_attachments';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  void set(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setBool(_key, value);
  }
}

final backupAttachmentsProvider =
    NotifierProvider<BackupAttachmentsNotifier, bool>(
  BackupAttachmentsNotifier.new,
);

/// Numero e dimensione totale degli allegati.
final attachmentsUsageProvider = StreamProvider<({int count, int bytes})>(
  (ref) => ref.watch(databaseProvider).watchAttachmentsUsage(),
);

/// Allegati di un movimento, senza il contenuto.
final transactionAttachmentsProvider = StreamProvider.autoDispose
    .family<List<AttachmentInfo>, int>(
  (ref, id) => ref.watch(databaseProvider).watchAttachments(id),
);

final autoBackupEnabledProvider =
    NotifierProvider<AutoBackupEnabledNotifier, bool>(
  AutoBackupEnabledNotifier.new,
);

/// Ogni quanto eseguire il backup automatico, se attivo.
class AutoBackupFrequencyNotifier extends Notifier<AutoBackupFrequency> {
  static const _key = 'auto_backup_frequency_days';

  @override
  AutoBackupFrequency build() => AutoBackupFrequency.fromDays(
        ref.watch(sharedPreferencesProvider).getInt(_key),
      );

  void set(AutoBackupFrequency value) {
    state = value;
    ref.read(sharedPreferencesProvider).setInt(_key, value.days);
  }
}

final autoBackupFrequencyProvider =
    NotifierProvider<AutoBackupFrequencyNotifier, AutoBackupFrequency>(
  AutoBackupFrequencyNotifier.new,
);

// -----------------------------------------------------------------------------
// Conti
// -----------------------------------------------------------------------------

final accountsProvider = StreamProvider<List<AccountEntity>>(
  (ref) => ref.watch(databaseProvider).watchAccounts(),
);

/// Saldo attuale di ogni conto (id -> centesimi).
final accountBalancesProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(databaseProvider).watchAccountBalances(),
);

/// Numero di movimenti e trasferimenti per conto.
final accountUsageProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(databaseProvider).watchAccountUsage(),
);

// -----------------------------------------------------------------------------
// Buoni pasto
// -----------------------------------------------------------------------------

/// Valore di un buono pasto in centesimi (impostazione, predefinito 8 €).
class MealVoucherValueNotifier extends Notifier<int> {
  static const _key = 'meal_voucher_value_cents';

  @override
  int build() =>
      ref.watch(sharedPreferencesProvider).getInt(_key) ??
      kDefaultMealVoucherValueCents;

  void set(int cents) {
    if (cents <= 0) return;
    state = cents;
    ref.read(sharedPreferencesProvider).setInt(_key, cents);
  }
}

final mealVoucherValueProvider =
    NotifierProvider<MealVoucherValueNotifier, int>(MealVoucherValueNotifier.new);

/// Il conto dei buoni pasto, se è stato attivato nelle impostazioni.
final mealVoucherAccountProvider = Provider<AccountEntity?>(
  (ref) => ref
      .watch(accountsProvider)
      .asData
      ?.value
      .where((a) => a.kind == AccountKind.mealVoucher)
      .firstOrNull,
);

// -----------------------------------------------------------------------------
// Obiettivi di risparmio
// -----------------------------------------------------------------------------

/// Obiettivi con il saldo del conto e il ritmo di risparmio: prima quelli
/// da raggiungere.
final savingsGoalsProvider = StreamProvider<List<GoalSummary>>((ref) {
  final db = ref.watch(databaseProvider);
  return combineLatestAll([
    db.watchSavingsGoals(),
    db.watchAccounts(),
    db.watchGoalAccountDeltas(),
  ]).map(
    (v) => GoalSummary.combine(
      goals: v[0] as List<SavingsGoalEntity>,
      accounts: v[1] as List<AccountEntity>,
      deltas: v[2] as Map<int, List<BalanceDelta>>,
      today: DateTime.now(),
    ),
  );
});

// -----------------------------------------------------------------------------
// Debiti
// -----------------------------------------------------------------------------

/// Debiti con quanto è stato restituito: prima quelli da estinguere.
final debtsProvider = StreamProvider<List<DebtSummary>>((ref) {
  final db = ref.watch(databaseProvider);
  return combineLatest2(
    db.watchDebts(),
    db.watchDebtPayments(),
    DebtSummary.combine,
  );
});

/// Tutti i pagamenti collegati a un debito, dal più recente.
final debtMovementsProvider = StreamProvider.autoDispose
    .family<List<TransactionWithCategory>, int>(
  (ref, debtId) => ref.watch(databaseProvider).watchDebtTransactions(debtId),
);

// -----------------------------------------------------------------------------
// Spese ricorrenti
// -----------------------------------------------------------------------------

/// Spese ricorrenti con categoria, conto e spese già generate, dalla
/// prossima scadenza.
final recurringExpensesProvider = StreamProvider<List<RecurringExpenseItem>>(
  (ref) => watchRecurringItems(ref.watch(databaseProvider)),
);

/// Le spese ricorrenti pronte da mostrare, aggiornate a ogni modifica.
Stream<List<RecurringExpenseItem>> watchRecurringItems(AppDatabase db) =>
    combineLatestAll([
      db.watchRecurringExpenses(),
      db.watchCategories(),
      db.watchAccounts(),
      db.watchRecurringTransactionAmounts(),
      db.watchDebts(),
      db.watchDebtPayments(),
    ]).map(
      (v) => RecurringExpenseItem.combine(
        expenses: v[0] as List<RecurringExpenseEntity>,
        categories: v[1] as List<CategoryEntity>,
        accounts: v[2] as List<AccountEntity>,
        recordedAmounts: v[3] as Map<int, Map<DateTime, int>>,
        debts: DebtSummary.combine(
          v[4] as List<DebtEntity>,
          v[5] as Map<int, DebtPayments>,
        ),
        today: DateTime.now(),
      ),
    );

/// Spese fisse del mese in corso rispetto alle entrate.
final fixedExpensesMonthProvider =
    StreamProvider.autoDispose<FixedExpensesMonth>((ref) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return combineLatestAll([
    watchRecurringItems(db),
    db.watchTransactionsBetween(
      DateTime(
        today.year,
        today.month - FixedExpensesMonth.kIncomeHistoryMonths,
      ),
      DateTime(today.year, today.month + 1),
    ),
  ]).map(
    (v) => FixedExpensesMonth.compute(
      items: v[0] as List<RecurringExpenseItem>,
      transactions: v[1] as List<TransactionWithCategory>,
      today: today,
    ),
  );
});

// -----------------------------------------------------------------------------
// Retribuzione (RAL e RAT)
// -----------------------------------------------------------------------------

/// Profili contrattuali con le loro voci, dal più recente.
final salaryHistoryProvider = StreamProvider<List<SalarySummary>>((ref) {
  final db = ref.watch(databaseProvider);
  return combineLatest2(
    db.watchSalaryProfiles(),
    db.watchSalaryItems(),
    SalarySummary.combine,
  );
});

/// Stipendi registrati negli ultimi 12 mesi, per il confronto con il netto
/// stimato.
final receivedSalaryProvider =
    StreamProvider.autoDispose<List<ReceivedSalaryMonth>>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref
      .watch(databaseProvider)
      .watchTransactionsBetween(
        DateTime(now.year, now.month - 11),
        DateTime(now.year, now.month + 1),
      )
      .map((t) => receivedSalaryByMonth(t, today));
});

// -----------------------------------------------------------------------------
// Previsione del saldo
// -----------------------------------------------------------------------------

/// Previsione del saldo dei conti nei prossimi [kForecastMonths] mesi.
final forecastProvider = StreamProvider.autoDispose<BalanceForecast>((ref) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final from = DateTime(today.year, today.month - kForecastPastMonths);
  final far = DateTime(today.year + 100);
  return combineLatestAll([
    db.watchAccounts(),
    db.watchAccountBalances(before: today.add(const Duration(days: 1))),
    db.watchTransactionsBetween(from, far),
    db.watchTransfersBetween(from, far),
    watchRecurringItems(db),
  ]).map(
    (v) => BalanceForecast.compute(
      today: today,
      accounts: v[0] as List<AccountEntity>,
      balances: v[1] as Map<int, int>,
      transactions: v[2] as List<TransactionWithCategory>,
      transfers: v[3] as List<TransferWithAccounts>,
      recurring: v[4] as List<RecurringExpenseItem>,
    ),
  );
});

/// Conto su cui è filtrata la lista movimenti (`null` = tutti).
class AccountFilterNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? accountId) => state = accountId;
}

final accountFilterProvider =
    NotifierProvider<AccountFilterNotifier, int?>(AccountFilterNotifier.new);

// -----------------------------------------------------------------------------
// Categorie
// -----------------------------------------------------------------------------

final categoriesProvider = StreamProvider<List<CategoryEntity>>(
  (ref) => ref.watch(databaseProvider).watchCategories(),
);

final categoryUsageProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(databaseProvider).watchCategoryUsage(),
);

// -----------------------------------------------------------------------------
// Etichette
// -----------------------------------------------------------------------------

final tagsProvider = StreamProvider<List<TagEntity>>(
  (ref) => ref.watch(databaseProvider).watchTags(),
);

final tagUsageProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(databaseProvider).watchTagUsage(),
);

// -----------------------------------------------------------------------------
// Budget
// -----------------------------------------------------------------------------

/// Percentuale del budget oltre cui avvisare (impostazione, predefinito 80).
class BudgetWarningPercentNotifier extends Notifier<int> {
  static const key = 'budget_warning_percent';

  @override
  int build() {
    final saved = ref.watch(sharedPreferencesProvider).getInt(key);
    return saved != null && saved > 0 && saved < 100
        ? saved
        : kDefaultBudgetWarningPercent;
  }

  void set(int percent) {
    if (percent <= 0 || percent >= 100) return;
    state = percent;
    ref.read(sharedPreferencesProvider).setInt(key, percent);
  }
}

final budgetWarningPercentProvider =
    NotifierProvider<BudgetWarningPercentNotifier, int>(
  BudgetWarningPercentNotifier.new,
);

/// Stato dei budget nel mese indicato (primo giorno del mese), dal più
/// vicino al limite.
final budgetStatusesProvider = StreamProvider.autoDispose
    .family<List<BudgetStatus>, DateTime>((ref, month) {
  final db = ref.watch(databaseProvider);
  final warning = ref.watch(budgetWarningPercentProvider);
  final start = DateTime(month.year, month.month);
  return combineLatestAll([
    db.watchBudgets(),
    db.watchCategories(),
    db.watchTransactionsBetween(start, DateTime(start.year, start.month + 1)),
    watchRecurringItems(db),
  ]).map(
    (v) => BudgetStatus.compute(
      budgets: v[0] as List<BudgetEntity>,
      categories: v[1] as List<CategoryEntity>,
      transactions: v[2] as List<TransactionWithCategory>,
      month: start,
      today: DateTime.now(),
      warningPercent: warning,
      recurring: v[3] as List<RecurringExpenseItem>,
    ),
  );
});

/// Quanti budget del mese in corso sono oltre la soglia (o superati).
final budgetAlertCountProvider = Provider.autoDispose<int>(
  (ref) =>
      (ref.watch(currentBudgetStatusesProvider).asData?.value ??
              const <BudgetStatus>[])
          .where((s) => s.level != BudgetLevel.ok)
          .length,
);

/// Budget del mese in corso.
final currentBudgetStatusesProvider =
    Provider.autoDispose<AsyncValue<List<BudgetStatus>>>((ref) {
  final now = DateTime.now();
  return ref.watch(budgetStatusesProvider(DateTime(now.year, now.month)));
});

// -----------------------------------------------------------------------------
// Mese selezionato (condiviso da Dashboard e Movimenti)
// -----------------------------------------------------------------------------

class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
  void reset() => state = build();
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, DateTime>(SelectedMonthNotifier.new);

final transactionCountProvider = StreamProvider<int>(
  (ref) => ref.watch(databaseProvider).watchTransactionCount(),
);

/// Movimenti e trasferimenti del mese selezionato.
final monthMovementsProvider =
    StreamProvider.autoDispose<List<Movement>>((ref) {
  final period = Period.month(ref.watch(selectedMonthProvider));
  return ref
      .watch(databaseProvider)
      .watchMovementsBetween(period.start, period.end);
});

/// Movimenti e trasferimenti in un intervallo qualsiasi [start, end), per la
/// pagina Movimenti aperta con un filtro (es. dall'assistente).
final rangeMovementsProvider = StreamProvider.autoDispose
    .family<List<Movement>, (DateTime, DateTime)>(
  (ref, range) =>
      ref.watch(databaseProvider).watchMovementsBetween(range.$1, range.$2),
);

final dashboardProvider = StreamProvider.autoDispose<DashboardData>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final db = ref.watch(databaseProvider);
  final current = Period.month(month);
  return combineLatest2(
    db.watchTransactionsBetween(
      DateTime(month.year, month.month - 5),
      current.end,
    ),
    db.watchTransfersBetween(current.start, current.end),
    (all, transfers) =>
        DashboardData.compute(month, all, transfers: transfers),
  );
});

// -----------------------------------------------------------------------------
// Report
// -----------------------------------------------------------------------------

class ReportPeriodNotifier extends Notifier<Period> {
  @override
  Period build() => Period.month(DateTime.now());

  void setKind(PeriodKind kind) {
    final now = DateTime.now();
    state = switch (kind) {
      PeriodKind.month => Period.month(
          state.kind == PeriodKind.year && state.start.year == now.year
              ? now
              : state.start,
        ),
      PeriodKind.year => Period.year(state.start.year),
      PeriodKind.custom => Period.custom(state.start, state.lastDay),
    };
  }

  void previous() => state = state.previous();
  void next() => state = state.next();
  void setCustom(DateTime from, DateTime to) =>
      state = Period.custom(from, to);
}

final reportPeriodProvider =
    NotifierProvider<ReportPeriodNotifier, Period>(ReportPeriodNotifier.new);

final reportDataProvider = StreamProvider.autoDispose<ReportData>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final db = ref.watch(databaseProvider);
  return combineLatestAll([
    db.watchTransactionsBetween(period.start, period.end),
    db.watchTransfersBetween(period.start, period.end),
    db.watchAccounts(),
    db.watchAccountBalances(before: period.start),
  ]).map(
    (v) => ReportData.compute(
      period,
      v[0] as List<TransactionWithCategory>,
      transfers: v[1] as List<TransferWithAccounts>,
      accounts: v[2] as List<AccountEntity>,
      startBalances: v[3] as Map<int, int>,
    ),
  );
});
