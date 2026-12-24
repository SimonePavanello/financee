import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'Financee'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In it, this message translates to:
  /// **'Ieri'**
  String get yesterday;

  /// No description provided for @fileSizeBytes.
  ///
  /// In it, this message translates to:
  /// **'{count} byte'**
  String fileSizeBytes(Object count);

  /// No description provided for @previous.
  ///
  /// In it, this message translates to:
  /// **'Precedente'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In it, this message translates to:
  /// **'Successivo'**
  String get next;

  /// No description provided for @somethingWentWrong.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto'**
  String get somethingWentWrong;

  /// No description provided for @showBalances.
  ///
  /// In it, this message translates to:
  /// **'Mostra saldi'**
  String get showBalances;

  /// No description provided for @hideBalances.
  ///
  /// In it, this message translates to:
  /// **'Nascondi saldi'**
  String get hideBalances;

  /// No description provided for @inVouchers.
  ///
  /// In it, this message translates to:
  /// **'{amount} in buoni'**
  String inVouchers(Object amount);

  /// No description provided for @inVouchersOf.
  ///
  /// In it, this message translates to:
  /// **'in buoni, su {amount}'**
  String inVouchersOf(Object amount);

  /// No description provided for @plusInVouchers.
  ///
  /// In it, this message translates to:
  /// **'+ {amount} in buoni'**
  String plusInVouchers(Object amount);

  /// No description provided for @income.
  ///
  /// In it, this message translates to:
  /// **'Entrata'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In it, this message translates to:
  /// **'Uscita'**
  String get expense;

  /// No description provided for @debtLabel.
  ///
  /// In it, this message translates to:
  /// **'Debito: {name}'**
  String debtLabel(Object name);

  /// No description provided for @paidPartlyWithVouchers.
  ///
  /// In it, this message translates to:
  /// **'Pagato in parte con i buoni pasto'**
  String get paidPartlyWithVouchers;

  /// No description provided for @debtPayment.
  ///
  /// In it, this message translates to:
  /// **'Pagamento di un debito'**
  String get debtPayment;

  /// No description provided for @oneAttachment.
  ///
  /// In it, this message translates to:
  /// **'Un allegato'**
  String get oneAttachment;

  /// No description provided for @attachmentsCount.
  ///
  /// In it, this message translates to:
  /// **'{count} allegati'**
  String attachmentsCount(Object count);

  /// No description provided for @tabHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabMovements.
  ///
  /// In it, this message translates to:
  /// **'Movimenti'**
  String get tabMovements;

  /// No description provided for @tabAccounts.
  ///
  /// In it, this message translates to:
  /// **'Conti'**
  String get tabAccounts;

  /// No description provided for @tabReports.
  ///
  /// In it, this message translates to:
  /// **'Report'**
  String get tabReports;

  /// No description provided for @tabRecurring.
  ///
  /// In it, this message translates to:
  /// **'Ricorrenti'**
  String get tabRecurring;

  /// No description provided for @addFabSemantics.
  ///
  /// In it, this message translates to:
  /// **'Nuovo movimento. Tieni premuto e scorri verso l\'alto per l\'assistente.'**
  String get addFabSemantics;

  /// No description provided for @openAssistant.
  ///
  /// In it, this message translates to:
  /// **'Apri l\'assistente'**
  String get openAssistant;

  /// No description provided for @releaseToTalk.
  ///
  /// In it, this message translates to:
  /// **'Lascia per parlare'**
  String get releaseToTalk;

  /// No description provided for @swipeUpForAssistant.
  ///
  /// In it, this message translates to:
  /// **'Scorri su per l\'assistente'**
  String get swipeUpForAssistant;

  /// No description provided for @review.
  ///
  /// In it, this message translates to:
  /// **'Rivedi'**
  String get review;

  /// No description provided for @transactionSaved.
  ///
  /// In it, this message translates to:
  /// **'Movimento salvato'**
  String get transactionSaved;

  /// No description provided for @budgetsReachedThreshold.
  ///
  /// In it, this message translates to:
  /// **'{count} budget hanno raggiunto la soglia: {names}.'**
  String budgetsReachedThreshold(Object count, Object names);

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @viewBudgets.
  ///
  /// In it, this message translates to:
  /// **'Vedi budget'**
  String get viewBudgets;

  /// No description provided for @newTransaction.
  ///
  /// In it, this message translates to:
  /// **'Nuovo movimento'**
  String get newTransaction;

  /// No description provided for @goodNight.
  ///
  /// In it, this message translates to:
  /// **'Buonanotte'**
  String get goodNight;

  /// No description provided for @goodMorning.
  ///
  /// In it, this message translates to:
  /// **'Buongiorno'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In it, this message translates to:
  /// **'Buon pomeriggio'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In it, this message translates to:
  /// **'Buonasera'**
  String get goodEvening;

  /// No description provided for @yourOverview.
  ///
  /// In it, this message translates to:
  /// **'La tua panoramica'**
  String get yourOverview;

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @assistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente'**
  String get assistant;

  /// No description provided for @sampleTransactionsAdded.
  ///
  /// In it, this message translates to:
  /// **'Aggiunti {count} movimenti di esempio'**
  String sampleTransactionsAdded(Object count);

  /// No description provided for @welcome.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto!'**
  String get welcome;

  /// No description provided for @welcomeMessage.
  ///
  /// In it, this message translates to:
  /// **'Registra il tuo primo movimento oppure esplora l\'app con sei mesi di dati di esempio.'**
  String get welcomeMessage;

  /// No description provided for @addTransaction.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi movimento'**
  String get addTransaction;

  /// No description provided for @sampleData.
  ///
  /// In it, this message translates to:
  /// **'Dati di esempio'**
  String get sampleData;

  /// No description provided for @balanceOfMonth.
  ///
  /// In it, this message translates to:
  /// **'Saldo di {month}'**
  String balanceOfMonth(Object month);

  /// No description provided for @savingsRate.
  ///
  /// In it, this message translates to:
  /// **'Risparmio {percent}'**
  String savingsRate(Object percent);

  /// No description provided for @expensesSameAs.
  ///
  /// In it, this message translates to:
  /// **'Spese uguali a {month}'**
  String expensesSameAs(Object month);

  /// No description provided for @expensesChangeVs.
  ///
  /// In it, this message translates to:
  /// **'Spese {change} rispetto a {month}'**
  String expensesChangeVs(Object change, Object month);

  /// No description provided for @incomePlural.
  ///
  /// In it, this message translates to:
  /// **'Entrate'**
  String get incomePlural;

  /// No description provided for @expensesPlural.
  ///
  /// In it, this message translates to:
  /// **'Uscite'**
  String get expensesPlural;

  /// No description provided for @dailyAverage.
  ///
  /// In it, this message translates to:
  /// **'Media giornaliera'**
  String get dailyAverage;

  /// No description provided for @overDays.
  ///
  /// In it, this message translates to:
  /// **'su {days}'**
  String overDays(Object days);

  /// No description provided for @dayOne.
  ///
  /// In it, this message translates to:
  /// **'giorno'**
  String get dayOne;

  /// No description provided for @dayMany.
  ///
  /// In it, this message translates to:
  /// **'giorni'**
  String get dayMany;

  /// No description provided for @incomeOne.
  ///
  /// In it, this message translates to:
  /// **'entrata'**
  String get incomeOne;

  /// No description provided for @incomeMany.
  ///
  /// In it, this message translates to:
  /// **'entrate'**
  String get incomeMany;

  /// No description provided for @expenseOne.
  ///
  /// In it, this message translates to:
  /// **'uscita'**
  String get expenseOne;

  /// No description provided for @expenseMany.
  ///
  /// In it, this message translates to:
  /// **'uscite'**
  String get expenseMany;

  /// No description provided for @biggestExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa più alta'**
  String get biggestExpense;

  /// No description provided for @noExpenses.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa'**
  String get noExpenses;

  /// No description provided for @topCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria top'**
  String get topCategory;

  /// No description provided for @shareOfExpenses.
  ///
  /// In it, this message translates to:
  /// **'{percent} delle uscite'**
  String shareOfExpenses(Object percent);

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa registrata in questo mese.'**
  String get noExpensesThisMonth;

  /// No description provided for @noIncomeThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata registrata in questo mese.'**
  String get noIncomeThisMonth;

  /// No description provided for @whereYourMoneyGoes.
  ///
  /// In it, this message translates to:
  /// **'Dove vanno i tuoi soldi'**
  String get whereYourMoneyGoes;

  /// No description provided for @byCategory.
  ///
  /// In it, this message translates to:
  /// **'Ripartizione per categoria'**
  String get byCategory;

  /// No description provided for @trend.
  ///
  /// In it, this message translates to:
  /// **'Andamento'**
  String get trend;

  /// No description provided for @last6Months.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 6 mesi'**
  String get last6Months;

  /// No description provided for @avgIncomePerMonth.
  ///
  /// In it, this message translates to:
  /// **'Media entrate / mese'**
  String get avgIncomePerMonth;

  /// No description provided for @avgExpensesPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Media uscite / mese'**
  String get avgExpensesPerMonth;

  /// No description provided for @chartWillFill.
  ///
  /// In it, this message translates to:
  /// **'Il grafico si riempirà man mano che registri movimenti.'**
  String get chartWillFill;

  /// No description provided for @latestTransactions.
  ///
  /// In it, this message translates to:
  /// **'Ultimi movimenti'**
  String get latestTransactions;

  /// No description provided for @viewAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutti'**
  String get viewAll;

  /// No description provided for @noTransactionsThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento in questo mese.'**
  String get noTransactionsThisMonth;

  /// No description provided for @yourAccounts.
  ///
  /// In it, this message translates to:
  /// **'I tuoi conti'**
  String get yourAccounts;

  /// No description provided for @netWorth.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio {amount}'**
  String netWorth(Object amount);

  /// No description provided for @manage.
  ///
  /// In it, this message translates to:
  /// **'Gestisci'**
  String get manage;

  /// No description provided for @andMoreAccounts.
  ///
  /// In it, this message translates to:
  /// **'e {accounts}'**
  String andMoreAccounts(Object accounts);

  /// No description provided for @otherAccountOne.
  ///
  /// In it, this message translates to:
  /// **'altro conto'**
  String get otherAccountOne;

  /// No description provided for @otherAccountMany.
  ///
  /// In it, this message translates to:
  /// **'altri conti'**
  String get otherAccountMany;

  /// No description provided for @itemDeleted.
  ///
  /// In it, this message translates to:
  /// **'\"{name}\" eliminato'**
  String itemDeleted(Object name);

  /// No description provided for @undo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get undo;

  /// No description provided for @searchHintNoTags.
  ///
  /// In it, this message translates to:
  /// **'Cerca per descrizione, categoria, conto o debito'**
  String get searchHintNoTags;

  /// No description provided for @searchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca per descrizione, categoria, conto, etichetta…'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In it, this message translates to:
  /// **'Cancella ricerca'**
  String get clearSearch;

  /// No description provided for @all.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get all;

  /// No description provided for @transfers.
  ///
  /// In it, this message translates to:
  /// **'Trasferimenti'**
  String get transfers;

  /// No description provided for @allAccounts.
  ///
  /// In it, this message translates to:
  /// **'Tutti i conti'**
  String get allAccounts;

  /// No description provided for @allTags.
  ///
  /// In it, this message translates to:
  /// **'Tutte le etichette'**
  String get allTags;

  /// No description provided for @expensesTotal.
  ///
  /// In it, this message translates to:
  /// **'Uscite {amount}'**
  String expensesTotal(Object amount);

  /// No description provided for @incomeTotal.
  ///
  /// In it, this message translates to:
  /// **'Entrate {amount}'**
  String incomeTotal(Object amount);

  /// No description provided for @totalAmount.
  ///
  /// In it, this message translates to:
  /// **'Totale {amount}'**
  String totalAmount(Object amount);

  /// No description provided for @transactionOne.
  ///
  /// In it, this message translates to:
  /// **'movimento'**
  String get transactionOne;

  /// No description provided for @transactionMany.
  ///
  /// In it, this message translates to:
  /// **'movimenti'**
  String get transactionMany;

  /// No description provided for @removeFilter.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi filtro'**
  String get removeFilter;

  /// No description provided for @noResults.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato'**
  String get noResults;

  /// No description provided for @noTransactions.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento'**
  String get noTransactions;

  /// No description provided for @tryChangingFilters.
  ///
  /// In it, this message translates to:
  /// **'Prova a cambiare i filtri, il conto o il testo di ricerca.'**
  String get tryChangingFilters;

  /// No description provided for @noTransactionsThisMonthTapPlus.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono movimenti in questo mese. Tocca + per aggiungerne uno.'**
  String get noTransactionsThisMonthTapPlus;

  /// No description provided for @accountLabel.
  ///
  /// In it, this message translates to:
  /// **'Conto: {name}'**
  String accountLabel(Object name);

  /// No description provided for @filteredItemOne.
  ///
  /// In it, this message translates to:
  /// **'voce filtrata'**
  String get filteredItemOne;

  /// No description provided for @filteredItemMany.
  ///
  /// In it, this message translates to:
  /// **'voci filtrate'**
  String get filteredItemMany;

  /// No description provided for @balance.
  ///
  /// In it, this message translates to:
  /// **'Saldo'**
  String get balance;

  /// No description provided for @change.
  ///
  /// In it, this message translates to:
  /// **'Variazione'**
  String get change;

  /// No description provided for @transactionDate.
  ///
  /// In it, this message translates to:
  /// **'Data del movimento'**
  String get transactionDate;

  /// No description provided for @takePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta una foto'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In it, this message translates to:
  /// **'Scegli dalla galleria'**
  String get chooseFromGallery;

  /// No description provided for @cannotOpenPhoto.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire la foto: {error}'**
  String cannotOpenPhoto(Object error);

  /// No description provided for @receiptNoTotal.
  ///
  /// In it, this message translates to:
  /// **'Non ho letto il totale: inseriscilo tu, il resto è compilato'**
  String get receiptNoTotal;

  /// No description provided for @receiptFilled.
  ///
  /// In it, this message translates to:
  /// **'Compilato dallo scontrino: controlla e salva'**
  String get receiptFilled;

  /// No description provided for @receiptReadFailed.
  ///
  /// In it, this message translates to:
  /// **'Lettura dello scontrino non riuscita: {error}'**
  String receiptReadFailed(Object error);

  /// No description provided for @vouchersExceedAmount.
  ///
  /// In it, this message translates to:
  /// **'I buoni ({amount}) superano l\'importo della spesa: i buoni non danno resto, togline qualcuno.'**
  String vouchersExceedAmount(Object amount);

  /// No description provided for @chooseFromAndToAccounts.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto di origine e quello di destinazione'**
  String get chooseFromAndToAccounts;

  /// No description provided for @accountsMustDiffer.
  ///
  /// In it, this message translates to:
  /// **'I due conti devono essere diversi'**
  String get accountsMustDiffer;

  /// No description provided for @enterAmountAboveZero.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo maggiore di zero'**
  String get enterAmountAboveZero;

  /// No description provided for @deleteTransferQ.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il trasferimento?'**
  String get deleteTransferQ;

  /// No description provided for @deleteTransactionQ.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il movimento?'**
  String get deleteTransactionQ;

  /// No description provided for @cannotBeUndone.
  ///
  /// In it, this message translates to:
  /// **'L\'operazione non può essere annullata.'**
  String get cannotBeUndone;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @debtPaidOffWithThis.
  ///
  /// In it, this message translates to:
  /// **'Con questo pagamento \"{name}\" è estinto'**
  String debtPaidOffWithThis(Object name);

  /// No description provided for @afterPaymentInstallmentsLeft.
  ///
  /// In it, this message translates to:
  /// **'Dopo questo pagamento: {installments}, restano {amount}'**
  String afterPaymentInstallmentsLeft(Object installments, Object amount);

  /// No description provided for @afterPaymentInstallments.
  ///
  /// In it, this message translates to:
  /// **'Dopo questo pagamento: {installments}'**
  String afterPaymentInstallments(Object installments);

  /// No description provided for @afterPaymentLeftOf.
  ///
  /// In it, this message translates to:
  /// **'Dopo questo pagamento restano {amount} su {total}'**
  String afterPaymentLeftOf(Object amount, Object total);

  /// No description provided for @afterPaymentLeft.
  ///
  /// In it, this message translates to:
  /// **'Dopo questo pagamento restano {amount}'**
  String afterPaymentLeft(Object amount);

  /// No description provided for @editTransfer.
  ///
  /// In it, this message translates to:
  /// **'Modifica trasferimento'**
  String get editTransfer;

  /// No description provided for @editTransaction.
  ///
  /// In it, this message translates to:
  /// **'Modifica movimento'**
  String get editTransaction;

  /// No description provided for @newTransfer.
  ///
  /// In it, this message translates to:
  /// **'Nuovo trasferimento'**
  String get newTransfer;

  /// No description provided for @account.
  ///
  /// In it, this message translates to:
  /// **'Conto'**
  String get account;

  /// No description provided for @chooseAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto'**
  String get chooseAccount;

  /// No description provided for @category.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get category;

  /// No description provided for @chooseCategory.
  ///
  /// In it, this message translates to:
  /// **'Scegli una categoria'**
  String get chooseCategory;

  /// No description provided for @newFeminine.
  ///
  /// In it, this message translates to:
  /// **'Nuova'**
  String get newFeminine;

  /// No description provided for @tags.
  ///
  /// In it, this message translates to:
  /// **'Etichette'**
  String get tags;

  /// No description provided for @attachments.
  ///
  /// In it, this message translates to:
  /// **'Allegati'**
  String get attachments;

  /// No description provided for @date.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @otherDate.
  ///
  /// In it, this message translates to:
  /// **'Altra data'**
  String get otherDate;

  /// No description provided for @description.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get description;

  /// No description provided for @hintIncome.
  ///
  /// In it, this message translates to:
  /// **'Es. Stipendio di novembre'**
  String get hintIncome;

  /// No description provided for @hintExpense.
  ///
  /// In it, this message translates to:
  /// **'Es. Spesa al supermercato'**
  String get hintExpense;

  /// No description provided for @hintTransfer.
  ///
  /// In it, this message translates to:
  /// **'Es. Accantonamento mensile'**
  String get hintTransfer;

  /// No description provided for @transferExplanation.
  ///
  /// In it, this message translates to:
  /// **'Un trasferimento sposta denaro tra i tuoi conti: non conta né come entrata né come spesa nei report.'**
  String get transferExplanation;

  /// No description provided for @saveTransfer.
  ///
  /// In it, this message translates to:
  /// **'Salva trasferimento'**
  String get saveTransfer;

  /// No description provided for @saveTransaction.
  ///
  /// In it, this message translates to:
  /// **'Salva movimento'**
  String get saveTransaction;

  /// No description provided for @saveChanges.
  ///
  /// In it, this message translates to:
  /// **'Salva modifiche'**
  String get saveChanges;

  /// No description provided for @needTwoAccounts.
  ///
  /// In it, this message translates to:
  /// **'Servono almeno due conti'**
  String get needTwoAccounts;

  /// No description provided for @needTwoAccountsMessage.
  ///
  /// In it, this message translates to:
  /// **'Per spostare denaro crea un altro conto, ad esempio \"Contanti\" o \"Risparmi\".'**
  String get needTwoAccountsMessage;

  /// No description provided for @createAccount.
  ///
  /// In it, this message translates to:
  /// **'Crea un conto'**
  String get createAccount;

  /// No description provided for @from.
  ///
  /// In it, this message translates to:
  /// **'Da'**
  String get from;

  /// No description provided for @swap.
  ///
  /// In it, this message translates to:
  /// **'Inverti'**
  String get swap;

  /// No description provided for @fromTo.
  ///
  /// In it, this message translates to:
  /// **'Da {from} a {to}'**
  String fromTo(Object from, Object to);

  /// No description provided for @amount.
  ///
  /// In it, this message translates to:
  /// **'Importo'**
  String get amount;

  /// No description provided for @expenseKind.
  ///
  /// In it, this message translates to:
  /// **'Spesa'**
  String get expenseKind;

  /// No description provided for @transfer.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento'**
  String get transfer;

  /// No description provided for @newAccount.
  ///
  /// In it, this message translates to:
  /// **'Nuovo conto'**
  String get newAccount;

  /// No description provided for @readingReceipt.
  ///
  /// In it, this message translates to:
  /// **'Leggo lo scontrino…'**
  String get readingReceipt;

  /// No description provided for @scanReceipt.
  ///
  /// In it, this message translates to:
  /// **'Scansiona scontrino'**
  String get scanReceipt;

  /// No description provided for @receiptSentToOpenAi.
  ///
  /// In it, this message translates to:
  /// **'La foto viene inviata a OpenAI per compilare la spesa; poi controlli e salvi tu.'**
  String get receiptSentToOpenAi;

  /// No description provided for @tapAccountToSeeTransactions.
  ///
  /// In it, this message translates to:
  /// **'Tocca un conto per vederne i movimenti'**
  String get tapAccountToSeeTransactions;

  /// No description provided for @totalNetWorth.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio totale'**
  String get totalNetWorth;

  /// No description provided for @sumOfBalances.
  ///
  /// In it, this message translates to:
  /// **'Somma dei saldi di {accounts}'**
  String sumOfBalances(Object accounts);

  /// No description provided for @accountOne.
  ///
  /// In it, this message translates to:
  /// **'conto'**
  String get accountOne;

  /// No description provided for @accountMany.
  ///
  /// In it, this message translates to:
  /// **'conti'**
  String get accountMany;

  /// No description provided for @createAnotherAccountToTransfer.
  ///
  /// In it, this message translates to:
  /// **'Crea un altro conto per trasferire'**
  String get createAnotherAccountToTransfer;

  /// No description provided for @transferAction.
  ///
  /// In it, this message translates to:
  /// **'Trasferisci'**
  String get transferAction;

  /// No description provided for @mealVouchersDetails.
  ///
  /// In it, this message translates to:
  /// **'Buoni pasto · {details}'**
  String mealVouchersDetails(Object details);

  /// No description provided for @goalReached.
  ///
  /// In it, this message translates to:
  /// **'{name}: raggiunto'**
  String goalReached(Object name);

  /// No description provided for @addReceivedVouchers.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi buoni ricevuti'**
  String get addReceivedVouchers;

  /// No description provided for @editAccount.
  ///
  /// In it, this message translates to:
  /// **'Modifica conto'**
  String get editAccount;

  /// No description provided for @giveAccountTitle.
  ///
  /// In it, this message translates to:
  /// **'Dai un titolo al conto'**
  String get giveAccountTitle;

  /// No description provided for @accountNameExists.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un conto con questo nome'**
  String get accountNameExists;

  /// No description provided for @invalidAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo non valido'**
  String get invalidAmount;

  /// No description provided for @preview.
  ///
  /// In it, this message translates to:
  /// **'Anteprima'**
  String get preview;

  /// No description provided for @currentBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale {amount}'**
  String currentBalance(Object amount);

  /// No description provided for @title.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get title;

  /// No description provided for @accountNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Conto corrente, Contanti, Carta di credito'**
  String get accountNameHint;

  /// No description provided for @initialBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo iniziale'**
  String get initialBalance;

  /// No description provided for @initialBalanceHelpNew.
  ///
  /// In it, this message translates to:
  /// **'Quanto c\'è oggi sul conto. Usa il segno meno per una carta di credito o un debito.'**
  String get initialBalanceHelpNew;

  /// No description provided for @initialBalanceHelp.
  ///
  /// In it, this message translates to:
  /// **'Il saldo del conto prima di tutti i movimenti registrati.'**
  String get initialBalanceHelp;

  /// No description provided for @color.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get color;

  /// No description provided for @icon.
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get icon;

  /// No description provided for @createAccountAction.
  ///
  /// In it, this message translates to:
  /// **'Crea conto'**
  String get createAccountAction;

  /// No description provided for @deleteAccount.
  ///
  /// In it, this message translates to:
  /// **'Elimina conto'**
  String get deleteAccount;

  /// No description provided for @cannotDelete.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare'**
  String get cannotDelete;

  /// No description provided for @needOneAccount.
  ///
  /// In it, this message translates to:
  /// **'Serve almeno un conto su cui registrare i movimenti. Puoi rinominare questo conto invece di eliminarlo.'**
  String get needOneAccount;

  /// No description provided for @gotIt.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get gotIt;

  /// No description provided for @deleteNamedQ.
  ///
  /// In it, this message translates to:
  /// **'Eliminare \"{name}\"?'**
  String deleteNamedQ(Object name);

  /// No description provided for @accountEmptyZero.
  ///
  /// In it, this message translates to:
  /// **'Il conto non ha movimenti e il saldo è zero.'**
  String get accountEmptyZero;

  /// No description provided for @theBalanceOf.
  ///
  /// In it, this message translates to:
  /// **'il saldo di {amount}'**
  String theBalanceOf(Object amount);

  /// No description provided for @mergeIntoAccount.
  ///
  /// In it, this message translates to:
  /// **'{what} verranno uniti al conto che scegli. Gli eventuali trasferimenti tra i due conti verranno eliminati perché diventerebbero interni.'**
  String mergeIntoAccount(Object what);

  /// No description provided for @andSeparator.
  ///
  /// In it, this message translates to:
  /// **' e '**
  String get andSeparator;

  /// No description provided for @mergeAndDelete.
  ///
  /// In it, this message translates to:
  /// **'Unisci ed elimina'**
  String get mergeAndDelete;

  /// No description provided for @budgetsAndCategories.
  ///
  /// In it, this message translates to:
  /// **'Budget e categorie'**
  String get budgetsAndCategories;

  /// No description provided for @newCategory.
  ///
  /// In it, this message translates to:
  /// **'Nuova categoria'**
  String get newCategory;

  /// No description provided for @expensesTab.
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get expensesTab;

  /// No description provided for @noCategories.
  ///
  /// In it, this message translates to:
  /// **'Nessuna categoria'**
  String get noCategories;

  /// No description provided for @createIncomeCategory.
  ///
  /// In it, this message translates to:
  /// **'Crea una categoria per classificare le tue entrate.'**
  String get createIncomeCategory;

  /// No description provided for @createExpenseCategory.
  ///
  /// In it, this message translates to:
  /// **'Crea una categoria per classificare le tue spese.'**
  String get createExpenseCategory;

  /// No description provided for @oneTransaction.
  ///
  /// In it, this message translates to:
  /// **'1 movimento'**
  String get oneTransaction;

  /// No description provided for @transactionsCount.
  ///
  /// In it, this message translates to:
  /// **'{count} movimenti'**
  String transactionsCount(Object count);

  /// No description provided for @nameTheCategory.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome alla categoria'**
  String get nameTheCategory;

  /// No description provided for @categoryNameExists.
  ///
  /// In it, this message translates to:
  /// **'Esiste già una categoria con questo nome'**
  String get categoryNameExists;

  /// No description provided for @editCategory.
  ///
  /// In it, this message translates to:
  /// **'Modifica categoria'**
  String get editCategory;

  /// No description provided for @name.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @categoryNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Palestra'**
  String get categoryNameHint;

  /// No description provided for @monthlyBudgetOptional.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile (facoltativo)'**
  String get monthlyBudgetOptional;

  /// No description provided for @noLimit.
  ///
  /// In it, this message translates to:
  /// **'Nessun limite'**
  String get noLimit;

  /// No description provided for @budgetHelper.
  ///
  /// In it, this message translates to:
  /// **'Ti avviso quando ti avvicini al limite.'**
  String get budgetHelper;

  /// No description provided for @createCategory.
  ///
  /// In it, this message translates to:
  /// **'Crea categoria'**
  String get createCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In it, this message translates to:
  /// **'Elimina categoria'**
  String get deleteCategory;

  /// No description provided for @categoryHasNoTransactions.
  ///
  /// In it, this message translates to:
  /// **'La categoria non ha movimenti associati.'**
  String get categoryHasNoTransactions;

  /// No description provided for @cannotMoveTransactions.
  ///
  /// In it, this message translates to:
  /// **'\"{name}\" ha {count} movimenti e non esiste un\'altra categoria di {kind} in cui spostarli. Creane una e riprova.'**
  String cannotMoveTransactions(Object name, Object count, Object kind);

  /// No description provided for @incomeWord.
  ///
  /// In it, this message translates to:
  /// **'entrate'**
  String get incomeWord;

  /// No description provided for @expensesWord.
  ///
  /// In it, this message translates to:
  /// **'spese'**
  String get expensesWord;

  /// No description provided for @oneTransactionMoveIt.
  ///
  /// In it, this message translates to:
  /// **'C\'è 1 movimento in questa categoria. Scegli dove spostarlo:'**
  String get oneTransactionMoveIt;

  /// No description provided for @transactionsMoveThem.
  ///
  /// In it, this message translates to:
  /// **'Ci sono {count} movimenti in questa categoria. Scegli dove spostarli:'**
  String transactionsMoveThem(Object count);

  /// No description provided for @moveAndDelete.
  ///
  /// In it, this message translates to:
  /// **'Sposta ed elimina'**
  String get moveAndDelete;

  /// No description provided for @newTag.
  ///
  /// In it, this message translates to:
  /// **'Nuova etichetta'**
  String get newTag;

  /// No description provided for @noTags.
  ///
  /// In it, this message translates to:
  /// **'Nessuna etichetta'**
  String get noTags;

  /// No description provided for @tagsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Le etichette raggruppano movimenti di categorie diverse, come \"Vacanza Sardegna\" o \"Lavori casa\". Creane una qui o direttamente da un movimento.'**
  String get tagsEmptyMessage;

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @removeNamed.
  ///
  /// In it, this message translates to:
  /// **'Togli {name}'**
  String removeNamed(Object name);

  /// No description provided for @addTag.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi etichetta'**
  String get addTag;

  /// No description provided for @tagNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Vacanza Sardegna'**
  String get tagNameHint;

  /// No description provided for @searchOrCreateTag.
  ///
  /// In it, this message translates to:
  /// **'Cerca o crea un\'etichetta'**
  String get searchOrCreateTag;

  /// No description provided for @createNamed.
  ///
  /// In it, this message translates to:
  /// **'Crea \"{name}\"'**
  String createNamed(Object name);

  /// No description provided for @tagsPickerEmpty.
  ///
  /// In it, this message translates to:
  /// **'Le etichette raggruppano movimenti di categorie diverse: scrivi un nome per creare la prima.'**
  String get tagsPickerEmpty;

  /// No description provided for @doneWithTags.
  ///
  /// In it, this message translates to:
  /// **'Fatto · {tags}'**
  String doneWithTags(Object tags);

  /// No description provided for @tagOne.
  ///
  /// In it, this message translates to:
  /// **'etichetta'**
  String get tagOne;

  /// No description provided for @tagMany.
  ///
  /// In it, this message translates to:
  /// **'etichette'**
  String get tagMany;

  /// No description provided for @nameTheTag.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome all\'etichetta'**
  String get nameTheTag;

  /// No description provided for @tagNameExists.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un\'etichetta con questo nome'**
  String get tagNameExists;

  /// No description provided for @noTransactionUsesTag.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento usa questa etichetta.'**
  String get noTransactionUsesTag;

  /// No description provided for @tagWillBeRemovedFrom.
  ///
  /// In it, this message translates to:
  /// **'L\'etichetta verrà tolta da {transactions}: i movimenti restano.'**
  String tagWillBeRemovedFrom(Object transactions);

  /// No description provided for @editTag.
  ///
  /// In it, this message translates to:
  /// **'Modifica etichetta'**
  String get editTag;

  /// No description provided for @createTag.
  ///
  /// In it, this message translates to:
  /// **'Crea etichetta'**
  String get createTag;

  /// No description provided for @deleteTag.
  ///
  /// In it, this message translates to:
  /// **'Elimina etichetta'**
  String get deleteTag;

  /// No description provided for @welcomeToFinancee.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto in Financee'**
  String get welcomeToFinancee;

  /// No description provided for @currency.
  ///
  /// In it, this message translates to:
  /// **'Valuta'**
  String get currency;

  /// No description provided for @savedAmountsNotConverted.
  ///
  /// In it, this message translates to:
  /// **'Gli importi già salvati non vengono convertiti'**
  String get savedAmountsNotConverted;

  /// No description provided for @currencySet.
  ///
  /// In it, this message translates to:
  /// **'Valuta impostata: {name} ({code})'**
  String currencySet(Object name, Object code);

  /// No description provided for @howAmountsAreShown.
  ///
  /// In it, this message translates to:
  /// **'Come vengono mostrati tutti gli importi'**
  String get howAmountsAreShown;

  /// No description provided for @exampleAmount.
  ///
  /// In it, this message translates to:
  /// **'Esempio: {amount}'**
  String exampleAmount(Object amount);

  /// No description provided for @loadSampleDataQ.
  ///
  /// In it, this message translates to:
  /// **'Caricare i dati di esempio?'**
  String get loadSampleDataQ;

  /// No description provided for @loadSampleDataMessage.
  ///
  /// In it, this message translates to:
  /// **'Verranno aggiunti circa 170 movimenti e trasferimenti degli ultimi sei mesi, più i conti \"Contanti\" e \"Risparmi\" se mancano. I tuoi dati restano invariati.'**
  String get loadSampleDataMessage;

  /// No description provided for @load.
  ///
  /// In it, this message translates to:
  /// **'Carica'**
  String get load;

  /// No description provided for @sampleTransactionsTransfersAdded.
  ///
  /// In it, this message translates to:
  /// **'Aggiunti {count} movimenti e trasferimenti di esempio'**
  String sampleTransactionsTransfersAdded(Object count);

  /// No description provided for @deleteAllTransactionsQ.
  ///
  /// In it, this message translates to:
  /// **'Eliminare tutti i movimenti?'**
  String get deleteAllTransactionsQ;

  /// No description provided for @deleteAllTransactionsMessage.
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminati definitivamente {count} movimenti e tutti i trasferimenti tra conti. Conti, categorie, debiti e obiettivi restano (i debiti senza pagamenti). Se vuoi conservarli, esporta prima un backup.'**
  String deleteAllTransactionsMessage(Object count);

  /// No description provided for @deleteAll.
  ///
  /// In it, this message translates to:
  /// **'Elimina tutto'**
  String get deleteAll;

  /// No description provided for @transactionsDeleted.
  ///
  /// In it, this message translates to:
  /// **'Eliminati {count} movimenti'**
  String transactionsDeleted(Object count);

  /// No description provided for @appearance.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get appearance;

  /// No description provided for @chooseTheme.
  ///
  /// In it, this message translates to:
  /// **'Scegli il tema dell\'app'**
  String get chooseTheme;

  /// No description provided for @themeSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get themeDark;

  /// No description provided for @privacy.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Saldi e conti coperti da •••• finché non tocchi l\'occhio'**
  String get privacySubtitle;

  /// No description provided for @hideBalancesOnStart.
  ///
  /// In it, this message translates to:
  /// **'Nascondi saldi all\'avvio'**
  String get hideBalancesOnStart;

  /// No description provided for @hideBalancesOnStartSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Saldo del mese, patrimonio e saldi dei conti non sono in chiaro quando apri l\'app'**
  String get hideBalancesOnStartSubtitle;

  /// No description provided for @data.
  ///
  /// In it, this message translates to:
  /// **'Dati'**
  String get data;

  /// No description provided for @savedOnlyOnDevice.
  ///
  /// In it, this message translates to:
  /// **'Salvati solo su questo dispositivo'**
  String get savedOnlyOnDevice;

  /// No description provided for @savedTransactionsOnDevice.
  ///
  /// In it, this message translates to:
  /// **'{transactions} su questo dispositivo'**
  String savedTransactionsOnDevice(Object transactions);

  /// No description provided for @savedTransactionOne.
  ///
  /// In it, this message translates to:
  /// **'movimento salvato'**
  String get savedTransactionOne;

  /// No description provided for @savedTransactionMany.
  ///
  /// In it, this message translates to:
  /// **'movimenti salvati'**
  String get savedTransactionMany;

  /// No description provided for @loadSampleData.
  ///
  /// In it, this message translates to:
  /// **'Carica dati di esempio'**
  String get loadSampleData;

  /// No description provided for @sixMonthsRealistic.
  ///
  /// In it, this message translates to:
  /// **'Sei mesi di movimenti realistici'**
  String get sixMonthsRealistic;

  /// No description provided for @deleteAllTransactions.
  ///
  /// In it, this message translates to:
  /// **'Elimina tutti i movimenti'**
  String get deleteAllTransactions;

  /// No description provided for @deleteAllSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Conti, categorie, debiti e obiettivi non vengono toccati'**
  String get deleteAllSubtitle;

  /// No description provided for @openSourceLicenses.
  ///
  /// In it, this message translates to:
  /// **'Licenze open source'**
  String get openSourceLicenses;

  /// No description provided for @versionLabel.
  ///
  /// In it, this message translates to:
  /// **'Financee · versione 1.0.0'**
  String get versionLabel;

  /// No description provided for @work.
  ///
  /// In it, this message translates to:
  /// **'Lavoro'**
  String get work;

  /// No description provided for @workSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Contratto, retribuzione e benefit'**
  String get workSubtitle;

  /// No description provided for @salaryRalRat.
  ///
  /// In it, this message translates to:
  /// **'Stipendio: RAL e RAT'**
  String get salaryRalRat;

  /// No description provided for @salaryTileEmpty.
  ///
  /// In it, this message translates to:
  /// **'Com\'è composta la tua retribuzione, con lo storico'**
  String get salaryTileEmpty;

  /// No description provided for @salaryTileRal.
  ///
  /// In it, this message translates to:
  /// **'{title} · RAL {amount}'**
  String salaryTileRal(Object title, Object amount);

  /// No description provided for @organize.
  ///
  /// In it, this message translates to:
  /// **'Organizza'**
  String get organize;

  /// No description provided for @organizeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Categorie, budget, etichette e schede della barra'**
  String get organizeSubtitle;

  /// No description provided for @oneBudgetOverThreshold.
  ///
  /// In it, this message translates to:
  /// **'1 budget oltre la soglia'**
  String get oneBudgetOverThreshold;

  /// No description provided for @budgetsOverThreshold.
  ///
  /// In it, this message translates to:
  /// **'{count} budget oltre la soglia'**
  String budgetsOverThreshold(Object count);

  /// No description provided for @budgetsTileSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Categorie di entrate e uscite, limiti di spesa mensili'**
  String get budgetsTileSubtitle;

  /// No description provided for @tagsTileSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Raggruppa movimenti di categorie diverse'**
  String get tagsTileSubtitle;

  /// No description provided for @tagsAndOthers.
  ///
  /// In it, this message translates to:
  /// **'{names} e altre {count}'**
  String tagsAndOthers(Object names, Object count);

  /// No description provided for @tabOrder.
  ///
  /// In it, this message translates to:
  /// **'Ordine delle schede'**
  String get tabOrder;

  /// No description provided for @tabOrderSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Tieni premuta una scheda della barra e trascinala dove vuoi'**
  String get tabOrderSubtitle;

  /// No description provided for @reset.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get reset;

  /// No description provided for @language.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Testi, date e numeri dell\'app'**
  String get languageSubtitle;

  /// No description provided for @deviceLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua del dispositivo'**
  String get deviceLanguage;

  /// No description provided for @deviceLanguageNow.
  ///
  /// In it, this message translates to:
  /// **'Lingua del dispositivo ({language})'**
  String deviceLanguageNow(Object language);

  /// No description provided for @overBy.
  ///
  /// In it, this message translates to:
  /// **'Superato di {amount}'**
  String overBy(Object amount);

  /// No description provided for @remaining.
  ///
  /// In it, this message translates to:
  /// **'Restano {amount}'**
  String remaining(Object amount);

  /// No description provided for @atThisPaceSpend.
  ///
  /// In it, this message translates to:
  /// **'A questo ritmo spenderai {amount} su {limit}'**
  String atThisPaceSpend(Object amount, Object limit);

  /// No description provided for @amountOf.
  ///
  /// In it, this message translates to:
  /// **'{amount} su {total}'**
  String amountOf(Object amount, Object total);

  /// No description provided for @budgetExceeded.
  ///
  /// In it, this message translates to:
  /// **'Budget superato'**
  String get budgetExceeded;

  /// No description provided for @withinBudget.
  ///
  /// In it, this message translates to:
  /// **'Entro il budget'**
  String get withinBudget;

  /// No description provided for @willExceedAtPace.
  ///
  /// In it, this message translates to:
  /// **'A questo ritmo supererai il budget'**
  String get willExceedAtPace;

  /// No description provided for @willStayAtPace.
  ///
  /// In it, this message translates to:
  /// **'A questo ritmo resterai nel budget'**
  String get willStayAtPace;

  /// No description provided for @add.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get add;

  /// No description provided for @budgetsOfMonth.
  ///
  /// In it, this message translates to:
  /// **'Budget di {month}'**
  String budgetsOfMonth(Object month);

  /// No description provided for @spentOf.
  ///
  /// In it, this message translates to:
  /// **'Speso {amount} su {total}'**
  String spentOf(Object amount, Object total);

  /// No description provided for @budgetAlerts.
  ///
  /// In it, this message translates to:
  /// **'Avvisi dei budget'**
  String get budgetAlerts;

  /// No description provided for @budgetsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Fissa un limite di spesa mensile per una categoria: vedrai quanto ti resta e verrai avvisato quando ti avvicini al limite.'**
  String get budgetsEmptyMessage;

  /// No description provided for @oneBudgetExceeded.
  ///
  /// In it, this message translates to:
  /// **'1 budget superato'**
  String get oneBudgetExceeded;

  /// No description provided for @budgetsExceeded.
  ///
  /// In it, this message translates to:
  /// **'{count} budget superati'**
  String budgetsExceeded(Object count);

  /// No description provided for @oneBudgetNearLimit.
  ///
  /// In it, this message translates to:
  /// **'1 budget vicino al limite'**
  String get oneBudgetNearLimit;

  /// No description provided for @budgetsNearLimit.
  ///
  /// In it, this message translates to:
  /// **'{count} budget vicini al limite'**
  String budgetsNearLimit(Object count);

  /// No description provided for @newBudget.
  ///
  /// In it, this message translates to:
  /// **'Nuovo budget'**
  String get newBudget;

  /// No description provided for @budgetOf.
  ///
  /// In it, this message translates to:
  /// **'Budget di {name}'**
  String budgetOf(Object name);

  /// No description provided for @limitPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Limite di spesa per ogni mese.'**
  String get limitPerMonth;

  /// No description provided for @monthlyBudget.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile'**
  String get monthlyBudget;

  /// No description provided for @createBudget.
  ///
  /// In it, this message translates to:
  /// **'Crea budget'**
  String get createBudget;

  /// No description provided for @saveBudget.
  ///
  /// In it, this message translates to:
  /// **'Salva budget'**
  String get saveBudget;

  /// No description provided for @deleteBudget.
  ///
  /// In it, this message translates to:
  /// **'Elimina budget'**
  String get deleteBudget;

  /// No description provided for @budgetAlertsExplanation.
  ///
  /// In it, this message translates to:
  /// **'Ti avviso quando una categoria arriva a questa percentuale del budget e quando lo supera.'**
  String get budgetAlertsExplanation;

  /// No description provided for @notifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get notifications;

  /// No description provided for @alsoOutsideAppNoAmounts.
  ///
  /// In it, this message translates to:
  /// **'Anche fuori dall\'app, senza importi nel testo.'**
  String get alsoOutsideAppNoAmounts;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Permesso negato: attiva le notifiche di Financee nelle impostazioni del telefono.'**
  String get notificationsPermissionDenied;

  /// No description provided for @budgetOverMessage.
  ///
  /// In it, this message translates to:
  /// **'{name}: hai superato il budget di {month} ({percent}).'**
  String budgetOverMessage(Object name, Object month, Object percent);

  /// No description provided for @budgetUsedMessage.
  ///
  /// In it, this message translates to:
  /// **'{name}: hai usato il {percent} del budget di {month}.'**
  String budgetUsedMessage(Object name, Object percent, Object month);

  /// No description provided for @budgetChannel.
  ///
  /// In it, this message translates to:
  /// **'Budget'**
  String get budgetChannel;

  /// No description provided for @budgetChannelDescription.
  ///
  /// In it, this message translates to:
  /// **'Avvisi quando una categoria si avvicina al budget o lo supera.'**
  String get budgetChannelDescription;

  /// No description provided for @budgetAlmostUsed.
  ///
  /// In it, this message translates to:
  /// **'Budget quasi finito'**
  String get budgetAlmostUsed;

  /// No description provided for @everyWeek.
  ///
  /// In it, this message translates to:
  /// **'Ogni settimana'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In it, this message translates to:
  /// **'Ogni mese'**
  String get everyMonth;

  /// No description provided for @every2Months.
  ///
  /// In it, this message translates to:
  /// **'Ogni 2 mesi'**
  String get every2Months;

  /// No description provided for @every3Months.
  ///
  /// In it, this message translates to:
  /// **'Ogni 3 mesi'**
  String get every3Months;

  /// No description provided for @every6Months.
  ///
  /// In it, this message translates to:
  /// **'Ogni 6 mesi'**
  String get every6Months;

  /// No description provided for @everyYear.
  ///
  /// In it, this message translates to:
  /// **'Ogni anno'**
  String get everyYear;

  /// No description provided for @weekly.
  ///
  /// In it, this message translates to:
  /// **'Settimanale'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get monthly;

  /// No description provided for @bimonthly.
  ///
  /// In it, this message translates to:
  /// **'Bimestrale'**
  String get bimonthly;

  /// No description provided for @quarterly.
  ///
  /// In it, this message translates to:
  /// **'Trimestrale'**
  String get quarterly;

  /// No description provided for @semiannual.
  ///
  /// In it, this message translates to:
  /// **'Semestrale'**
  String get semiannual;

  /// No description provided for @yearly.
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get yearly;

  /// No description provided for @sameDay.
  ///
  /// In it, this message translates to:
  /// **'Il giorno stesso'**
  String get sameDay;

  /// No description provided for @oneDayBefore.
  ///
  /// In it, this message translates to:
  /// **'1 giorno prima'**
  String get oneDayBefore;

  /// No description provided for @oneWeekBefore.
  ///
  /// In it, this message translates to:
  /// **'Una settimana prima'**
  String get oneWeekBefore;

  /// No description provided for @daysBefore.
  ///
  /// In it, this message translates to:
  /// **'{count} giorni prima'**
  String daysBefore(Object count);

  /// No description provided for @todayLower.
  ///
  /// In it, this message translates to:
  /// **'oggi'**
  String get todayLower;

  /// No description provided for @tomorrowLower.
  ///
  /// In it, this message translates to:
  /// **'domani'**
  String get tomorrowLower;

  /// No description provided for @yesterdayLower.
  ///
  /// In it, this message translates to:
  /// **'ieri'**
  String get yesterdayLower;

  /// No description provided for @inDays.
  ///
  /// In it, this message translates to:
  /// **'tra {count} giorni'**
  String inDays(Object count);

  /// No description provided for @daysAgo.
  ///
  /// In it, this message translates to:
  /// **'{count} giorni fa'**
  String daysAgo(Object count);

  /// No description provided for @dueToday.
  ///
  /// In it, this message translates to:
  /// **'scade oggi'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In it, this message translates to:
  /// **'scade domani'**
  String get dueTomorrow;

  /// No description provided for @dueInDays.
  ///
  /// In it, this message translates to:
  /// **'scade tra {count} giorni'**
  String dueInDays(Object count);

  /// No description provided for @recurringExpenseComing.
  ///
  /// In it, this message translates to:
  /// **'Spesa ricorrente in arrivo'**
  String get recurringExpenseComing;

  /// No description provided for @recurringExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese ricorrenti'**
  String get recurringExpenses;

  /// No description provided for @list.
  ///
  /// In it, this message translates to:
  /// **'Elenco'**
  String get list;

  /// No description provided for @calendar.
  ///
  /// In it, this message translates to:
  /// **'Calendario'**
  String get calendar;

  /// No description provided for @noRecurringExpenses.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa ricorrente'**
  String get noRecurringExpenses;

  /// No description provided for @recurringEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi affitto, bollette e abbonamenti: alle scadenze la spesa si registra da sola o dopo una tua conferma, e puoi ricevere un promemoria qualche giorno prima.'**
  String get recurringEmptyMessage;

  /// No description provided for @addRecurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa ricorrente'**
  String get addRecurringExpense;

  /// No description provided for @activeExpenseOne.
  ///
  /// In it, this message translates to:
  /// **'spesa attiva'**
  String get activeExpenseOne;

  /// No description provided for @activeExpenseMany.
  ///
  /// In it, this message translates to:
  /// **'spese attive'**
  String get activeExpenseMany;

  /// No description provided for @aboutPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Circa {amount} al mese'**
  String aboutPerMonth(Object amount);

  /// No description provided for @toConfirm.
  ///
  /// In it, this message translates to:
  /// **'Da confermare'**
  String get toConfirm;

  /// No description provided for @oneDueArrived.
  ///
  /// In it, this message translates to:
  /// **'Una scadenza è arrivata'**
  String get oneDueArrived;

  /// No description provided for @duesArrived.
  ///
  /// In it, this message translates to:
  /// **'{count} scadenze sono arrivate'**
  String duesArrived(Object count);

  /// No description provided for @ended.
  ///
  /// In it, this message translates to:
  /// **'Terminate'**
  String get ended;

  /// No description provided for @noMoreDues.
  ///
  /// In it, this message translates to:
  /// **'Non hanno più scadenze'**
  String get noMoreDues;

  /// No description provided for @nextDue.
  ///
  /// In it, this message translates to:
  /// **'prossima {date} ({when})'**
  String nextDue(Object date, Object when);

  /// No description provided for @debtPaidOff.
  ///
  /// In it, this message translates to:
  /// **'debito saldato'**
  String get debtPaidOff;

  /// No description provided for @endedOn.
  ///
  /// In it, this message translates to:
  /// **'terminata il {date}'**
  String endedOn(Object date);

  /// No description provided for @automatic.
  ///
  /// In it, this message translates to:
  /// **'Automatica'**
  String get automatic;

  /// No description provided for @withConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Con conferma'**
  String get withConfirmation;

  /// No description provided for @debtRemaining.
  ///
  /// In it, this message translates to:
  /// **'{name}: restano {amount}'**
  String debtRemaining(Object name, Object amount);

  /// No description provided for @noDuesThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza in questo mese.'**
  String get noDuesThisMonth;

  /// No description provided for @monthDuesTotal.
  ///
  /// In it, this message translates to:
  /// **'In tutto {amount} in {dues}.'**
  String monthDuesTotal(Object amount, Object dues);

  /// No description provided for @dueOne.
  ///
  /// In it, this message translates to:
  /// **'scadenza'**
  String get dueOne;

  /// No description provided for @dueMany.
  ///
  /// In it, this message translates to:
  /// **'scadenze'**
  String get dueMany;

  /// No description provided for @inTotal.
  ///
  /// In it, this message translates to:
  /// **'In tutto {amount}.'**
  String inTotal(Object amount);

  /// No description provided for @noRecurringThisDay.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa ricorrente in questo giorno.'**
  String get noRecurringThisDay;

  /// No description provided for @expenseRecorded.
  ///
  /// In it, this message translates to:
  /// **'{name}: spesa registrata'**
  String expenseRecorded(Object name);

  /// No description provided for @dueSkipped.
  ///
  /// In it, this message translates to:
  /// **'{name}: scadenza del {date} saltata'**
  String dueSkipped(Object name, Object date);

  /// No description provided for @dueOnAccount.
  ///
  /// In it, this message translates to:
  /// **'Scadenza di {weekday} {date} · {account}'**
  String dueOnAccount(Object weekday, Object date, Object account);

  /// No description provided for @debtPaymentRemaining.
  ///
  /// In it, this message translates to:
  /// **'\nPagamento di {name}: restano {amount}'**
  String debtPaymentRemaining(Object name, Object amount);

  /// No description provided for @amountPaid.
  ///
  /// In it, this message translates to:
  /// **'Importo pagato'**
  String get amountPaid;

  /// No description provided for @recordExpense.
  ///
  /// In it, this message translates to:
  /// **'Registra spesa'**
  String get recordExpense;

  /// No description provided for @skipThisDue.
  ///
  /// In it, this message translates to:
  /// **'Salta questa scadenza'**
  String get skipThisDue;

  /// No description provided for @recorded.
  ///
  /// In it, this message translates to:
  /// **'Registrata'**
  String get recorded;

  /// No description provided for @notRecorded.
  ///
  /// In it, this message translates to:
  /// **'Non registrata'**
  String get notRecorded;

  /// No description provided for @recordsItself.
  ///
  /// In it, this message translates to:
  /// **'Si registra da sola'**
  String get recordsItself;

  /// No description provided for @record.
  ///
  /// In it, this message translates to:
  /// **'Registra'**
  String get record;

  /// No description provided for @otherAmount.
  ///
  /// In it, this message translates to:
  /// **'Altro importo'**
  String get otherAmount;

  /// No description provided for @skip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get skip;

  /// No description provided for @recurringCardEmpty.
  ///
  /// In it, this message translates to:
  /// **'Affitto, bollette, abbonamenti: aggiungili una volta e si registrano alle scadenze, con un promemoria.'**
  String get recurringCardEmpty;

  /// No description provided for @viewAllFeminine.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutte'**
  String get viewAllFeminine;

  /// No description provided for @andMoreToConfirm.
  ///
  /// In it, this message translates to:
  /// **'e altre {count} da confermare'**
  String andMoreToConfirm(Object count);

  /// No description provided for @noDuesNext14Days.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza nei prossimi 14 giorni.'**
  String get noDuesNext14Days;

  /// No description provided for @recurringChannelDescription.
  ///
  /// In it, this message translates to:
  /// **'Promemoria delle scadenze delle spese ricorrenti.'**
  String get recurringChannelDescription;

  /// No description provided for @recordedOneRecurring.
  ///
  /// In it, this message translates to:
  /// **'Registrata 1 spesa ricorrente'**
  String get recordedOneRecurring;

  /// No description provided for @recordedRecurring.
  ///
  /// In it, this message translates to:
  /// **'Registrate {count} spese ricorrenti'**
  String recordedRecurring(Object count);

  /// No description provided for @firstDue.
  ///
  /// In it, this message translates to:
  /// **'Prima scadenza'**
  String get firstDue;

  /// No description provided for @lastDueBy.
  ///
  /// In it, this message translates to:
  /// **'Ultima scadenza entro il'**
  String get lastDueBy;

  /// No description provided for @writeDescription.
  ///
  /// In it, this message translates to:
  /// **'Scrivi una descrizione'**
  String get writeDescription;

  /// No description provided for @endBeforeStart.
  ///
  /// In it, this message translates to:
  /// **'La fine non può essere prima dell\'inizio'**
  String get endBeforeStart;

  /// No description provided for @notificationsNotAllowedReminder.
  ///
  /// In it, this message translates to:
  /// **'Notifiche non consentite: attivale nelle impostazioni del telefono per ricevere il promemoria.'**
  String get notificationsNotAllowedReminder;

  /// No description provided for @deleteRecurringMessage.
  ///
  /// In it, this message translates to:
  /// **'Non verranno più create spese per le prossime scadenze. Le spese già registrate restano tra i movimenti.'**
  String get deleteRecurringMessage;

  /// No description provided for @newRecurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Nuova spesa ricorrente'**
  String get newRecurringExpense;

  /// No description provided for @editRecurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Modifica spesa ricorrente'**
  String get editRecurringExpense;

  /// No description provided for @recurringNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Affitto, Bolletta luce, Netflix'**
  String get recurringNameHint;

  /// No description provided for @expectedAmountHelp.
  ///
  /// In it, this message translates to:
  /// **'L\'importo previsto: confermando una scadenza puoi cambiarlo (es. una bolletta più alta).'**
  String get expectedAmountHelp;

  /// No description provided for @linkedDebt.
  ///
  /// In it, this message translates to:
  /// **'Debito collegato'**
  String get linkedDebt;

  /// No description provided for @noneMasculine.
  ///
  /// In it, this message translates to:
  /// **'Nessuno'**
  String get noneMasculine;

  /// No description provided for @linkDebtHelp.
  ///
  /// In it, this message translates to:
  /// **'Se è la rata di un prestito o un rimborso, collegala: ogni scadenza registrata riduce il debito.'**
  String get linkDebtHelp;

  /// No description provided for @linkedDebtPaidOff.
  ///
  /// In it, this message translates to:
  /// **'{name} è saldato: non ci sono più scadenze.'**
  String linkedDebtPaidOff(Object name);

  /// No description provided for @linkedDebtHelp.
  ///
  /// In it, this message translates to:
  /// **'Ogni scadenza registrata è un pagamento di {name} (restano {amount}). Quando è saldato, le scadenze si fermano da sole.'**
  String linkedDebtHelp(Object name, Object amount);

  /// No description provided for @frequency.
  ///
  /// In it, this message translates to:
  /// **'Frequenza'**
  String get frequency;

  /// No description provided for @endOptional.
  ///
  /// In it, this message translates to:
  /// **'Fine (facoltativa)'**
  String get endOptional;

  /// No description provided for @noneFeminine.
  ///
  /// In it, this message translates to:
  /// **'Nessuna'**
  String get noneFeminine;

  /// No description provided for @removeEnd.
  ///
  /// In it, this message translates to:
  /// **'Togli la fine'**
  String get removeEnd;

  /// No description provided for @noDuesFromToday.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza da oggi in poi.'**
  String get noDuesFromToday;

  /// No description provided for @nextDueDate.
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza: {weekday} {date}.'**
  String nextDueDate(Object weekday, Object date);

  /// No description provided for @recordPastDueToo.
  ///
  /// In it, this message translates to:
  /// **'Registra anche la scadenza passata'**
  String get recordPastDueToo;

  /// No description provided for @recordPastDuesToo.
  ///
  /// In it, this message translates to:
  /// **'Registra anche le {count} scadenze passate'**
  String recordPastDuesToo(Object count);

  /// No description provided for @leaveOffIfAlreadyEntered.
  ///
  /// In it, this message translates to:
  /// **'Se le hai già inserite tra i movimenti lascialo spento.'**
  String get leaveOffIfAlreadyEntered;

  /// No description provided for @onDueDate.
  ///
  /// In it, this message translates to:
  /// **'Alla scadenza'**
  String get onDueDate;

  /// No description provided for @askConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Chiedi conferma'**
  String get askConfirmation;

  /// No description provided for @recordAutomatically.
  ///
  /// In it, this message translates to:
  /// **'Registra da sola'**
  String get recordAutomatically;

  /// No description provided for @autoRecordHelp.
  ///
  /// In it, this message translates to:
  /// **'La spesa viene aggiunta ai movimenti da sola, il giorno della scadenza (o alla prima apertura dell\'app dopo).'**
  String get autoRecordHelp;

  /// No description provided for @confirmRecordHelp.
  ///
  /// In it, this message translates to:
  /// **'La scadenza compare tra quelle da confermare: la registri con un tocco, cambiando l\'importo se serve, o la salti.'**
  String get confirmRecordHelp;

  /// No description provided for @reminder.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get reminder;

  /// No description provided for @reminderAtHour.
  ///
  /// In it, this message translates to:
  /// **'Una notifica alle {hour} del mattino.'**
  String reminderAtHour(Object hour);

  /// No description provided for @notificationsOnApps.
  ///
  /// In it, this message translates to:
  /// **'Le notifiche arrivano sull\'app per Android e iPhone.'**
  String get notificationsOnApps;

  /// No description provided for @createRecurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Crea spesa ricorrente'**
  String get createRecurringExpense;

  /// No description provided for @deleteRecurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Elimina spesa ricorrente'**
  String get deleteRecurringExpense;

  /// No description provided for @installmentsPaidOne.
  ///
  /// In it, this message translates to:
  /// **'{paid} rata su {total} pagata'**
  String installmentsPaidOne(Object paid, Object total);

  /// No description provided for @installmentsPaidMany.
  ///
  /// In it, this message translates to:
  /// **'{paid} rate su {total} pagate'**
  String installmentsPaidMany(Object paid, Object total);

  /// No description provided for @paidOffInstallments.
  ///
  /// In it, this message translates to:
  /// **'Estinto · {count} rate'**
  String paidOffInstallments(Object count);

  /// No description provided for @paidOffPayments.
  ///
  /// In it, this message translates to:
  /// **'Estinto · {payments}'**
  String paidOffPayments(Object payments);

  /// No description provided for @paymentOne.
  ///
  /// In it, this message translates to:
  /// **'pagamento'**
  String get paymentOne;

  /// No description provided for @paymentMany.
  ///
  /// In it, this message translates to:
  /// **'pagamenti'**
  String get paymentMany;

  /// No description provided for @installmentsRemaining.
  ///
  /// In it, this message translates to:
  /// **'{installments} · restano {amount}'**
  String installmentsRemaining(Object installments, Object amount);

  /// No description provided for @remainingOf.
  ///
  /// In it, this message translates to:
  /// **'Restano {amount} su {total}'**
  String remainingOf(Object amount, Object total);

  /// No description provided for @debts.
  ///
  /// In it, this message translates to:
  /// **'Debiti'**
  String get debts;

  /// No description provided for @debtsSubtitleEmpty.
  ///
  /// In it, this message translates to:
  /// **'Prestiti e rate da restituire'**
  String get debtsSubtitleEmpty;

  /// No description provided for @allPaidOff.
  ///
  /// In it, this message translates to:
  /// **'Tutti estinti'**
  String get allPaidOff;

  /// No description provided for @remainingToRepay.
  ///
  /// In it, this message translates to:
  /// **'Restano {amount} da restituire'**
  String remainingToRepay(Object amount);

  /// No description provided for @newDebt.
  ///
  /// In it, this message translates to:
  /// **'Nuovo debito'**
  String get newDebt;

  /// No description provided for @debtsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Crea un debito (es. un prestito) e collega le spese con cui lo restituisci: vedrai quanto manca per estinguerlo.'**
  String get debtsEmptyMessage;

  /// No description provided for @paidOff.
  ///
  /// In it, this message translates to:
  /// **'Estinto'**
  String get paidOff;

  /// No description provided for @installmentsLeft.
  ///
  /// In it, this message translates to:
  /// **'Restano {installments}'**
  String installmentsLeft(Object installments);

  /// No description provided for @installmentOne.
  ///
  /// In it, this message translates to:
  /// **'rata'**
  String get installmentOne;

  /// No description provided for @installmentMany.
  ///
  /// In it, this message translates to:
  /// **'rate'**
  String get installmentMany;

  /// No description provided for @nameTheDebt.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome al debito'**
  String get nameTheDebt;

  /// No description provided for @enterInstallmentAmount.
  ///
  /// In it, this message translates to:
  /// **'Inserisci l\'importo della rata'**
  String get enterInstallmentAmount;

  /// No description provided for @enterInstallmentCount.
  ///
  /// In it, this message translates to:
  /// **'Inserisci quante rate sono in tutto'**
  String get enterInstallmentCount;

  /// No description provided for @cannotExceedTotalInstallments.
  ///
  /// In it, this message translates to:
  /// **'Non possono essere più delle rate totali'**
  String get cannotExceedTotalInstallments;

  /// No description provided for @editDebt.
  ///
  /// In it, this message translates to:
  /// **'Modifica debito'**
  String get editDebt;

  /// No description provided for @totalAmountLabel.
  ///
  /// In it, this message translates to:
  /// **'Importo totale'**
  String get totalAmountLabel;

  /// No description provided for @inInstallments.
  ///
  /// In it, this message translates to:
  /// **'A rate'**
  String get inInstallments;

  /// No description provided for @installmentsDebtHelp.
  ///
  /// In it, this message translates to:
  /// **'Per prestiti e finanziamenti: indichi la rata, quante sono e quante ne hai già pagate. Ogni spesa collegata paga le rate successive. Gli interessi non si calcolano: il totale è rata × numero di rate.'**
  String get installmentsDebtHelp;

  /// No description provided for @amountDebtHelp.
  ///
  /// In it, this message translates to:
  /// **'Per gli acquisti divisi in poche rate, come PayPal in 3 rate o Klarna, o per soldi da restituire a qualcuno: indichi il totale e ogni spesa collegata lo riduce.'**
  String get amountDebtHelp;

  /// No description provided for @installmentDebtNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Prestito auto, Mutuo, Finanziamento divano'**
  String get installmentDebtNameHint;

  /// No description provided for @amountDebtNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. PayPal in 3 rate, Klarna, Soldi da Marco'**
  String get amountDebtNameHint;

  /// No description provided for @installmentAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo della rata'**
  String get installmentAmount;

  /// No description provided for @installmentCount.
  ///
  /// In it, this message translates to:
  /// **'Numero di rate'**
  String get installmentCount;

  /// No description provided for @installmentCountHint.
  ///
  /// In it, this message translates to:
  /// **'Es. 60'**
  String get installmentCountHint;

  /// No description provided for @installmentsAlreadyPaid.
  ///
  /// In it, this message translates to:
  /// **'Rate già pagate'**
  String get installmentsAlreadyPaid;

  /// No description provided for @alreadyPaidHelp.
  ///
  /// In it, this message translates to:
  /// **'Le rate già pagate sono quelle saldate prima di registrarle qui: contano come restituite.'**
  String get alreadyPaidHelp;

  /// No description provided for @amountToRepay.
  ///
  /// In it, this message translates to:
  /// **'Importo da restituire'**
  String get amountToRepay;

  /// No description provided for @amountToRepayHelp.
  ///
  /// In it, this message translates to:
  /// **'Quanto devi restituire in tutto. Ogni spesa che colleghi al debito lo riduce, fino a estinguerlo.'**
  String get amountToRepayHelp;

  /// No description provided for @createDebt.
  ///
  /// In it, this message translates to:
  /// **'Crea debito'**
  String get createDebt;

  /// No description provided for @debtTotalAllPaid.
  ///
  /// In it, this message translates to:
  /// **'Totale {total}: tutte le {count} rate sono già pagate, il debito risulterà estinto.'**
  String debtTotalAllPaid(Object total, Object count);

  /// No description provided for @debtTotalSummary.
  ///
  /// In it, this message translates to:
  /// **'Totale {total}{paid}. Restano {left} in {installments}.'**
  String debtTotalSummary(
    Object total,
    Object paid,
    Object left,
    Object installments,
  );

  /// No description provided for @alreadyPaidAmount.
  ///
  /// In it, this message translates to:
  /// **', già pagati {amount}'**
  String alreadyPaidAmount(Object amount);

  /// No description provided for @debtHasNoPayments.
  ///
  /// In it, this message translates to:
  /// **'Il debito non ha pagamenti collegati.'**
  String get debtHasNoPayments;

  /// No description provided for @linkedPaymentStays.
  ///
  /// In it, this message translates to:
  /// **'Il pagamento collegato resta tra i movimenti, senza debito.'**
  String get linkedPaymentStays;

  /// No description provided for @linkedPaymentsStay.
  ///
  /// In it, this message translates to:
  /// **'I {count} pagamenti collegati restano tra i movimenti, senza debito.'**
  String linkedPaymentsStay(Object count);

  /// No description provided for @debtNotFound.
  ///
  /// In it, this message translates to:
  /// **'Debito non trovato'**
  String get debtNotFound;

  /// No description provided for @maybeDeleted.
  ///
  /// In it, this message translates to:
  /// **'Forse è stato eliminato.'**
  String get maybeDeleted;

  /// No description provided for @deleteDebt.
  ///
  /// In it, this message translates to:
  /// **'Elimina debito'**
  String get deleteDebt;

  /// No description provided for @recordPayment.
  ///
  /// In it, this message translates to:
  /// **'Registra un pagamento'**
  String get recordPayment;

  /// No description provided for @recurringExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa ricorrente'**
  String get recurringExpense;

  /// No description provided for @debtPaidOffDuesStopped.
  ///
  /// In it, this message translates to:
  /// **'Debito saldato: le scadenze si sono fermate'**
  String get debtPaidOffDuesStopped;

  /// No description provided for @paidOffOnDate.
  ///
  /// In it, this message translates to:
  /// **'Saldato il {date} pagando ogni scadenza'**
  String paidOffOnDate(Object date);

  /// No description provided for @eachDueIsPayment.
  ///
  /// In it, this message translates to:
  /// **'Ogni scadenza registrata è un pagamento'**
  String get eachDueIsPayment;

  /// No description provided for @remainingAfterEachPayment.
  ///
  /// In it, this message translates to:
  /// **'Quanto restava dopo ogni pagamento'**
  String get remainingAfterEachPayment;

  /// No description provided for @payments.
  ///
  /// In it, this message translates to:
  /// **'Pagamenti'**
  String get payments;

  /// No description provided for @noLinkedPayments.
  ///
  /// In it, this message translates to:
  /// **'Nessun pagamento collegato'**
  String get noLinkedPayments;

  /// No description provided for @paymentsLastOn.
  ///
  /// In it, this message translates to:
  /// **'{payments} · ultimo il {date}'**
  String paymentsLastOn(Object payments, Object date);

  /// No description provided for @noPayments.
  ///
  /// In it, this message translates to:
  /// **'Nessun pagamento'**
  String get noPayments;

  /// No description provided for @noPaymentsMessage.
  ///
  /// In it, this message translates to:
  /// **'Registra un pagamento da qui oppure, quando inserisci una spesa, scegli questo debito.'**
  String get noPaymentsMessage;

  /// No description provided for @debtPaidOffTitle.
  ///
  /// In it, this message translates to:
  /// **'Debito estinto'**
  String get debtPaidOffTitle;

  /// No description provided for @remainingLabel.
  ///
  /// In it, this message translates to:
  /// **'Restano'**
  String get remainingLabel;

  /// No description provided for @allRepaid.
  ///
  /// In it, this message translates to:
  /// **'Tutto restituito'**
  String get allRepaid;

  /// No description provided for @repaid.
  ///
  /// In it, this message translates to:
  /// **'Restituiti'**
  String get repaid;

  /// No description provided for @debtTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale del debito'**
  String get debtTotal;

  /// No description provided for @installment.
  ///
  /// In it, this message translates to:
  /// **'Rata'**
  String get installment;

  /// No description provided for @installmentsPaid.
  ///
  /// In it, this message translates to:
  /// **'Rate pagate'**
  String get installmentsPaid;

  /// No description provided for @countOfTotal.
  ///
  /// In it, this message translates to:
  /// **'{count} di {total}'**
  String countOfTotal(Object count, Object total);

  /// No description provided for @recordedPayments.
  ///
  /// In it, this message translates to:
  /// **'Pagamenti registrati'**
  String get recordedPayments;

  /// No description provided for @paidBeforeRecording.
  ///
  /// In it, this message translates to:
  /// **'{installments} prima di registrare i pagamenti qui.'**
  String paidBeforeRecording(Object installments);

  /// No description provided for @paidInstallmentOne.
  ///
  /// In it, this message translates to:
  /// **'rata pagata'**
  String get paidInstallmentOne;

  /// No description provided for @paidInstallmentMany.
  ///
  /// In it, this message translates to:
  /// **'rate pagate'**
  String get paidInstallmentMany;

  /// No description provided for @overpaidBy.
  ///
  /// In it, this message translates to:
  /// **'Hai pagato {amount} più del totale del debito.'**
  String overpaidBy(Object amount);

  /// No description provided for @overpaid.
  ///
  /// In it, this message translates to:
  /// **'Hai pagato più del totale del debito.'**
  String get overpaid;

  /// No description provided for @goalReachedTitle.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo raggiunto'**
  String get goalReachedTitle;

  /// No description provided for @deadlinePassedOn.
  ///
  /// In it, this message translates to:
  /// **'Scadenza passata il {date}'**
  String deadlinePassedOn(Object date);

  /// No description provided for @onTrackFor.
  ///
  /// In it, this message translates to:
  /// **'In linea per il {date}'**
  String onTrackFor(Object date);

  /// No description provided for @atCurrentPace.
  ///
  /// In it, this message translates to:
  /// **'Al ritmo attuale: {when}'**
  String atCurrentPace(Object when);

  /// No description provided for @behindFor.
  ///
  /// In it, this message translates to:
  /// **'In ritardo per il {date}'**
  String behindFor(Object date);

  /// No description provided for @balanceStalled.
  ///
  /// In it, this message translates to:
  /// **'Saldo fermo negli ultimi mesi'**
  String get balanceStalled;

  /// No description provided for @noDeadline.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza'**
  String get noDeadline;

  /// No description provided for @byDate.
  ///
  /// In it, this message translates to:
  /// **'Entro il {date}'**
  String byDate(Object date);

  /// No description provided for @goalReachedExtra.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo raggiunto, con {amount} in più. Puoi alzarlo o crearne uno nuovo.'**
  String goalReachedExtra(Object amount);

  /// No description provided for @goalReachedRaise.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo raggiunto! Puoi alzarlo o crearne uno nuovo.'**
  String get goalReachedRaise;

  /// No description provided for @goalOverdueVisible.
  ///
  /// In it, this message translates to:
  /// **'La scadenza del {date} è passata e mancano ancora {amount}. Puoi spostarla dalla modifica dell\'obiettivo.'**
  String goalOverdueVisible(Object date, Object amount);

  /// No description provided for @goalOverdueHidden.
  ///
  /// In it, this message translates to:
  /// **'La scadenza del {date} è passata. Puoi spostarla dalla modifica dell\'obiettivo.'**
  String goalOverdueHidden(Object date);

  /// No description provided for @goalOnTrackVisible.
  ///
  /// In it, this message translates to:
  /// **'Sei in linea: per arrivare al {date} servono {needed} al mese e negli ultimi 3 mesi ne hai messi da parte in media {pace}{when}.'**
  String goalOnTrackVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  );

  /// No description provided for @goalWhenAtPace.
  ///
  /// In it, this message translates to:
  /// **' (al ritmo attuale ci arrivi a {when})'**
  String goalWhenAtPace(Object when);

  /// No description provided for @goalOnTrackHidden.
  ///
  /// In it, this message translates to:
  /// **'Sei in linea per arrivare al {date}{when}.'**
  String goalOnTrackHidden(Object date, Object when);

  /// No description provided for @goalPaceVisible.
  ///
  /// In it, this message translates to:
  /// **'Negli ultimi 3 mesi hai messo da parte in media {pace} al mese: a questo ritmo lo raggiungi a {when}.'**
  String goalPaceVisible(Object pace, Object when);

  /// No description provided for @goalPaceHidden.
  ///
  /// In it, this message translates to:
  /// **'A questo ritmo lo raggiungi a {when}.'**
  String goalPaceHidden(Object when);

  /// No description provided for @goalBehindVisible.
  ///
  /// In it, this message translates to:
  /// **'Per arrivare al {date} servono {needed} al mese, ma negli ultimi 3 mesi ne hai messi da parte in media {pace}{when}.'**
  String goalBehindVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  );

  /// No description provided for @goalWhenThisPace.
  ///
  /// In it, this message translates to:
  /// **': a questo ritmo ci arrivi a {when}'**
  String goalWhenThisPace(Object when);

  /// No description provided for @goalBehindHidden.
  ///
  /// In it, this message translates to:
  /// **'Al ritmo attuale non arrivi entro il {date}{when}.'**
  String goalBehindHidden(Object date, Object when);

  /// No description provided for @goalWhenShort.
  ///
  /// In it, this message translates to:
  /// **' (ci arrivi a {when})'**
  String goalWhenShort(Object when);

  /// No description provided for @goalStalled.
  ///
  /// In it, this message translates to:
  /// **'Negli ultimi 3 mesi il saldo del conto non è cresciuto.'**
  String get goalStalled;

  /// No description provided for @goalStalledNeeded.
  ///
  /// In it, this message translates to:
  /// **'Negli ultimi 3 mesi il saldo del conto non è cresciuto: per arrivare al {date} servono {needed} al mese.'**
  String goalStalledNeeded(Object date, Object needed);

  /// No description provided for @goalUnknownMissing.
  ///
  /// In it, this message translates to:
  /// **'Mancano {amount}. Dopo qualche settimana di movimenti vedrai a che ritmo stai risparmiando.'**
  String goalUnknownMissing(Object amount);

  /// No description provided for @goalNeededPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Per arrivare al {date} servono {needed} al mese.'**
  String goalNeededPerMonth(Object date, Object needed);

  /// No description provided for @goalAfterFewWeeks.
  ///
  /// In it, this message translates to:
  /// **'Dopo qualche settimana di movimenti vedrai a che ritmo stai risparmiando.'**
  String get goalAfterFewWeeks;

  /// No description provided for @deadlineDate.
  ///
  /// In it, this message translates to:
  /// **'Scadenza: {date}.'**
  String deadlineDate(Object date);

  /// No description provided for @accountBalanceOfTarget.
  ///
  /// In it, this message translates to:
  /// **'{account} · {amount} su {total}'**
  String accountBalanceOfTarget(Object account, Object amount, Object total);

  /// No description provided for @savingsGoals.
  ///
  /// In it, this message translates to:
  /// **'Obiettivi di risparmio'**
  String get savingsGoals;

  /// No description provided for @goalsSubtitleEmpty.
  ///
  /// In it, this message translates to:
  /// **'Un traguardo per il saldo di un conto'**
  String get goalsSubtitleEmpty;

  /// No description provided for @allReached.
  ///
  /// In it, this message translates to:
  /// **'Tutti raggiunti'**
  String get allReached;

  /// No description provided for @goalsToReach.
  ///
  /// In it, this message translates to:
  /// **'{count} da raggiungere{reached}'**
  String goalsToReach(Object count, Object reached);

  /// No description provided for @reachedOne.
  ///
  /// In it, this message translates to:
  /// **'raggiunto'**
  String get reachedOne;

  /// No description provided for @reachedMany.
  ///
  /// In it, this message translates to:
  /// **'raggiunti'**
  String get reachedMany;

  /// No description provided for @newGoal.
  ///
  /// In it, this message translates to:
  /// **'Nuovo obiettivo'**
  String get newGoal;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Dai un obiettivo a un conto (es. 5.000 € su \"Risparmi\" entro fine anno): vedrai quanto manca, quanto mettere da parte ogni mese e se sei in linea.'**
  String get goalsEmptyMessage;

  /// No description provided for @oneToReach.
  ///
  /// In it, this message translates to:
  /// **'1 da raggiungere'**
  String get oneToReach;

  /// No description provided for @countToReach.
  ///
  /// In it, this message translates to:
  /// **'{count} da raggiungere'**
  String countToReach(Object count);

  /// No description provided for @byWhenReach.
  ///
  /// In it, this message translates to:
  /// **'Entro quando vuoi raggiungerlo?'**
  String get byWhenReach;

  /// No description provided for @nameTheGoal.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome all\'obiettivo'**
  String get nameTheGoal;

  /// No description provided for @newSavingsGoal.
  ///
  /// In it, this message translates to:
  /// **'Nuovo obiettivo di risparmio'**
  String get newSavingsGoal;

  /// No description provided for @editGoal.
  ///
  /// In it, this message translates to:
  /// **'Modifica obiettivo'**
  String get editGoal;

  /// No description provided for @chooseGoalAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto su cui metti da parte i soldi: il suo saldo è quanto hai già risparmiato.'**
  String get chooseGoalAccount;

  /// No description provided for @chooseAnAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli un conto'**
  String get chooseAnAccount;

  /// No description provided for @allAccountsHaveGoal.
  ///
  /// In it, this message translates to:
  /// **'Tutti i conti hanno già un obiettivo'**
  String get allAccountsHaveGoal;

  /// No description provided for @createDedicatedAccount.
  ///
  /// In it, this message translates to:
  /// **'Crea un conto dedicato, ad esempio \"Risparmi\" o \"Vacanze\", e collega lì il nuovo obiettivo.'**
  String get createDedicatedAccount;

  /// No description provided for @goalNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Fondo emergenza, Vacanze, Auto nuova'**
  String get goalNameHint;

  /// No description provided for @balanceToReach.
  ///
  /// In it, this message translates to:
  /// **'Saldo da raggiungere'**
  String get balanceToReach;

  /// No description provided for @deadlineOptional.
  ///
  /// In it, this message translates to:
  /// **'Scadenza (facoltativa)'**
  String get deadlineOptional;

  /// No description provided for @chooseDate.
  ///
  /// In it, this message translates to:
  /// **'Scegli una data'**
  String get chooseDate;

  /// No description provided for @createGoal.
  ///
  /// In it, this message translates to:
  /// **'Crea obiettivo'**
  String get createGoal;

  /// No description provided for @alreadyOnAccount.
  ///
  /// In it, this message translates to:
  /// **'Su \"{account}\" ci sono già {amount}.'**
  String alreadyOnAccount(Object account, Object amount);

  /// No description provided for @balanceCountsForGoal.
  ///
  /// In it, this message translates to:
  /// **'Il saldo di \"{account}\" conta già per l\'obiettivo.'**
  String balanceCountsForGoal(Object account);

  /// No description provided for @goalAlreadyReachedWith.
  ///
  /// In it, this message translates to:
  /// **'Con {amount} su \"{account}\" l\'obiettivo è già raggiunto.'**
  String goalAlreadyReachedWith(Object amount, Object account);

  /// No description provided for @goalAlreadyReachedCurrent.
  ///
  /// In it, this message translates to:
  /// **'Con il saldo attuale l\'obiettivo è già raggiunto.'**
  String get goalAlreadyReachedCurrent;

  /// No description provided for @aboutPerMonthUntil.
  ///
  /// In it, this message translates to:
  /// **': circa {amount} al mese fino al {date}'**
  String aboutPerMonthUntil(Object amount, Object date);

  /// No description provided for @alreadyHaveMissing.
  ///
  /// In it, this message translates to:
  /// **'Hai già {amount}, mancano {missing}{perMonth}.'**
  String alreadyHaveMissing(Object amount, Object missing, Object perMonth);

  /// No description provided for @currentBalanceCountsForGoal.
  ///
  /// In it, this message translates to:
  /// **'Il saldo attuale del conto conta già per l\'obiettivo.'**
  String get currentBalanceCountsForGoal;

  /// No description provided for @accountAndTransactionsStay.
  ///
  /// In it, this message translates to:
  /// **'Il conto \"{account}\" e i suoi movimenti restano.'**
  String accountAndTransactionsStay(Object account);

  /// No description provided for @goalNotFound.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo non trovato'**
  String get goalNotFound;

  /// No description provided for @deleteGoal.
  ///
  /// In it, this message translates to:
  /// **'Elimina obiettivo'**
  String get deleteGoal;

  /// No description provided for @addMoney.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi soldi'**
  String get addMoney;

  /// No description provided for @balanceTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento del saldo'**
  String get balanceTrend;

  /// No description provided for @balanceTrendSubtitle.
  ///
  /// In it, this message translates to:
  /// **'\"{account}\" nell\'ultimo anno, con la linea dell\'obiettivo'**
  String balanceTrendSubtitle(Object account);

  /// No description provided for @amountPerMonth.
  ///
  /// In it, this message translates to:
  /// **'{amount} al mese'**
  String amountPerMonth(Object amount);

  /// No description provided for @accountReached.
  ///
  /// In it, this message translates to:
  /// **'{account} · raggiunto'**
  String accountReached(Object account);

  /// No description provided for @accountPutAside.
  ///
  /// In it, this message translates to:
  /// **'{account} · messi da parte'**
  String accountPutAside(Object account);

  /// No description provided for @goal.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo'**
  String get goal;

  /// No description provided for @toGo.
  ///
  /// In it, this message translates to:
  /// **'Mancano'**
  String get toGo;

  /// No description provided for @deadline.
  ///
  /// In it, this message translates to:
  /// **'Scadenza'**
  String get deadline;

  /// No description provided for @needed.
  ///
  /// In it, this message translates to:
  /// **'Servono'**
  String get needed;

  /// No description provided for @paceLast3Months.
  ///
  /// In it, this message translates to:
  /// **'Ritmo (ultimi 3 mesi)'**
  String get paceLast3Months;

  /// No description provided for @goalAmount.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo {amount}'**
  String goalAmount(Object amount);

  /// No description provided for @balanceAmount.
  ///
  /// In it, this message translates to:
  /// **'Saldo {amount}'**
  String balanceAmount(Object amount);

  /// No description provided for @vouchersCount.
  ///
  /// In it, this message translates to:
  /// **'{count} buoni'**
  String vouchersCount(Object count);

  /// No description provided for @voucherOne.
  ///
  /// In it, this message translates to:
  /// **'buono'**
  String get voucherOne;

  /// No description provided for @voucherMany.
  ///
  /// In it, this message translates to:
  /// **'buoni'**
  String get voucherMany;

  /// No description provided for @mealVoucherAccountReady.
  ///
  /// In it, this message translates to:
  /// **'Conto \"Buoni pasto\" pronto: aggiungi i buoni che hai e usali nelle spese'**
  String get mealVoucherAccountReady;

  /// No description provided for @addVouchers.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi buoni'**
  String get addVouchers;

  /// No description provided for @mealVoucherAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto dei buoni pasto'**
  String get mealVoucherAccount;

  /// No description provided for @noneDisableVouchers.
  ///
  /// In it, this message translates to:
  /// **'Nessuno: disattiva i buoni'**
  String get noneDisableVouchers;

  /// No description provided for @accountAndTransactionsStayShort.
  ///
  /// In it, this message translates to:
  /// **'Il conto e i suoi movimenti restano'**
  String get accountAndTransactionsStayShort;

  /// No description provided for @vouchersDisabled.
  ///
  /// In it, this message translates to:
  /// **'Buoni pasto disattivati. \"{name}\" resta tra i tuoi conti.'**
  String vouchersDisabled(Object name);

  /// No description provided for @mealVouchers.
  ///
  /// In it, this message translates to:
  /// **'Buoni pasto'**
  String get mealVouchers;

  /// No description provided for @mealVouchersSubtitleOff.
  ///
  /// In it, this message translates to:
  /// **'Gestiscili come un conto e usali per pagare una parte delle spese'**
  String get mealVouchersSubtitleOff;

  /// No description provided for @mealVouchersSubtitleOn.
  ///
  /// In it, this message translates to:
  /// **'Nelle spese puoi pagare una parte con i buoni'**
  String get mealVouchersSubtitleOn;

  /// No description provided for @voucherValue.
  ///
  /// In it, this message translates to:
  /// **'Valore di un buono'**
  String get voucherValue;

  /// No description provided for @voucherValueSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Serve a contare i buoni nelle spese'**
  String get voucherValueSubtitle;

  /// No description provided for @enableMealVouchers.
  ///
  /// In it, this message translates to:
  /// **'Attiva i buoni pasto'**
  String get enableMealVouchers;

  /// No description provided for @enableMealVouchersSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Crea il conto \"Buoni pasto\" su cui caricare i buoni ricevuti'**
  String get enableMealVouchersSubtitle;

  /// No description provided for @voucherAccountNamed.
  ///
  /// In it, this message translates to:
  /// **'Conto dei buoni: {name}'**
  String voucherAccountNamed(Object name);

  /// No description provided for @addReceivedVouchersSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Es. i buoni del mese: entrano nel conto come entrata'**
  String get addReceivedVouchersSubtitle;

  /// No description provided for @enterValueAboveZero.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un valore maggiore di zero'**
  String get enterValueAboveZero;

  /// No description provided for @singleVoucherValue.
  ///
  /// In it, this message translates to:
  /// **'Quanto vale un singolo buono pasto'**
  String get singleVoucherValue;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @dateVouchersReceived.
  ///
  /// In it, this message translates to:
  /// **'Data in cui hai ricevuto i buoni'**
  String get dateVouchersReceived;

  /// No description provided for @vouchersAddedTo.
  ///
  /// In it, this message translates to:
  /// **'Aggiunti {vouchers} ({amount}) a \"{account}\"'**
  String vouchersAddedTo(Object vouchers, Object amount, Object account);

  /// No description provided for @vouchersReceived.
  ///
  /// In it, this message translates to:
  /// **'Buoni ricevuti'**
  String get vouchersReceived;

  /// No description provided for @enableVouchersFirst.
  ///
  /// In it, this message translates to:
  /// **'Attiva prima i buoni pasto nelle impostazioni.'**
  String get enableVouchersFirst;

  /// No description provided for @vouchersGoIntoAccount.
  ///
  /// In it, this message translates to:
  /// **'Entrano nel conto \"{account}\" come entrata della categoria Buoni pasto.'**
  String vouchersGoIntoAccount(Object account);

  /// No description provided for @totalEach.
  ///
  /// In it, this message translates to:
  /// **'{total} · {each} l\'uno'**
  String totalEach(Object total, Object each);

  /// No description provided for @vouchersOfMonthHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Buoni di {month}'**
  String vouchersOfMonthHint(Object month);

  /// No description provided for @addCountVouchers.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi {vouchers}'**
  String addCountVouchers(Object vouchers);

  /// No description provided for @oneVoucherLess.
  ///
  /// In it, this message translates to:
  /// **'Un buono in meno'**
  String get oneVoucherLess;

  /// No description provided for @oneVoucherMore.
  ///
  /// In it, this message translates to:
  /// **'Un buono in più'**
  String get oneVoucherMore;

  /// No description provided for @payPartlyWithVouchers.
  ///
  /// In it, this message translates to:
  /// **'Paga in parte con i buoni'**
  String get payPartlyWithVouchers;

  /// No description provided for @available.
  ///
  /// In it, this message translates to:
  /// **'Disponibili: {count}'**
  String available(Object count);

  /// No description provided for @useMax.
  ///
  /// In it, this message translates to:
  /// **'Usa il massimo: {count}'**
  String useMax(Object count);

  /// No description provided for @accountChosenAbove.
  ///
  /// In it, this message translates to:
  /// **'Conto scelto sopra'**
  String get accountChosenAbove;

  /// No description provided for @allPaidWithVouchers.
  ///
  /// In it, this message translates to:
  /// **'Tutta la spesa è pagata con i buoni: verrà registrata sul conto \"{account}\".'**
  String allPaidWithVouchers(Object account);

  /// No description provided for @onlyVouchersLeft.
  ///
  /// In it, this message translates to:
  /// **'Sul conto ci sono solo {count}: il saldo dei buoni andrà sotto zero.'**
  String onlyVouchersLeft(Object count);

  /// No description provided for @moreVouchersThanAvailable.
  ///
  /// In it, this message translates to:
  /// **'Stai usando più buoni di quelli disponibili: il saldo andrà sotto zero.'**
  String get moreVouchersThanAvailable;

  /// No description provided for @vouchersCoverageEmpty.
  ///
  /// In it, this message translates to:
  /// **'Quanto delle spese di {month} copri con i buoni'**
  String vouchersCoverageEmpty(Object month);

  /// No description provided for @vouchersCoverageTotal.
  ///
  /// In it, this message translates to:
  /// **'{amount} in buoni a {month} · tocca una categoria per la percentuale'**
  String vouchersCoverageTotal(Object amount, Object month);

  /// No description provided for @noVoucherExpensesInMonth.
  ///
  /// In it, this message translates to:
  /// **'A {month} non hai pagato spese con i buoni pasto.'**
  String noVoucherExpensesInMonth(Object month);

  /// No description provided for @youSpentPrefix.
  ///
  /// In it, this message translates to:
  /// **'Hai speso '**
  String get youSpentPrefix;

  /// No description provided for @ofWhichInfix.
  ///
  /// In it, this message translates to:
  /// **' di cui '**
  String get ofWhichInfix;

  /// No description provided for @inMealVouchersSuffix.
  ///
  /// In it, this message translates to:
  /// **' in buoni pasto'**
  String get inMealVouchersSuffix;

  /// No description provided for @shareCoveredByVouchers.
  ///
  /// In it, this message translates to:
  /// **'della spesa per {category} coperto dai buoni'**
  String shareCoveredByVouchers(Object category);

  /// No description provided for @vouchersLegend.
  ///
  /// In it, this message translates to:
  /// **'Buoni {amount} ({count})'**
  String vouchersLegend(Object amount, Object count);

  /// No description provided for @fromAccountsLegend.
  ///
  /// In it, this message translates to:
  /// **'Dai conti {amount}'**
  String fromAccountsLegend(Object amount);

  /// No description provided for @endOfMonth.
  ///
  /// In it, this message translates to:
  /// **'A fine mese'**
  String get endOfMonth;

  /// No description provided for @inOneMonth.
  ///
  /// In it, this message translates to:
  /// **'Tra 1 mese'**
  String get inOneMonth;

  /// No description provided for @inMonths.
  ///
  /// In it, this message translates to:
  /// **'Tra {count} mesi'**
  String inMonths(Object count);

  /// No description provided for @byMonthEnd.
  ///
  /// In it, this message translates to:
  /// **'entro fine mese'**
  String get byMonthEnd;

  /// No description provided for @atEndOf.
  ///
  /// In it, this message translates to:
  /// **'a fine {month}'**
  String atEndOf(Object month);

  /// No description provided for @accountMayGoNegative.
  ///
  /// In it, this message translates to:
  /// **'Il conto \"{account}\" potrebbe andare sotto zero {when}'**
  String accountMayGoNegative(Object account, Object when);

  /// No description provided for @balanceMayGoNegative.
  ///
  /// In it, this message translates to:
  /// **'Il saldo potrebbe andare sotto zero {when}'**
  String balanceMayGoNegative(Object when);

  /// No description provided for @balanceForecast.
  ///
  /// In it, this message translates to:
  /// **'Previsione del saldo'**
  String get balanceForecast;

  /// No description provided for @noAccount.
  ///
  /// In it, this message translates to:
  /// **'Nessun conto'**
  String get noAccount;

  /// No description provided for @addAccountForForecast.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un conto per vedere la previsione.'**
  String get addAccountForForecast;

  /// No description provided for @forecastTrendSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Saldo reale a fine mese e previsione'**
  String get forecastTrendSubtitle;

  /// No description provided for @actual.
  ///
  /// In it, this message translates to:
  /// **'Reale'**
  String get actual;

  /// No description provided for @forecasted.
  ///
  /// In it, this message translates to:
  /// **'Previsto'**
  String get forecasted;

  /// No description provided for @atEndOfCapital.
  ///
  /// In it, this message translates to:
  /// **'A fine {month}'**
  String atEndOfCapital(Object month);

  /// No description provided for @todayAmountChange.
  ///
  /// In it, this message translates to:
  /// **'Oggi {amount} · {change}'**
  String todayAmountChange(Object amount, Object change);

  /// No description provided for @todayAmount.
  ///
  /// In it, this message translates to:
  /// **'Oggi {amount}'**
  String todayAmount(Object amount);

  /// No description provided for @endOfMonthYear.
  ///
  /// In it, this message translates to:
  /// **'Fine {month} {year}'**
  String endOfMonthYear(Object month, Object year);

  /// No description provided for @endOfMonthYearForecast.
  ///
  /// In it, this message translates to:
  /// **'Fine {month} {year} (prevista)'**
  String endOfMonthYearForecast(Object month, Object year);

  /// No description provided for @perAccount.
  ///
  /// In it, this message translates to:
  /// **'Per conto'**
  String get perAccount;

  /// No description provided for @perAccountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Oggi, a fine {month} e tra {count} mesi'**
  String perAccountSubtitle(Object month, Object count);

  /// No description provided for @amountInMonths.
  ///
  /// In it, this message translates to:
  /// **'{amount} tra {count} mesi'**
  String amountInMonths(Object amount, Object count);

  /// No description provided for @upcomingDues.
  ///
  /// In it, this message translates to:
  /// **'Scadenze in arrivo'**
  String get upcomingDues;

  /// No description provided for @upcomingDuesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Spese ricorrenti e movimenti futuri fino a fine {month}'**
  String upcomingDuesSubtitle(Object month);

  /// No description provided for @noDues.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza.'**
  String get noDues;

  /// No description provided for @toPay.
  ///
  /// In it, this message translates to:
  /// **'Da pagare'**
  String get toPay;

  /// No description provided for @andMore.
  ///
  /// In it, this message translates to:
  /// **'e altre {count}'**
  String andMore(Object count);

  /// No description provided for @howItIsCalculated.
  ///
  /// In it, this message translates to:
  /// **'Come è calcolata'**
  String get howItIsCalculated;

  /// No description provided for @noFullMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessun mese intero registrato: contano solo le scadenze'**
  String get noFullMonth;

  /// No description provided for @everyMonthLastFull.
  ///
  /// In it, this message translates to:
  /// **'Ogni mese, secondo l\'ultimo mese intero'**
  String get everyMonthLastFull;

  /// No description provided for @everyMonthAverage.
  ///
  /// In it, this message translates to:
  /// **'Ogni mese, in media negli ultimi {count} mesi interi'**
  String everyMonthAverage(Object count);

  /// No description provided for @variableExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese variabili'**
  String get variableExpenses;

  /// No description provided for @perMonth.
  ///
  /// In it, this message translates to:
  /// **'Al mese'**
  String get perMonth;

  /// No description provided for @variableExpensesByCategory.
  ///
  /// In it, this message translates to:
  /// **'Spese variabili per categoria'**
  String get variableExpensesByCategory;

  /// No description provided for @forecastExplanation.
  ///
  /// In it, this message translates to:
  /// **'È una stima: le spese ricorrenti e i movimenti con data futura cadono nel loro giorno (quelle collegate a un debito si fermano quando è saldato); entrate, altre spese e trasferimenti tra conti seguono la media degli ultimi mesi. Nel mese in corso si conta solo la parte che manca rispetto alla media.'**
  String get forecastExplanation;

  /// No description provided for @atEndOfAmount.
  ///
  /// In it, this message translates to:
  /// **'A fine {month}: {amount}'**
  String atEndOfAmount(Object month, Object amount);

  /// No description provided for @choosePeriod.
  ///
  /// In it, this message translates to:
  /// **'Scegli il periodo'**
  String get choosePeriod;

  /// No description provided for @apply.
  ///
  /// In it, this message translates to:
  /// **'Applica'**
  String get apply;

  /// No description provided for @month.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get month;

  /// No description provided for @year.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get year;

  /// No description provided for @range.
  ///
  /// In it, this message translates to:
  /// **'Intervallo'**
  String get range;

  /// No description provided for @changePeriod.
  ///
  /// In it, this message translates to:
  /// **'Cambia periodo'**
  String get changePeriod;

  /// No description provided for @expensesByCategory.
  ///
  /// In it, this message translates to:
  /// **'Uscite per categoria'**
  String get expensesByCategory;

  /// No description provided for @noExpensesInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna uscita nel periodo.'**
  String get noExpensesInPeriod;

  /// No description provided for @incomeByCategory.
  ///
  /// In it, this message translates to:
  /// **'Entrate per categoria'**
  String get incomeByCategory;

  /// No description provided for @noIncomeInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata nel periodo.'**
  String get noIncomeInPeriod;

  /// No description provided for @monthlyTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento mensile'**
  String get monthlyTrend;

  /// No description provided for @saved.
  ///
  /// In it, this message translates to:
  /// **'Risparmiati'**
  String get saved;

  /// No description provided for @inNegative.
  ///
  /// In it, this message translates to:
  /// **'In negativo'**
  String get inNegative;

  /// No description provided for @savingsRateLabel.
  ///
  /// In it, this message translates to:
  /// **'Tasso di risparmio'**
  String get savingsRateLabel;

  /// No description provided for @noIncome.
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata'**
  String get noIncome;

  /// No description provided for @ofIncome.
  ///
  /// In it, this message translates to:
  /// **'delle entrate'**
  String get ofIncome;

  /// No description provided for @avgDailyExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa media al giorno'**
  String get avgDailyExpense;

  /// No description provided for @transactionsAverage.
  ///
  /// In it, this message translates to:
  /// **'{transactions} · media {amount}'**
  String transactionsAverage(Object transactions, Object amount);

  /// No description provided for @byTag.
  ///
  /// In it, this message translates to:
  /// **'Per etichetta'**
  String get byTag;

  /// No description provided for @multiTagCountsInEach.
  ///
  /// In it, this message translates to:
  /// **'Un movimento con più etichette conta in ognuna'**
  String get multiTagCountsInEach;

  /// No description provided for @monthByMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese per mese'**
  String get monthByMonth;

  /// No description provided for @exportFailed.
  ///
  /// In it, this message translates to:
  /// **'Esportazione non riuscita: {error}'**
  String exportFailed(Object error);

  /// No description provided for @exportCsv.
  ///
  /// In it, this message translates to:
  /// **'Esporta in CSV'**
  String get exportCsv;

  /// No description provided for @exportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{period} · {items} · pronto per Excel, Numbers e Google Sheets'**
  String exportSubtitle(Object period, Object items);

  /// No description provided for @itemOne.
  ///
  /// In it, this message translates to:
  /// **'voce'**
  String get itemOne;

  /// No description provided for @itemMany.
  ///
  /// In it, this message translates to:
  /// **'voci'**
  String get itemMany;

  /// No description provided for @fullReport.
  ///
  /// In it, this message translates to:
  /// **'Report completo'**
  String get fullReport;

  /// No description provided for @fullReportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo con spiegazioni, saldi dei conti, totali per categoria, andamento mensile, trasferimenti e tutti i movimenti con saldo progressivo.'**
  String get fullReportSubtitle;

  /// No description provided for @transactionsOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo movimenti'**
  String get transactionsOnly;

  /// No description provided for @transactionsOnlySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Una riga per movimento con conto e importo positivo o negativo: ideale per filtri e tabelle pivot.'**
  String get transactionsOnlySubtitle;

  /// No description provided for @noTransactionsToExport.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono movimenti da esportare in questo periodo.'**
  String get noTransactionsToExport;

  /// No description provided for @netWorthFromTo.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio da {from} a {to}'**
  String netWorthFromTo(Object from, Object to);

  /// No description provided for @unchanged.
  ///
  /// In it, this message translates to:
  /// **'invariato'**
  String get unchanged;

  /// No description provided for @yearLabel.
  ///
  /// In it, this message translates to:
  /// **'Anno {year}'**
  String yearLabel(Object year);

  /// No description provided for @fileShared.
  ///
  /// In it, this message translates to:
  /// **'File condiviso: {name}'**
  String fileShared(Object name);

  /// No description provided for @shareCancelled.
  ///
  /// In it, this message translates to:
  /// **'Condivisione annullata'**
  String get shareCancelled;

  /// No description provided for @fileReady.
  ///
  /// In it, this message translates to:
  /// **'File pronto: {name}'**
  String fileReady(Object name);

  /// No description provided for @downloadStarted.
  ///
  /// In it, this message translates to:
  /// **'Download avviato: {name}'**
  String downloadStarted(Object name);

  /// No description provided for @csvTitle.
  ///
  /// In it, this message translates to:
  /// **'REPORT FINANZE PERSONALI'**
  String get csvTitle;

  /// No description provided for @csvPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo'**
  String get csvPeriod;

  /// No description provided for @csvFrom.
  ///
  /// In it, this message translates to:
  /// **'Dal'**
  String get csvFrom;

  /// No description provided for @csvTo.
  ///
  /// In it, this message translates to:
  /// **'Al'**
  String get csvTo;

  /// No description provided for @csvGeneratedOn.
  ///
  /// In it, this message translates to:
  /// **'Generato il'**
  String get csvGeneratedOn;

  /// No description provided for @csvSummary.
  ///
  /// In it, this message translates to:
  /// **'RIEPILOGO'**
  String get csvSummary;

  /// No description provided for @csvItem.
  ///
  /// In it, this message translates to:
  /// **'Voce'**
  String get csvItem;

  /// No description provided for @csvValue.
  ///
  /// In it, this message translates to:
  /// **'Valore'**
  String get csvValue;

  /// No description provided for @csvExplanation.
  ///
  /// In it, this message translates to:
  /// **'Spiegazione'**
  String get csvExplanation;

  /// No description provided for @csvTotalIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate totali ({symbol})'**
  String csvTotalIncome(Object symbol);

  /// No description provided for @csvTotalExpenses.
  ///
  /// In it, this message translates to:
  /// **'Uscite totali ({symbol})'**
  String csvTotalExpenses(Object symbol);

  /// No description provided for @csvPeriodBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo del periodo ({symbol})'**
  String csvPeriodBalance(Object symbol);

  /// No description provided for @csvYouSaved.
  ///
  /// In it, this message translates to:
  /// **'Hai messo da parte {amount}'**
  String csvYouSaved(Object amount);

  /// No description provided for @csvYouOverspent.
  ///
  /// In it, this message translates to:
  /// **'Hai speso {amount} più di quanto hai incassato'**
  String csvYouOverspent(Object amount);

  /// No description provided for @notAvailable.
  ///
  /// In it, this message translates to:
  /// **'n.d.'**
  String get notAvailable;

  /// No description provided for @csvNoIncomeInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata nel periodo'**
  String get csvNoIncomeInPeriod;

  /// No description provided for @csvShareNotSpent.
  ///
  /// In it, this message translates to:
  /// **'Quota delle entrate non spesa'**
  String get csvShareNotSpent;

  /// No description provided for @csvDailyAverage.
  ///
  /// In it, this message translates to:
  /// **'Spesa media giornaliera ({symbol})'**
  String csvDailyAverage(Object symbol);

  /// No description provided for @csvExpensesDividedBy.
  ///
  /// In it, this message translates to:
  /// **'Uscite divise per {days}'**
  String csvExpensesDividedBy(Object days);

  /// No description provided for @csvBiggestExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa più alta ({symbol})'**
  String csvBiggestExpense(Object symbol);

  /// No description provided for @csvBiggestDetail.
  ///
  /// In it, this message translates to:
  /// **'{title} ({category}, {account}) del {date}'**
  String csvBiggestDetail(
    Object title,
    Object category,
    Object account,
    Object date,
  );

  /// No description provided for @csvTopCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria di spesa principale'**
  String get csvTopCategory;

  /// No description provided for @csvTopShare.
  ///
  /// In it, this message translates to:
  /// **'{percent} delle uscite ({amount})'**
  String csvTopShare(Object percent, Object amount);

  /// No description provided for @csvTransfersBetween.
  ///
  /// In it, this message translates to:
  /// **'Trasferimenti tra conti ({symbol})'**
  String csvTransfersBetween(Object symbol);

  /// No description provided for @csvTransfersExplanation.
  ///
  /// In it, this message translates to:
  /// **'{transfers}: spostano denaro tra i tuoi conti, non sono né entrate né uscite'**
  String csvTransfersExplanation(Object transfers);

  /// No description provided for @transferOne.
  ///
  /// In it, this message translates to:
  /// **'trasferimento'**
  String get transferOne;

  /// No description provided for @transferMany.
  ///
  /// In it, this message translates to:
  /// **'trasferimenti'**
  String get transferMany;

  /// No description provided for @csvAccounts.
  ///
  /// In it, this message translates to:
  /// **'CONTI'**
  String get csvAccounts;

  /// No description provided for @csvStartBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo a inizio periodo ({symbol})'**
  String csvStartBalance(Object symbol);

  /// No description provided for @csvIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate ({symbol})'**
  String csvIncome(Object symbol);

  /// No description provided for @csvExpenses.
  ///
  /// In it, this message translates to:
  /// **'Uscite ({symbol})'**
  String csvExpenses(Object symbol);

  /// No description provided for @csvNetTransfers.
  ///
  /// In it, this message translates to:
  /// **'Trasferimenti netti ({symbol})'**
  String csvNetTransfers(Object symbol);

  /// No description provided for @csvEndBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo a fine periodo ({symbol})'**
  String csvEndBalance(Object symbol);

  /// No description provided for @csvChange.
  ///
  /// In it, this message translates to:
  /// **'Variazione ({symbol})'**
  String csvChange(Object symbol);

  /// No description provided for @csvTotalNetWorth.
  ///
  /// In it, this message translates to:
  /// **'TOTALE (patrimonio)'**
  String get csvTotalNetWorth;

  /// No description provided for @csvExpensesByCategory.
  ///
  /// In it, this message translates to:
  /// **'USCITE PER CATEGORIA'**
  String get csvExpensesByCategory;

  /// No description provided for @expensesWordCsv.
  ///
  /// In it, this message translates to:
  /// **'uscite'**
  String get expensesWordCsv;

  /// No description provided for @csvIncomeByCategory.
  ///
  /// In it, this message translates to:
  /// **'ENTRATE PER CATEGORIA'**
  String get csvIncomeByCategory;

  /// No description provided for @csvByTag.
  ///
  /// In it, this message translates to:
  /// **'PER ETICHETTA'**
  String get csvByTag;

  /// No description provided for @csvTag.
  ///
  /// In it, this message translates to:
  /// **'Etichetta'**
  String get csvTag;

  /// No description provided for @csvTransactionCount.
  ///
  /// In it, this message translates to:
  /// **'N. movimenti'**
  String get csvTransactionCount;

  /// No description provided for @csvMainCategories.
  ///
  /// In it, this message translates to:
  /// **'Categorie principali'**
  String get csvMainCategories;

  /// No description provided for @csvMonthlyTrend.
  ///
  /// In it, this message translates to:
  /// **'ANDAMENTO MENSILE'**
  String get csvMonthlyTrend;

  /// No description provided for @csvMonthBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo del mese ({symbol})'**
  String csvMonthBalance(Object symbol);

  /// No description provided for @csvCumulativeBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo cumulato ({symbol})'**
  String csvCumulativeBalance(Object symbol);

  /// No description provided for @csvTransfersSection.
  ///
  /// In it, this message translates to:
  /// **'TRASFERIMENTI TRA CONTI'**
  String get csvTransfersSection;

  /// No description provided for @csvDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno'**
  String get csvDay;

  /// No description provided for @csvToAccount.
  ///
  /// In it, this message translates to:
  /// **'A'**
  String get csvToAccount;

  /// No description provided for @csvAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo ({symbol})'**
  String csvAmount(Object symbol);

  /// No description provided for @csvTotal.
  ///
  /// In it, this message translates to:
  /// **'TOTALE'**
  String get csvTotal;

  /// No description provided for @csvTransactionDetail.
  ///
  /// In it, this message translates to:
  /// **'DETTAGLIO MOVIMENTI'**
  String get csvTransactionDetail;

  /// No description provided for @csvType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get csvType;

  /// No description provided for @csvIncomeOne.
  ///
  /// In it, this message translates to:
  /// **'Entrata ({symbol})'**
  String csvIncomeOne(Object symbol);

  /// No description provided for @csvExpenseOne.
  ///
  /// In it, this message translates to:
  /// **'Uscita ({symbol})'**
  String csvExpenseOne(Object symbol);

  /// No description provided for @csvRunningBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo progressivo ({symbol})'**
  String csvRunningBalance(Object symbol);

  /// No description provided for @csvNoTransactionsInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento nel periodo'**
  String get csvNoTransactionsInPeriod;

  /// No description provided for @csvTransferOut.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento in uscita'**
  String get csvTransferOut;

  /// No description provided for @csvTransferIn.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento in entrata'**
  String get csvTransferIn;

  /// No description provided for @csvTotalSymbol.
  ///
  /// In it, this message translates to:
  /// **'Totale ({symbol})'**
  String csvTotalSymbol(Object symbol);

  /// No description provided for @csvShareOf.
  ///
  /// In it, this message translates to:
  /// **'% sulle {noun}'**
  String csvShareOf(Object noun);

  /// No description provided for @csvAverageAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo medio ({symbol})'**
  String csvAverageAmount(Object symbol);

  /// No description provided for @reportFileName.
  ///
  /// In it, this message translates to:
  /// **'report_finanze'**
  String get reportFileName;

  /// No description provided for @transactionsFileName.
  ///
  /// In it, this message translates to:
  /// **'movimenti'**
  String get transactionsFileName;

  /// No description provided for @everyDay.
  ///
  /// In it, this message translates to:
  /// **'Ogni giorno'**
  String get everyDay;

  /// No description provided for @backupNotFinancee.
  ///
  /// In it, this message translates to:
  /// **'Il file non è un backup di Financee.'**
  String get backupNotFinancee;

  /// No description provided for @backupDamaged.
  ///
  /// In it, this message translates to:
  /// **'Il backup è incompleto o danneggiato.'**
  String get backupDamaged;

  /// No description provided for @backupTooNew.
  ///
  /// In it, this message translates to:
  /// **'Il backup è stato creato con una versione più recente di Financee: aggiorna l\'app per ripristinarlo.'**
  String get backupTooNew;

  /// No description provided for @backupNoAccounts.
  ///
  /// In it, this message translates to:
  /// **'Il backup non contiene nessun conto.'**
  String get backupNoAccounts;

  /// No description provided for @backupInvalidRefs.
  ///
  /// In it, this message translates to:
  /// **'Il backup contiene {count} riferimenti non validi: nessun dato è stato modificato.'**
  String backupInvalidRefs(Object count);

  /// No description provided for @backupFailed.
  ///
  /// In it, this message translates to:
  /// **'Backup non riuscito: {error}'**
  String backupFailed(Object error);

  /// No description provided for @backup.
  ///
  /// In it, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupCardSubtitle.
  ///
  /// In it, this message translates to:
  /// **'I dati sono salvati solo su questo dispositivo (sul web, in questo browser): un backup li mette al sicuro'**
  String get backupCardSubtitle;

  /// No description provided for @noBackupYet.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora fatto un backup'**
  String get noBackupYet;

  /// No description provided for @lastBackupOn.
  ///
  /// In it, this message translates to:
  /// **'Ultimo backup il {date}'**
  String lastBackupOn(Object date);

  /// No description provided for @exportBackup.
  ///
  /// In it, this message translates to:
  /// **'Esporta backup'**
  String get exportBackup;

  /// No description provided for @exportBackupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Un file .json con conti, movimenti, categorie, debiti e obiettivi: conservalo su Drive, sul PC o su una chiavetta'**
  String get exportBackupSubtitle;

  /// No description provided for @restoreFromBackup.
  ///
  /// In it, this message translates to:
  /// **'Ripristina da un backup'**
  String get restoreFromBackup;

  /// No description provided for @restoreFromBackupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sostituisce tutti i dati con quelli del file, dopo un\'anteprima'**
  String get restoreFromBackupSubtitle;

  /// No description provided for @includeAttachments.
  ///
  /// In it, this message translates to:
  /// **'Includi gli allegati'**
  String get includeAttachments;

  /// No description provided for @attachmentsSize.
  ///
  /// In it, this message translates to:
  /// **'{attachments}, {size}{note}'**
  String attachmentsSize(Object attachments, Object size, Object note);

  /// No description provided for @attachmentOne.
  ///
  /// In it, this message translates to:
  /// **'allegato'**
  String get attachmentOne;

  /// No description provided for @attachmentMany.
  ///
  /// In it, this message translates to:
  /// **'allegati'**
  String get attachmentMany;

  /// No description provided for @withoutRestoreNoAttachments.
  ///
  /// In it, this message translates to:
  /// **': senza, il ripristino non li riporta'**
  String get withoutRestoreNoAttachments;

  /// No description provided for @autoBackup.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico'**
  String get autoBackup;

  /// No description provided for @autoBackupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ad ogni apertura dell\'app, se è ora, salva da solo in {location}'**
  String autoBackupSubtitle(Object location);

  /// No description provided for @howOften.
  ///
  /// In it, this message translates to:
  /// **'Ogni quanto'**
  String get howOften;

  /// No description provided for @keepYourDataSafe.
  ///
  /// In it, this message translates to:
  /// **'Metti al sicuro i tuoi dati'**
  String get keepYourDataSafe;

  /// No description provided for @timeForNewBackup.
  ///
  /// In it, this message translates to:
  /// **'È ora di un nuovo backup'**
  String get timeForNewBackup;

  /// No description provided for @backupReminderFirst.
  ///
  /// In it, this message translates to:
  /// **'I dati sono salvati solo su questo dispositivo: se svuoti il browser o cambi telefono li perdi. Esporta un backup e conservalo al sicuro.'**
  String get backupReminderFirst;

  /// No description provided for @backupReminderAgain.
  ///
  /// In it, this message translates to:
  /// **'L\'ultimo backup è del {date}. Esportane uno nuovo per non perdere i movimenti registrati da allora.'**
  String backupReminderAgain(Object date);

  /// No description provided for @later.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get later;

  /// No description provided for @financeeBackup.
  ///
  /// In it, this message translates to:
  /// **'Backup di Financee'**
  String get financeeBackup;

  /// No description provided for @cannotReadFile.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere il file: {error}'**
  String cannotReadFile(Object error);

  /// No description provided for @replaceAllDataQ.
  ///
  /// In it, this message translates to:
  /// **'Sostituire tutti i dati?'**
  String get replaceAllDataQ;

  /// No description provided for @replaceAllDataMessage.
  ///
  /// In it, this message translates to:
  /// **'Conti, movimenti, trasferimenti, categorie, debiti e obiettivi attuali verranno sostituiti da quelli del backup del {date}.{after}'**
  String replaceAllDataMessage(Object date, Object after);

  /// No description provided for @currentBackupFirst.
  ///
  /// In it, this message translates to:
  /// **' Prima verrà scaricato un backup dei dati attuali.'**
  String get currentBackupFirst;

  /// No description provided for @currentDataUnrecoverable.
  ///
  /// In it, this message translates to:
  /// **' I dati attuali non si potranno recuperare.'**
  String get currentDataUnrecoverable;

  /// No description provided for @replaceData.
  ///
  /// In it, this message translates to:
  /// **'Sostituisci i dati'**
  String get replaceData;

  /// No description provided for @currentBackupNotSaved.
  ///
  /// In it, this message translates to:
  /// **'Il backup dei dati attuali non è stato salvato: ripristino annullato, nessun dato è stato modificato.'**
  String get currentBackupNotSaved;

  /// No description provided for @restoreFailed.
  ///
  /// In it, this message translates to:
  /// **'Ripristino non riuscito, nessun dato è stato modificato: {error}'**
  String restoreFailed(Object error);

  /// No description provided for @chooseBackup.
  ///
  /// In it, this message translates to:
  /// **'Scegli un backup'**
  String get chooseBackup;

  /// No description provided for @chooseBackupMessage.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un file financee-backup-….json creato con \"Esporta backup\". Prima di sostituire i dati vedrai cosa contiene.'**
  String get chooseBackupMessage;

  /// No description provided for @chooseFile.
  ///
  /// In it, this message translates to:
  /// **'Scegli il file'**
  String get chooseFile;

  /// No description provided for @allDataReplaced.
  ///
  /// In it, this message translates to:
  /// **'Tutti i dati attuali verranno sostituiti da quelli del backup: non si aggiungono, li rimpiazzano.'**
  String get allDataReplaced;

  /// No description provided for @downloadCurrentFirst.
  ///
  /// In it, this message translates to:
  /// **'Prima scarica un backup dei dati attuali'**
  String get downloadCurrentFirst;

  /// No description provided for @downloadCurrentFirstSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Così puoi tornare indietro se hai scelto il file sbagliato'**
  String get downloadCurrentFirstSubtitle;

  /// No description provided for @restoreTheBackup.
  ///
  /// In it, this message translates to:
  /// **'Ripristina il backup'**
  String get restoreTheBackup;

  /// No description provided for @createdOnAt.
  ///
  /// In it, this message translates to:
  /// **'Creato il {date} alle {time}'**
  String createdOnAt(Object date, Object time);

  /// No description provided for @changeAction.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get changeAction;

  /// No description provided for @categoryOne.
  ///
  /// In it, this message translates to:
  /// **'categoria'**
  String get categoryOne;

  /// No description provided for @categoryMany.
  ///
  /// In it, this message translates to:
  /// **'categorie'**
  String get categoryMany;

  /// No description provided for @debtOne.
  ///
  /// In it, this message translates to:
  /// **'debito'**
  String get debtOne;

  /// No description provided for @debtMany.
  ///
  /// In it, this message translates to:
  /// **'debiti'**
  String get debtMany;

  /// No description provided for @goalOne.
  ///
  /// In it, this message translates to:
  /// **'obiettivo'**
  String get goalOne;

  /// No description provided for @goalMany.
  ///
  /// In it, this message translates to:
  /// **'obiettivi'**
  String get goalMany;

  /// No description provided for @recurringExpenseOne.
  ///
  /// In it, this message translates to:
  /// **'spesa ricorrente'**
  String get recurringExpenseOne;

  /// No description provided for @recurringExpenseMany.
  ///
  /// In it, this message translates to:
  /// **'spese ricorrenti'**
  String get recurringExpenseMany;

  /// No description provided for @noTransactionsInBackup.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento nel backup.'**
  String get noTransactionsInBackup;

  /// No description provided for @transactionsFromTo.
  ///
  /// In it, this message translates to:
  /// **'Movimenti dal {from} al {to}.'**
  String transactionsFromTo(Object from, Object to);

  /// No description provided for @nowInApp.
  ///
  /// In it, this message translates to:
  /// **'Ora nell\'app: {accounts} e {transactions}.'**
  String nowInApp(Object accounts, Object transactions);

  /// No description provided for @backupNoAttachmentsOne.
  ///
  /// In it, this message translates to:
  /// **'Il backup non contiene allegati: quello attuale verrà eliminato.'**
  String get backupNoAttachmentsOne;

  /// No description provided for @backupNoAttachmentsMany.
  ///
  /// In it, this message translates to:
  /// **'Il backup non contiene allegati: i {count} attuali verranno eliminati.'**
  String backupNoAttachmentsMany(Object count);

  /// No description provided for @backupRestored.
  ///
  /// In it, this message translates to:
  /// **'Backup ripristinato'**
  String get backupRestored;

  /// No description provided for @backupRestoredMessage.
  ///
  /// In it, this message translates to:
  /// **'Ora l\'app contiene i dati del {date}: {accounts}, {transactions} e {transfers}.'**
  String backupRestoredMessage(
    Object date,
    Object accounts,
    Object transactions,
    Object transfers,
  );

  /// No description provided for @done.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get done;

  /// No description provided for @autoBackupLocationAndroid.
  ///
  /// In it, this message translates to:
  /// **'Download → {folder}'**
  String autoBackupLocationAndroid(Object folder);

  /// No description provided for @autoBackupLocationIos.
  ///
  /// In it, this message translates to:
  /// **'app File → Su iPhone/iPad → {folder}'**
  String autoBackupLocationIos(Object folder);

  /// No description provided for @autoBackupSavedIn.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico salvato in {folder}'**
  String autoBackupSavedIn(Object folder);

  /// No description provided for @autoBackupNeedsAndroid10.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico non riuscito (serve Android 10 o più recente)'**
  String get autoBackupNeedsAndroid10;

  /// No description provided for @autoBackupFailed.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico non riuscito: {error}'**
  String autoBackupFailed(Object error);

  /// No description provided for @notAvailableOnWeb.
  ///
  /// In it, this message translates to:
  /// **'Non disponibile sul web'**
  String get notAvailableOnWeb;

  /// No description provided for @attachPdf.
  ///
  /// In it, this message translates to:
  /// **'Allega un PDF'**
  String get attachPdf;

  /// No description provided for @upTo.
  ///
  /// In it, this message translates to:
  /// **'Fino a {size}'**
  String upTo(Object size);

  /// No description provided for @cannotOpenFile.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il file: {error}'**
  String cannotOpenFile(Object error);

  /// No description provided for @fileTooBigOne.
  ///
  /// In it, this message translates to:
  /// **'Un file supera {size}: non allegato.'**
  String fileTooBigOne(Object size);

  /// No description provided for @filesTooBig.
  ///
  /// In it, this message translates to:
  /// **'{count} file superano {size}: non allegati.'**
  String filesTooBig(Object count, Object size);

  /// No description provided for @attachmentNamed.
  ///
  /// In it, this message translates to:
  /// **'Allegato {name}'**
  String attachmentNamed(Object name);

  /// No description provided for @removeAttachment.
  ///
  /// In it, this message translates to:
  /// **'Togli allegato'**
  String get removeAttachment;

  /// No description provided for @download.
  ///
  /// In it, this message translates to:
  /// **'Scarica'**
  String get download;

  /// No description provided for @share.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get share;

  /// No description provided for @errorMessage.
  ///
  /// In it, this message translates to:
  /// **'Errore: {error}'**
  String errorMessage(Object error);

  /// No description provided for @attachmentGone.
  ///
  /// In it, this message translates to:
  /// **'L\'allegato non c\'è più.'**
  String get attachmentGone;

  /// No description provided for @previewNotAvailable.
  ///
  /// In it, this message translates to:
  /// **'Anteprima non disponibile'**
  String get previewNotAvailable;

  /// No description provided for @downloadPdf.
  ///
  /// In it, this message translates to:
  /// **'Scarica il PDF'**
  String get downloadPdf;

  /// No description provided for @openPdf.
  ///
  /// In it, this message translates to:
  /// **'Apri il PDF'**
  String get openPdf;

  /// No description provided for @contractPermanent.
  ///
  /// In it, this message translates to:
  /// **'Tempo indeterminato'**
  String get contractPermanent;

  /// No description provided for @contractFixedTerm.
  ///
  /// In it, this message translates to:
  /// **'Tempo determinato'**
  String get contractFixedTerm;

  /// No description provided for @contractApprenticeship.
  ///
  /// In it, this message translates to:
  /// **'Apprendistato'**
  String get contractApprenticeship;

  /// No description provided for @other.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get other;

  /// No description provided for @itemBasePay.
  ///
  /// In it, this message translates to:
  /// **'Paga base'**
  String get itemBasePay;

  /// No description provided for @itemContingency.
  ///
  /// In it, this message translates to:
  /// **'Contingenza'**
  String get itemContingency;

  /// No description provided for @itemSuperminimum.
  ///
  /// In it, this message translates to:
  /// **'Superminimo'**
  String get itemSuperminimum;

  /// No description provided for @itemSeniority.
  ///
  /// In it, this message translates to:
  /// **'Scatti di anzianità'**
  String get itemSeniority;

  /// No description provided for @itemOtherFixed.
  ///
  /// In it, this message translates to:
  /// **'Altra voce fissa'**
  String get itemOtherFixed;

  /// No description provided for @itemBonus.
  ///
  /// In it, this message translates to:
  /// **'Bonus'**
  String get itemBonus;

  /// No description provided for @itemPerformanceBonus.
  ///
  /// In it, this message translates to:
  /// **'Premio di risultato'**
  String get itemPerformanceBonus;

  /// No description provided for @itemWelfare.
  ///
  /// In it, this message translates to:
  /// **'Welfare aziendale'**
  String get itemWelfare;

  /// No description provided for @itemFringeBenefit.
  ///
  /// In it, this message translates to:
  /// **'Fringe benefit'**
  String get itemFringeBenefit;

  /// No description provided for @itemCompanyCar.
  ///
  /// In it, this message translates to:
  /// **'Auto aziendale'**
  String get itemCompanyCar;

  /// No description provided for @itemPensionFund.
  ///
  /// In it, this message translates to:
  /// **'Fondo pensione (azienda)'**
  String get itemPensionFund;

  /// No description provided for @itemInsurance.
  ///
  /// In it, this message translates to:
  /// **'Assicurazioni'**
  String get itemInsurance;

  /// No description provided for @itemOvertime.
  ///
  /// In it, this message translates to:
  /// **'Straordinari medi'**
  String get itemOvertime;

  /// No description provided for @hintBasePay.
  ///
  /// In it, this message translates to:
  /// **'Minimo tabellare del CCNL per il tuo livello.'**
  String get hintBasePay;

  /// No description provided for @hintContingency.
  ///
  /// In it, this message translates to:
  /// **'Indennità di contingenza ed EDR.'**
  String get hintContingency;

  /// No description provided for @hintSuperminimum.
  ///
  /// In it, this message translates to:
  /// **'Parte concordata con l\'azienda oltre il minimo del contratto.'**
  String get hintSuperminimum;

  /// No description provided for @hintSeniority.
  ///
  /// In it, this message translates to:
  /// **'Gli aumenti maturati con l\'anzianità.'**
  String get hintSeniority;

  /// No description provided for @hintOtherFixed.
  ///
  /// In it, this message translates to:
  /// **'Altre voci fisse in busta paga (indennità di funzione…).'**
  String get hintOtherFixed;

  /// No description provided for @hintBonus.
  ///
  /// In it, this message translates to:
  /// **'Bonus e una tantum, al lordo.'**
  String get hintBonus;

  /// No description provided for @hintPerformanceBonus.
  ///
  /// In it, this message translates to:
  /// **'Premio di produttività, spesso detassato.'**
  String get hintPerformanceBonus;

  /// No description provided for @hintMealVouchers.
  ///
  /// In it, this message translates to:
  /// **'Valore dei buoni pasto ricevuti in un anno.'**
  String get hintMealVouchers;

  /// No description provided for @hintWelfare.
  ///
  /// In it, this message translates to:
  /// **'Credito welfare da spendere in servizi e rimborsi.'**
  String get hintWelfare;

  /// No description provided for @hintFringeBenefit.
  ///
  /// In it, this message translates to:
  /// **'Beni e servizi pagati dall\'azienda (bollette, affitto…).'**
  String get hintFringeBenefit;

  /// No description provided for @hintCompanyCar.
  ///
  /// In it, this message translates to:
  /// **'Valore dell\'auto aziendale a uso promiscuo.'**
  String get hintCompanyCar;

  /// No description provided for @hintPensionFund.
  ///
  /// In it, this message translates to:
  /// **'Contributo dell\'azienda al fondo pensione.'**
  String get hintPensionFund;

  /// No description provided for @hintInsurance.
  ///
  /// In it, this message translates to:
  /// **'Polizze sanitarie, vita o infortuni.'**
  String get hintInsurance;

  /// No description provided for @hintOvertime.
  ///
  /// In it, this message translates to:
  /// **'Quanto prendi in media di straordinari.'**
  String get hintOvertime;

  /// No description provided for @hintOtherBenefit.
  ///
  /// In it, this message translates to:
  /// **'Qualsiasi altro beneficio.'**
  String get hintOtherBenefit;

  /// No description provided for @perPaymentLabel.
  ///
  /// In it, this message translates to:
  /// **'A mensilità'**
  String get perPaymentLabel;

  /// No description provided for @perYearLabel.
  ///
  /// In it, this message translates to:
  /// **'All\'anno'**
  String get perYearLabel;

  /// No description provided for @perPaymentSuffix.
  ///
  /// In it, this message translates to:
  /// **'a mensilità'**
  String get perPaymentSuffix;

  /// No description provided for @perMonthSuffix.
  ///
  /// In it, this message translates to:
  /// **'al mese'**
  String get perMonthSuffix;

  /// No description provided for @perYearSuffix.
  ///
  /// In it, this message translates to:
  /// **'all\'anno'**
  String get perYearSuffix;

  /// No description provided for @ccnlNamed.
  ///
  /// In it, this message translates to:
  /// **'CCNL {name}'**
  String ccnlNamed(Object name);

  /// No description provided for @levelNamed.
  ///
  /// In it, this message translates to:
  /// **'livello {name}'**
  String levelNamed(Object name);

  /// No description provided for @myContract.
  ///
  /// In it, this message translates to:
  /// **'Il mio contratto'**
  String get myContract;

  /// No description provided for @regionBolzano.
  ///
  /// In it, this message translates to:
  /// **'Provincia di Bolzano'**
  String get regionBolzano;

  /// No description provided for @regionTrento.
  ///
  /// In it, this message translates to:
  /// **'Provincia di Trento'**
  String get regionTrento;

  /// No description provided for @regionAosta.
  ///
  /// In it, this message translates to:
  /// **'Valle d\'Aosta'**
  String get regionAosta;

  /// No description provided for @regionLombardia.
  ///
  /// In it, this message translates to:
  /// **'Lombardia'**
  String get regionLombardia;

  /// No description provided for @regionPiemonte.
  ///
  /// In it, this message translates to:
  /// **'Piemonte'**
  String get regionPiemonte;

  /// No description provided for @regionPuglia.
  ///
  /// In it, this message translates to:
  /// **'Puglia'**
  String get regionPuglia;

  /// No description provided for @regionSardegna.
  ///
  /// In it, this message translates to:
  /// **'Sardegna'**
  String get regionSardegna;

  /// No description provided for @regionSicilia.
  ///
  /// In it, this message translates to:
  /// **'Sicilia'**
  String get regionSicilia;

  /// No description provided for @regionToscana.
  ///
  /// In it, this message translates to:
  /// **'Toscana'**
  String get regionToscana;

  /// No description provided for @netGross.
  ///
  /// In it, this message translates to:
  /// **'Lordo in denaro'**
  String get netGross;

  /// No description provided for @netInps.
  ///
  /// In it, this message translates to:
  /// **'Contributi INPS'**
  String get netInps;

  /// No description provided for @netIrpef.
  ///
  /// In it, this message translates to:
  /// **'IRPEF'**
  String get netIrpef;

  /// No description provided for @netRegional.
  ///
  /// In it, this message translates to:
  /// **'Addizionale regionale'**
  String get netRegional;

  /// No description provided for @netMunicipal.
  ///
  /// In it, this message translates to:
  /// **'Addizionale comunale'**
  String get netMunicipal;

  /// No description provided for @netSubstitute.
  ///
  /// In it, this message translates to:
  /// **'Imposta sul premio di risultato'**
  String get netSubstitute;

  /// No description provided for @netCuneo.
  ///
  /// In it, this message translates to:
  /// **'Taglio del cuneo fiscale'**
  String get netCuneo;

  /// No description provided for @netIntegrativo.
  ///
  /// In it, this message translates to:
  /// **'Trattamento integrativo'**
  String get netIntegrativo;

  /// No description provided for @newItem.
  ///
  /// In it, this message translates to:
  /// **'Nuova voce'**
  String get newItem;

  /// No description provided for @editItem.
  ///
  /// In it, this message translates to:
  /// **'Modifica voce'**
  String get editItem;

  /// No description provided for @fixedItemsRal.
  ///
  /// In it, this message translates to:
  /// **'Voci fisse (RAL)'**
  String get fixedItemsRal;

  /// No description provided for @variablesAndBenefitsRat.
  ///
  /// In it, this message translates to:
  /// **'Variabili e benefit (RAT)'**
  String get variablesAndBenefitsRat;

  /// No description provided for @grossAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo lordo'**
  String get grossAmount;

  /// No description provided for @useVouchersLast12Months.
  ///
  /// In it, this message translates to:
  /// **'Usa i buoni ricevuti negli ultimi 12 mesi: {amount}'**
  String useVouchersLast12Months(Object amount);

  /// No description provided for @perPaymentHelp.
  ///
  /// In it, this message translates to:
  /// **'L\'importo di una mensilità: si moltiplica per le mensilità (13ª e 14ª comprese).'**
  String get perPaymentHelp;

  /// No description provided for @perMonthHelp.
  ///
  /// In it, this message translates to:
  /// **'L\'importo di un mese: si moltiplica per 12.'**
  String get perMonthHelp;

  /// No description provided for @perYearHelp.
  ///
  /// In it, this message translates to:
  /// **'Il totale di un anno.'**
  String get perYearHelp;

  /// No description provided for @descriptionOptional.
  ///
  /// In it, this message translates to:
  /// **'Descrizione (facoltativa)'**
  String get descriptionOptional;

  /// No description provided for @addItem.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi voce'**
  String get addItem;

  /// No description provided for @saveItem.
  ///
  /// In it, this message translates to:
  /// **'Salva voce'**
  String get saveItem;

  /// No description provided for @deleteProfileQ.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo profilo?'**
  String get deleteProfileQ;

  /// No description provided for @deleteProfileMessage.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\", in vigore dal {date}, e le sue voci. I movimenti non cambiano.'**
  String deleteProfileMessage(Object title, Object date);

  /// No description provided for @salary.
  ///
  /// In it, this message translates to:
  /// **'Stipendio'**
  String get salary;

  /// No description provided for @newProfile.
  ///
  /// In it, this message translates to:
  /// **'Nuovo profilo'**
  String get newProfile;

  /// No description provided for @ralAndRat.
  ///
  /// In it, this message translates to:
  /// **'RAL e RAT'**
  String get ralAndRat;

  /// No description provided for @salaryEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo contratto e le voci della busta paga: vedrai la retribuzione annua lorda (RAL), quella totale con bonus e benefit (RAT) e come cambiano nel tempo.'**
  String get salaryEmptyMessage;

  /// No description provided for @createProfile.
  ///
  /// In it, this message translates to:
  /// **'Crea il profilo'**
  String get createProfile;

  /// No description provided for @noFixedItems.
  ///
  /// In it, this message translates to:
  /// **'Nessuna voce fissa: aggiungi paga base, contingenza, superminimo…'**
  String get noFixedItems;

  /// No description provided for @variablesAndBenefits.
  ///
  /// In it, this message translates to:
  /// **'Variabili e benefit'**
  String get variablesAndBenefits;

  /// No description provided for @extrasEmptyText.
  ///
  /// In it, this message translates to:
  /// **'Bonus, premi, buoni pasto, welfare e benefit si aggiungono alla RAL per la RAT.'**
  String get extrasEmptyText;

  /// No description provided for @monthlyPaymentsCount.
  ///
  /// In it, this message translates to:
  /// **'{count} mensilità'**
  String monthlyPaymentsCount(Object count);

  /// No description provided for @partTimePercent.
  ///
  /// In it, this message translates to:
  /// **'part-time {percent}%'**
  String partTimePercent(Object percent);

  /// No description provided for @hoursPerWeek.
  ///
  /// In it, this message translates to:
  /// **'{count} ore a settimana'**
  String hoursPerWeek(Object count);

  /// No description provided for @fromDatePrevious.
  ///
  /// In it, this message translates to:
  /// **'Dal {date} (precedente)'**
  String fromDatePrevious(Object date);

  /// No description provided for @validFromDate.
  ///
  /// In it, this message translates to:
  /// **'In vigore dal {date}'**
  String validFromDate(Object date);

  /// No description provided for @fromDateCurrent.
  ///
  /// In it, this message translates to:
  /// **'Dal {date}{current}'**
  String fromDateCurrent(Object date, Object current);

  /// No description provided for @inForceSuffix.
  ///
  /// In it, this message translates to:
  /// **' · in vigore'**
  String get inForceSuffix;

  /// No description provided for @fromDate.
  ///
  /// In it, this message translates to:
  /// **'Dal {date}'**
  String fromDate(Object date);

  /// No description provided for @editProfile.
  ///
  /// In it, this message translates to:
  /// **'Modifica profilo'**
  String get editProfile;

  /// No description provided for @deleteProfile.
  ///
  /// In it, this message translates to:
  /// **'Elimina profilo'**
  String get deleteProfile;

  /// No description provided for @ralRatTooltip.
  ///
  /// In it, this message translates to:
  /// **'{label} {amount}'**
  String ralRatTooltip(Object label, Object amount);

  /// No description provided for @ralShort.
  ///
  /// In it, this message translates to:
  /// **'RAL'**
  String get ralShort;

  /// No description provided for @ratShort.
  ///
  /// In it, this message translates to:
  /// **'RAT'**
  String get ratShort;

  /// No description provided for @monthlyGross.
  ///
  /// In it, this message translates to:
  /// **'Lordo mensile'**
  String get monthlyGross;

  /// No description provided for @fullTimeRal.
  ///
  /// In it, this message translates to:
  /// **'RAL a tempo pieno'**
  String get fullTimeRal;

  /// No description provided for @seniority.
  ///
  /// In it, this message translates to:
  /// **'Anzianità: {years} (assunzione il {date})'**
  String seniority(Object years, Object date);

  /// No description provided for @lessThanAYear.
  ///
  /// In it, this message translates to:
  /// **'meno di un anno'**
  String get lessThanAYear;

  /// No description provided for @yearOne.
  ///
  /// In it, this message translates to:
  /// **'anno'**
  String get yearOne;

  /// No description provided for @yearMany.
  ///
  /// In it, this message translates to:
  /// **'anni'**
  String get yearMany;

  /// No description provided for @ralChangeVsPrevious.
  ///
  /// In it, this message translates to:
  /// **'RAL {change} rispetto al profilo precedente'**
  String ralChangeVsPrevious(Object change);

  /// No description provided for @ratComposition.
  ///
  /// In it, this message translates to:
  /// **'Composizione della RAT'**
  String get ratComposition;

  /// No description provided for @ralShareOfRat.
  ///
  /// In it, this message translates to:
  /// **'La RAL vale il {percent} della RAT'**
  String ralShareOfRat(Object percent);

  /// No description provided for @yearlyValues.
  ///
  /// In it, this message translates to:
  /// **'Valori all\'anno'**
  String get yearlyValues;

  /// No description provided for @totalPerYear.
  ///
  /// In it, this message translates to:
  /// **'Totale {amount} all\'anno'**
  String totalPerYear(Object amount);

  /// No description provided for @history.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get history;

  /// No description provided for @historySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Aumenti, cambi di livello e di lavoro'**
  String get historySubtitle;

  /// No description provided for @regionNotSet.
  ///
  /// In it, this message translates to:
  /// **'regione non indicata'**
  String get regionNotSet;

  /// No description provided for @netShort.
  ///
  /// In it, this message translates to:
  /// **'Netto'**
  String get netShort;

  /// No description provided for @surtaxes.
  ///
  /// In it, this message translates to:
  /// **'Addizionali'**
  String get surtaxes;

  /// No description provided for @employmentDeductionLine.
  ///
  /// In it, this message translates to:
  /// **'Detrazione per lavoro dipendente: {amount}'**
  String employmentDeductionLine(Object amount);

  /// No description provided for @familyDeductionLine.
  ///
  /// In it, this message translates to:
  /// **'Detrazioni per familiari a carico: {amount}'**
  String familyDeductionLine(Object amount);

  /// No description provided for @cuneoDeductionLine.
  ///
  /// In it, this message translates to:
  /// **'Detrazione aggiuntiva del cuneo fiscale: {amount}'**
  String cuneoDeductionLine(Object amount);

  /// No description provided for @taxableFringeLine.
  ///
  /// In it, this message translates to:
  /// **'Fringe benefit oltre la soglia, tassati: {amount}'**
  String taxableFringeLine(Object amount);

  /// No description provided for @exemptBenefitsLine.
  ///
  /// In it, this message translates to:
  /// **'Benefit esenti, non in denaro: {amount}'**
  String exemptBenefitsLine(Object amount);

  /// No description provided for @estimatedNet.
  ///
  /// In it, this message translates to:
  /// **'Netto stimato'**
  String get estimatedNet;

  /// No description provided for @taxRulesRegion.
  ///
  /// In it, this message translates to:
  /// **'Regole fiscali {year} · {region}'**
  String taxRulesRegion(Object year, Object region);

  /// No description provided for @taxData.
  ///
  /// In it, this message translates to:
  /// **'Dati fiscali'**
  String get taxData;

  /// No description provided for @netPerPayment.
  ///
  /// In it, this message translates to:
  /// **'Netto per mensilità'**
  String get netPerPayment;

  /// No description provided for @netPerYear.
  ///
  /// In it, this message translates to:
  /// **'Netto all\'anno'**
  String get netPerYear;

  /// No description provided for @netSummary.
  ///
  /// In it, this message translates to:
  /// **'{payments} mensilità con le voci fisse; in media {monthly} al mese con bonus e premi. Ti resta il {ratio} del lordo, aliquota IRPEF marginale {marginal}.'**
  String netSummary(
    Object payments,
    Object monthly,
    Object ratio,
    Object marginal,
  );

  /// No description provided for @netDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Stima su un anno intero di lavoro, a regime: le addizionali in busta paga sono quelle dell\'anno prima, trattenute da marzo a novembre, e la tredicesima ha meno detrazioni. Non considera altri redditi, oneri detraibili (spese mediche, mutuo…) né la tassazione agevolata degli aumenti contrattuali.'**
  String get netDisclaimer;

  /// No description provided for @salariesReceived.
  ///
  /// In it, this message translates to:
  /// **'Stipendi ricevuti'**
  String get salariesReceived;

  /// No description provided for @recordSalaryAsIncome.
  ///
  /// In it, this message translates to:
  /// **'Registra lo stipendio come entrata nella categoria \"Stipendio\" per confrontarlo con il netto stimato.'**
  String get recordSalaryAsIncome;

  /// No description provided for @last12MonthsSalaryCategory.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 12 mesi, dalla categoria Stipendio'**
  String get last12MonthsSalaryCategory;

  /// No description provided for @received.
  ///
  /// In it, this message translates to:
  /// **'Ricevuto'**
  String get received;

  /// No description provided for @averageReceivedPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Media al mese ricevuta'**
  String get averageReceivedPerMonth;

  /// No description provided for @estimatedNetPerPayment.
  ///
  /// In it, this message translates to:
  /// **'Netto stimato per mensilità'**
  String get estimatedNetPerPayment;

  /// No description provided for @inLineWithEstimate.
  ///
  /// In it, this message translates to:
  /// **'In linea con la stima.'**
  String get inLineWithEstimate;

  /// No description provided for @receivedMoreThanEstimate.
  ///
  /// In it, this message translates to:
  /// **'Ricevi in media il {percent} in più della stima: straordinari, rimborsi o detrazioni non inserite?'**
  String receivedMoreThanEstimate(Object percent);

  /// No description provided for @receivedLessThanEstimate.
  ///
  /// In it, this message translates to:
  /// **'Ricevi in media il {percent} in meno della stima: addizionali dell\'anno prima, trattenute o voci mancanti?'**
  String receivedLessThanEstimate(Object percent);

  /// No description provided for @extraMonthsExcluded.
  ///
  /// In it, this message translates to:
  /// **'I mesi con tredicesima o quattordicesima non entrano nella media.'**
  String get extraMonthsExcluded;

  /// No description provided for @whenHired.
  ///
  /// In it, this message translates to:
  /// **'Quando sei stato assunto?'**
  String get whenHired;

  /// No description provided for @validFromWhen.
  ///
  /// In it, this message translates to:
  /// **'Da quando vale?'**
  String get validFromWhen;

  /// No description provided for @between1And100.
  ///
  /// In it, this message translates to:
  /// **'Tra 1 e 100'**
  String get between1And100;

  /// No description provided for @between0And1Percent.
  ///
  /// In it, this message translates to:
  /// **'Tra 0 e 1%'**
  String get between0And1Percent;

  /// No description provided for @between0And15Percent.
  ///
  /// In it, this message translates to:
  /// **'Tra 0 e 15%'**
  String get between0And15Percent;

  /// No description provided for @toEstimateNet.
  ///
  /// In it, this message translates to:
  /// **'Per stimare il netto in busta paga'**
  String get toEstimateNet;

  /// No description provided for @regionOfResidence.
  ///
  /// In it, this message translates to:
  /// **'Regione di residenza'**
  String get regionOfResidence;

  /// No description provided for @forRegionalSurtax.
  ///
  /// In it, this message translates to:
  /// **'Per l\'addizionale regionale'**
  String get forRegionalSurtax;

  /// No description provided for @regionNotSetBaseRate.
  ///
  /// In it, this message translates to:
  /// **'Non indicata (aliquota base 1,23%)'**
  String get regionNotSetBaseRate;

  /// No description provided for @usuallyBetween.
  ///
  /// In it, this message translates to:
  /// **'Di solito tra 0 e 0,8%'**
  String get usuallyBetween;

  /// No description provided for @exemptionUpTo.
  ///
  /// In it, this message translates to:
  /// **'Esenzione fino a'**
  String get exemptionUpTo;

  /// No description provided for @optionalFeminine.
  ///
  /// In it, this message translates to:
  /// **'Facoltativa'**
  String get optionalFeminine;

  /// No description provided for @employeeInps.
  ///
  /// In it, this message translates to:
  /// **'Contributi INPS a tuo carico'**
  String get employeeInps;

  /// No description provided for @inpsDefaultHelp.
  ///
  /// In it, this message translates to:
  /// **'Vuoto = {rate}% ({who})'**
  String inpsDefaultHelp(Object rate, Object who);

  /// No description provided for @apprentices.
  ///
  /// In it, this message translates to:
  /// **'apprendisti'**
  String get apprentices;

  /// No description provided for @mostContracts.
  ///
  /// In it, this message translates to:
  /// **'la maggior parte dei contratti'**
  String get mostContracts;

  /// No description provided for @dependants.
  ///
  /// In it, this message translates to:
  /// **'Familiari a carico'**
  String get dependants;

  /// No description provided for @dependentSpouse.
  ///
  /// In it, this message translates to:
  /// **'Coniuge a carico'**
  String get dependentSpouse;

  /// No description provided for @childrenUnder21.
  ///
  /// In it, this message translates to:
  /// **'Figli sotto i 21 anni'**
  String get childrenUnder21;

  /// No description provided for @childrenUnder21Hint.
  ///
  /// In it, this message translates to:
  /// **'Niente detrazione (c\'è l\'assegno unico), ma alzano la soglia dei fringe benefit'**
  String get childrenUnder21Hint;

  /// No description provided for @children21To29.
  ///
  /// In it, this message translates to:
  /// **'Figli dai 21 ai 29 anni'**
  String get children21To29;

  /// No description provided for @otherDependants.
  ///
  /// In it, this message translates to:
  /// **'Altri familiari'**
  String get otherDependants;

  /// No description provided for @parentsGrandparents.
  ///
  /// In it, this message translates to:
  /// **'Genitori o nonni conviventi'**
  String get parentsGrandparents;

  /// No description provided for @dependantIncomeLimit.
  ///
  /// In it, this message translates to:
  /// **'A carico: reddito fino a 2.840,51 € all\'anno (4.000 € per i figli fino a 24 anni).'**
  String get dependantIncomeLimit;

  /// No description provided for @detaxedPerformanceBonus.
  ///
  /// In it, this message translates to:
  /// **'Premio di risultato detassato'**
  String get detaxedPerformanceBonus;

  /// No description provided for @detaxedPerformanceBonusHelp.
  ///
  /// In it, this message translates to:
  /// **'Imposta sostitutiva dell\'1% fino a 5.000 €, se c\'è l\'accordo aziendale'**
  String get detaxedPerformanceBonusHelp;

  /// No description provided for @addFixedItemsHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi paga base, contingenza, superminimo…'**
  String get addFixedItemsHint;

  /// No description provided for @addExtrasHint.
  ///
  /// In it, this message translates to:
  /// **'Bonus, premi, buoni pasto, welfare, benefit…'**
  String get addExtrasHint;

  /// No description provided for @amountPerYearSuffix.
  ///
  /// In it, this message translates to:
  /// **' · {amount} all\'anno'**
  String amountPerYearSuffix(Object amount);

  /// No description provided for @deleteItem.
  ///
  /// In it, this message translates to:
  /// **'Elimina voce'**
  String get deleteItem;

  /// No description provided for @newContractProfile.
  ///
  /// In it, this message translates to:
  /// **'Nuovo profilo contrattuale'**
  String get newContractProfile;

  /// No description provided for @netPerYearShort.
  ///
  /// In it, this message translates to:
  /// **'Netto/anno'**
  String get netPerYearShort;

  /// No description provided for @contract.
  ///
  /// In it, this message translates to:
  /// **'Contratto'**
  String get contract;

  /// No description provided for @employer.
  ///
  /// In it, this message translates to:
  /// **'Datore di lavoro'**
  String get employer;

  /// No description provided for @employerHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Rossi S.p.A.'**
  String get employerHint;

  /// No description provided for @ccnlLabel.
  ///
  /// In it, this message translates to:
  /// **'CCNL'**
  String get ccnlLabel;

  /// No description provided for @ccnlHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Commercio, Metalmeccanici'**
  String get ccnlHint;

  /// No description provided for @level.
  ///
  /// In it, this message translates to:
  /// **'Livello'**
  String get level;

  /// No description provided for @levelHint.
  ///
  /// In it, this message translates to:
  /// **'Es. 3°, C2, Quadro'**
  String get levelHint;

  /// No description provided for @contractType.
  ///
  /// In it, this message translates to:
  /// **'Tipo di contratto'**
  String get contractType;

  /// No description provided for @monthlyPayments.
  ///
  /// In it, this message translates to:
  /// **'Mensilità'**
  String get monthlyPayments;

  /// No description provided for @monthlyPaymentsHelp.
  ///
  /// In it, this message translates to:
  /// **'13 con la tredicesima, 14 con anche la quattordicesima.'**
  String get monthlyPaymentsHelp;

  /// No description provided for @workingTimePercent.
  ///
  /// In it, this message translates to:
  /// **'Orario (%)'**
  String get workingTimePercent;

  /// No description provided for @fullTimeHelp.
  ///
  /// In it, this message translates to:
  /// **'100 = tempo pieno'**
  String get fullTimeHelp;

  /// No description provided for @hoursPerWeekLabel.
  ///
  /// In it, this message translates to:
  /// **'Ore a settimana'**
  String get hoursPerWeekLabel;

  /// No description provided for @optionalMasculine.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo'**
  String get optionalMasculine;

  /// No description provided for @validFromLabel.
  ///
  /// In it, this message translates to:
  /// **'In vigore dal'**
  String get validFromLabel;

  /// No description provided for @hireDate.
  ///
  /// In it, this message translates to:
  /// **'Assunzione'**
  String get hireDate;

  /// No description provided for @notes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Passaggio al 2° livello'**
  String get notesHint;

  /// No description provided for @payItems.
  ///
  /// In it, this message translates to:
  /// **'Voci della retribuzione'**
  String get payItems;

  /// No description provided for @grossAsOnPayslip.
  ///
  /// In it, this message translates to:
  /// **'Importi lordi, come in busta paga'**
  String get grossAsOnPayslip;

  /// No description provided for @removeDate.
  ///
  /// In it, this message translates to:
  /// **'Togli la data'**
  String get removeDate;

  /// No description provided for @remove.
  ///
  /// In it, this message translates to:
  /// **'Togli'**
  String get remove;

  /// No description provided for @suggestedQ1.
  ///
  /// In it, this message translates to:
  /// **'In cosa ho speso di più questo mese?'**
  String get suggestedQ1;

  /// No description provided for @suggestedQ2.
  ///
  /// In it, this message translates to:
  /// **'Quale mese dell\'ultimo anno ho speso di più, e perché?'**
  String get suggestedQ2;

  /// No description provided for @suggestedQ3.
  ///
  /// In it, this message translates to:
  /// **'Confronta le mie spese di questo mese con la media degli ultimi 6 mesi'**
  String get suggestedQ3;

  /// No description provided for @suggestedQ4.
  ///
  /// In it, this message translates to:
  /// **'Come sto messo coi budget questo mese?'**
  String get suggestedQ4;

  /// No description provided for @suggestedQ5.
  ///
  /// In it, this message translates to:
  /// **'Quali abbonamenti e spese ricorrenti ho?'**
  String get suggestedQ5;

  /// No description provided for @suggestedQ6.
  ///
  /// In it, this message translates to:
  /// **'Dove posso risparmiare {amount} al mese?'**
  String suggestedQ6(Object amount);

  /// No description provided for @suggestedQ7.
  ///
  /// In it, this message translates to:
  /// **'Posso permettermi una spesa di {amount}?'**
  String suggestedQ7(Object amount);

  /// No description provided for @suggestedQ8.
  ///
  /// In it, this message translates to:
  /// **'Sto andando bene con i miei obiettivi di risparmio?'**
  String get suggestedQ8;

  /// No description provided for @newConversation.
  ///
  /// In it, this message translates to:
  /// **'Nuova conversazione'**
  String get newConversation;

  /// No description provided for @openAiNotConnected.
  ///
  /// In it, this message translates to:
  /// **'OpenAI non è collegato'**
  String get openAiNotConnected;

  /// No description provided for @connectFromSettings.
  ///
  /// In it, this message translates to:
  /// **'Collegalo dalle impostazioni per usare l\'assistente.'**
  String get connectFromSettings;

  /// No description provided for @askMeAboutFinances.
  ///
  /// In it, this message translates to:
  /// **'Chiedimi qualcosa sulle tue finanze'**
  String get askMeAboutFinances;

  /// No description provided for @assistantIntro.
  ///
  /// In it, this message translates to:
  /// **'Leggo i tuoi movimenti, conti, obiettivi e debiti per rispondere e darti consigli. Non sono un consulente finanziario: verifica sempre le decisioni importanti.'**
  String get assistantIntro;

  /// No description provided for @movementUndone.
  ///
  /// In it, this message translates to:
  /// **'{kind} annullata'**
  String movementUndone(Object kind);

  /// No description provided for @movementAdded.
  ///
  /// In it, this message translates to:
  /// **'{kind} aggiunta'**
  String movementAdded(Object kind);

  /// No description provided for @viewTransactions.
  ///
  /// In it, this message translates to:
  /// **'Vedi movimenti'**
  String get viewTransactions;

  /// No description provided for @thinking.
  ///
  /// In it, this message translates to:
  /// **'Sto pensando…'**
  String get thinking;

  /// No description provided for @askAQuestion.
  ///
  /// In it, this message translates to:
  /// **'Fai una domanda…'**
  String get askAQuestion;

  /// No description provided for @send.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get send;

  /// No description provided for @openAiModel.
  ///
  /// In it, this message translates to:
  /// **'Modello OpenAI'**
  String get openAiModel;

  /// No description provided for @orTypeModelName.
  ///
  /// In it, this message translates to:
  /// **'Oppure scrivi il nome del modello'**
  String get orTypeModelName;

  /// No description provided for @disconnectAssistantQ.
  ///
  /// In it, this message translates to:
  /// **'Scollegare l\'assistente?'**
  String get disconnectAssistantQ;

  /// No description provided for @disconnectChatGptMessage.
  ///
  /// In it, this message translates to:
  /// **'Esci dall\'account ChatGPT su questo dispositivo: l\'accesso viene revocato e la conversazione in corso chiusa.'**
  String get disconnectChatGptMessage;

  /// No description provided for @disconnectApiKeyMessage.
  ///
  /// In it, this message translates to:
  /// **'La chiave API viene cancellata da questo dispositivo e la conversazione in corso chiusa. La chiave resta valida su OpenAI: se non ti serve più, revocala dalla dashboard.'**
  String get disconnectApiKeyMessage;

  /// No description provided for @disconnect.
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get disconnect;

  /// No description provided for @chatGptAccount.
  ///
  /// In it, this message translates to:
  /// **'account ChatGPT'**
  String get chatGptAccount;

  /// No description provided for @connectedWithChatGpt.
  ///
  /// In it, this message translates to:
  /// **'Collegato con ChatGPT: {who}{plan}'**
  String connectedWithChatGpt(Object who, Object plan);

  /// No description provided for @connectedWithApiKey.
  ///
  /// In it, this message translates to:
  /// **'Collegato con una chiave API OpenAI'**
  String get connectedWithApiKey;

  /// No description provided for @assistantOptional.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo: fai domande sui tuoi movimenti con ChatGPT'**
  String get assistantOptional;

  /// No description provided for @aiAssistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente AI'**
  String get aiAssistant;

  /// No description provided for @connectChatGpt.
  ///
  /// In it, this message translates to:
  /// **'Collega ChatGPT'**
  String get connectChatGpt;

  /// No description provided for @connectOpenAi.
  ///
  /// In it, this message translates to:
  /// **'Collega OpenAI'**
  String get connectOpenAi;

  /// No description provided for @connectChatGptSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Con il tuo abbonamento Go o Plus, oppure una chiave API'**
  String get connectChatGptSubtitle;

  /// No description provided for @connectOpenAiSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Con una chiave API. I dati partono solo quando fai una domanda'**
  String get connectOpenAiSubtitle;

  /// No description provided for @openAssistantSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Chiedi dove spendi di più, consigli, se puoi permetterti una spesa. A voce: tieni premuto + e scorri verso l\'alto.'**
  String get openAssistantSubtitle;

  /// No description provided for @model.
  ///
  /// In it, this message translates to:
  /// **'Modello'**
  String get model;

  /// No description provided for @chosenAutomatically.
  ///
  /// In it, this message translates to:
  /// **'Scelto automaticamente'**
  String get chosenAutomatically;

  /// No description provided for @signOutChatGpt.
  ///
  /// In it, this message translates to:
  /// **'Esci da ChatGPT'**
  String get signOutChatGpt;

  /// No description provided for @disconnectOpenAi.
  ///
  /// In it, this message translates to:
  /// **'Scollega OpenAI'**
  String get disconnectOpenAi;

  /// No description provided for @revokeAccessSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Revoca l\'accesso e cancella i token da questo dispositivo'**
  String get revokeAccessSubtitle;

  /// No description provided for @deleteKeySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Cancella la chiave da questo dispositivo'**
  String get deleteKeySubtitle;

  /// No description provided for @chatGptModel.
  ///
  /// In it, this message translates to:
  /// **'Modello ChatGPT'**
  String get chatGptModel;

  /// No description provided for @openAiNoModels.
  ///
  /// In it, this message translates to:
  /// **'OpenAI non ha restituito un elenco di modelli.'**
  String get openAiNoModels;

  /// No description provided for @connectionFailed.
  ///
  /// In it, this message translates to:
  /// **'Collegamento non riuscito: {error}'**
  String connectionFailed(Object error);

  /// No description provided for @checkingKey.
  ///
  /// In it, this message translates to:
  /// **'Verifico la chiave…'**
  String get checkingKey;

  /// No description provided for @connectWithKey.
  ///
  /// In it, this message translates to:
  /// **'Collega con la chiave'**
  String get connectWithKey;

  /// No description provided for @connectTheAssistant.
  ///
  /// In it, this message translates to:
  /// **'Collega l\'assistente'**
  String get connectTheAssistant;

  /// No description provided for @connectChatGptIntro.
  ///
  /// In it, this message translates to:
  /// **'Accedi con il tuo account ChatGPT: le domande usano il tuo abbonamento (Go, Plus, Pro o Business), senza costi in più.'**
  String get connectChatGptIntro;

  /// No description provided for @connectWebIntro.
  ///
  /// In it, this message translates to:
  /// **'Sul web si usa una chiave API di OpenAI; \"Continua con ChatGPT\" è disponibile nell\'app per telefono.'**
  String get connectWebIntro;

  /// No description provided for @acceptDataSentToOpenAi.
  ///
  /// In it, this message translates to:
  /// **'Accetto che i miei dati finanziari vengano inviati a OpenAI'**
  String get acceptDataSentToOpenAi;

  /// No description provided for @signingIn.
  ///
  /// In it, this message translates to:
  /// **'Accesso in corso…'**
  String get signingIn;

  /// No description provided for @continueWithChatGpt.
  ///
  /// In it, this message translates to:
  /// **'Continua con ChatGPT'**
  String get continueWithChatGpt;

  /// No description provided for @openAiSignInHint.
  ///
  /// In it, this message translates to:
  /// **'Si apre la pagina di accesso di OpenAI. Puoi fissare un limite settimanale per Financee in ChatGPT, Impostazioni > Utilizzo.'**
  String get openAiSignInHint;

  /// No description provided for @hideApiKey.
  ///
  /// In it, this message translates to:
  /// **'Nascondi la chiave API'**
  String get hideApiKey;

  /// No description provided for @orUseApiKey.
  ///
  /// In it, this message translates to:
  /// **'Oppure usa una chiave API (a consumo)'**
  String get orUseApiKey;

  /// No description provided for @copyKeyUrl.
  ///
  /// In it, this message translates to:
  /// **'Copia l\'indirizzo per creare la chiave'**
  String get copyKeyUrl;

  /// No description provided for @copiedUrl.
  ///
  /// In it, this message translates to:
  /// **'Copiato: {url}'**
  String copiedUrl(Object url);

  /// No description provided for @apiKey.
  ///
  /// In it, this message translates to:
  /// **'Chiave API'**
  String get apiKey;

  /// No description provided for @apiCostsHelp.
  ///
  /// In it, this message translates to:
  /// **'I costi vanno sul tuo account API OpenAI'**
  String get apiCostsHelp;

  /// No description provided for @show.
  ///
  /// In it, this message translates to:
  /// **'Mostra'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In it, this message translates to:
  /// **'Nascondi'**
  String get hide;

  /// No description provided for @assistantPrivacyPoints.
  ///
  /// In it, this message translates to:
  /// **'• Quando fai una domanda, i tuoi movimenti (date, importi, categorie, descrizioni), conti, obiettivi e debiti vengono inviati a OpenAI per rispondere.\n• Chiave e accesso restano nel portachiavi di questo dispositivo e non finiscono nei backup.\n• Le conversazioni non vengono salvate nell\'app e chiediamo a OpenAI di non conservarle.\n• Puoi scollegare l\'assistente quando vuoi dalle impostazioni.'**
  String get assistantPrivacyPoints;

  /// No description provided for @voiceNothingHeard.
  ///
  /// In it, this message translates to:
  /// **'Non ho sentito nulla. Tocca il microfono e riprova.'**
  String get voiceNothingHeard;

  /// No description provided for @voiceNeedsMic.
  ///
  /// In it, this message translates to:
  /// **'Serve il permesso del microfono: attivalo nelle impostazioni del telefono.'**
  String get voiceNeedsMic;

  /// No description provided for @voiceUnreachable.
  ///
  /// In it, this message translates to:
  /// **'Il riconoscimento vocale non è raggiungibile. Controlla la connessione.'**
  String get voiceUnreachable;

  /// No description provided for @voiceMicBusy.
  ///
  /// In it, this message translates to:
  /// **'Il microfono è occupato. Riprova tra un attimo.'**
  String get voiceMicBusy;

  /// No description provided for @voiceLanguageUnavailable.
  ///
  /// In it, this message translates to:
  /// **'L\'italiano non è disponibile per la dettatura su questo dispositivo.'**
  String get voiceLanguageUnavailable;

  /// No description provided for @voiceNotUnderstood.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a capire. Riprova o scrivi la domanda.'**
  String get voiceNotUnderstood;

  /// No description provided for @voiceExample.
  ///
  /// In it, this message translates to:
  /// **'«Quanto ho speso al ristorante questo mese?»'**
  String get voiceExample;

  /// No description provided for @voiceNotAvailable.
  ///
  /// In it, this message translates to:
  /// **'Il riconoscimento vocale non è disponibile: scrivi la domanda.'**
  String get voiceNotAvailable;

  /// No description provided for @openFullChat.
  ///
  /// In it, this message translates to:
  /// **'Apri la chat completa'**
  String get openFullChat;

  /// No description provided for @typeTheQuestion.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la domanda'**
  String get typeTheQuestion;

  /// No description provided for @typeYourQuestion.
  ///
  /// In it, this message translates to:
  /// **'Scrivi la tua domanda'**
  String get typeYourQuestion;

  /// No description provided for @listening.
  ///
  /// In it, this message translates to:
  /// **'Ti ascolto…'**
  String get listening;

  /// No description provided for @tapMicAndAsk.
  ///
  /// In it, this message translates to:
  /// **'Tocca il microfono e fai una domanda'**
  String get tapMicAndAsk;

  /// No description provided for @forExample.
  ///
  /// In it, this message translates to:
  /// **'Per esempio: {example}'**
  String forExample(Object example);

  /// No description provided for @imDone.
  ///
  /// In it, this message translates to:
  /// **'Ho finito'**
  String get imDone;

  /// No description provided for @speak.
  ///
  /// In it, this message translates to:
  /// **'Parla'**
  String get speak;

  /// No description provided for @cannotReachOpenAi.
  ///
  /// In it, this message translates to:
  /// **'Impossibile contattare OpenAI. Controlla la connessione e riprova.'**
  String get cannotReachOpenAi;

  /// No description provided for @openAiResponseInterrupted.
  ///
  /// In it, this message translates to:
  /// **'La risposta di OpenAI si è interrotta.'**
  String get openAiResponseInterrupted;

  /// No description provided for @chatGptUsageLimit.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite d\'uso del tuo piano ChatGPT per Financee. Puoi controllarlo in ChatGPT, Impostazioni > Utilizzo.'**
  String get chatGptUsageLimit;

  /// No description provided for @chatGptPlanUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il piano ChatGPT non è disponibile in questo momento. Riprova tra poco.'**
  String get chatGptPlanUnavailable;

  /// No description provided for @chatGptNotEligible.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account ChatGPT non può usare il piano in app esterne (serve Go, Plus, Pro o Business).'**
  String get chatGptNotEligible;

  /// No description provided for @chatGptUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Richiesta non supportata dal piano ChatGPT{param}: prova un altro modello.'**
  String chatGptUnsupported(Object param);

  /// No description provided for @chatGptSessionInvalid.
  ///
  /// In it, this message translates to:
  /// **'La sessione ChatGPT non è più valida: accedi di nuovo.'**
  String get chatGptSessionInvalid;

  /// No description provided for @responseInterruptedRetry.
  ///
  /// In it, this message translates to:
  /// **'La risposta è stata interrotta prima della fine. Riprova.'**
  String get responseInterruptedRetry;

  /// No description provided for @chatGptPlanForbidden.
  ///
  /// In it, this message translates to:
  /// **'Il piano ChatGPT non è utilizzabile per questa richiesta.'**
  String get chatGptPlanForbidden;

  /// No description provided for @modelNotFoundChoose.
  ///
  /// In it, this message translates to:
  /// **'Modello non trovato: scegline un altro nelle impostazioni.'**
  String get modelNotFoundChoose;

  /// No description provided for @usageLimitReached.
  ///
  /// In it, this message translates to:
  /// **'Limite d\'uso raggiunto. Riprova più tardi.'**
  String get usageLimitReached;

  /// No description provided for @openAiNotResponding.
  ///
  /// In it, this message translates to:
  /// **'OpenAI non risponde in questo momento. Riprova tra poco.'**
  String get openAiNotResponding;

  /// No description provided for @openAiErrorCode.
  ///
  /// In it, this message translates to:
  /// **'Errore OpenAI{code}.'**
  String openAiErrorCode(Object code);

  /// No description provided for @openAiEmptyResponse.
  ///
  /// In it, this message translates to:
  /// **'Risposta vuota da OpenAI.'**
  String get openAiEmptyResponse;

  /// No description provided for @invalidApiKey.
  ///
  /// In it, this message translates to:
  /// **'Chiave API non valida o revocata.'**
  String get invalidApiKey;

  /// No description provided for @keyNoAccess.
  ///
  /// In it, this message translates to:
  /// **'La chiave non ha accesso a questa risorsa o al modello scelto.'**
  String get keyNoAccess;

  /// No description provided for @modelNotFoundCheck.
  ///
  /// In it, this message translates to:
  /// **'Modello non trovato: controlla il nome nelle impostazioni.'**
  String get modelNotFoundCheck;

  /// No description provided for @openAiLimitOrCredit.
  ///
  /// In it, this message translates to:
  /// **'Limite raggiunto o credito esaurito sull\'account OpenAI. Riprova più tardi o controlla la fatturazione.'**
  String get openAiLimitOrCredit;

  /// No description provided for @openAiErrorStatus.
  ///
  /// In it, this message translates to:
  /// **'Errore OpenAI ({status}).'**
  String openAiErrorStatus(Object status);

  /// No description provided for @invalidSignInState.
  ///
  /// In it, this message translates to:
  /// **'Risposta di accesso non valida (state diverso). Riprova.'**
  String get invalidSignInState;

  /// No description provided for @signInCancelled.
  ///
  /// In it, this message translates to:
  /// **'Accesso annullato.'**
  String get signInCancelled;

  /// No description provided for @signInFailedWith.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito: {error}'**
  String signInFailedWith(Object error);

  /// No description provided for @signInMissingCode.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito: codice mancante.'**
  String get signInMissingCode;

  /// No description provided for @signInNoClientId.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito: OpenAI non ha rilasciato un client ID.'**
  String get signInNoClientId;

  /// No description provided for @invalidSignInClient.
  ///
  /// In it, this message translates to:
  /// **'Risposta di accesso non valida (client diverso). Riprova.'**
  String get invalidSignInClient;

  /// No description provided for @planNotAuthorized.
  ///
  /// In it, this message translates to:
  /// **'Non hai autorizzato l\'uso del piano ChatGPT per Financee. Riprova e accetta tutte le autorizzazioni.'**
  String get planNotAuthorized;

  /// No description provided for @chatGptSignInFailed.
  ///
  /// In it, this message translates to:
  /// **'Accesso a ChatGPT non riuscito ({code}). Riprova.'**
  String chatGptSignInFailed(Object code);

  /// No description provided for @invalidIdToken.
  ///
  /// In it, this message translates to:
  /// **'ID token non valido.'**
  String get invalidIdToken;

  /// No description provided for @invalidIdTokenClaims.
  ///
  /// In it, this message translates to:
  /// **'ID token non valido (emittente, destinatario, scadenza o nonce).'**
  String get invalidIdTokenClaims;

  /// No description provided for @chatGptSessionExpired.
  ///
  /// In it, this message translates to:
  /// **'La sessione ChatGPT è scaduta: accedi di nuovo.'**
  String get chatGptSessionExpired;

  /// No description provided for @openAiNoToken.
  ///
  /// In it, this message translates to:
  /// **'OpenAI non ha restituito un token.'**
  String get openAiNoToken;

  /// No description provided for @cannotReadReceipt.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a leggere lo scontrino.'**
  String get cannotReadReceipt;

  /// No description provided for @aiLanguageName.
  ///
  /// In it, this message translates to:
  /// **'italiano'**
  String get aiLanguageName;

  /// No description provided for @connectAssistantFirst.
  ///
  /// In it, this message translates to:
  /// **'Collega prima l\'assistente AI nelle impostazioni.'**
  String get connectAssistantFirst;

  /// No description provided for @noReadableReceipt.
  ///
  /// In it, this message translates to:
  /// **'Non ho trovato uno scontrino leggibile nella foto. Riprova con una foto più nitida e dritta.'**
  String get noReadableReceipt;

  /// No description provided for @assistantNotConnected.
  ///
  /// In it, this message translates to:
  /// **'Assistente AI non collegato.'**
  String get assistantNotConnected;

  /// No description provided for @signInCompleted.
  ///
  /// In it, this message translates to:
  /// **'Accesso completato.'**
  String get signInCompleted;

  /// No description provided for @backToFinancee.
  ///
  /// In it, this message translates to:
  /// **'Torna a Financee'**
  String get backToFinancee;

  /// No description provided for @signInTimedOut.
  ///
  /// In it, this message translates to:
  /// **'Accesso scaduto. Riprova.'**
  String get signInTimedOut;

  /// No description provided for @signInNotCompleted.
  ///
  /// In it, this message translates to:
  /// **'Accesso non completato. Riprova.'**
  String get signInNotCompleted;

  /// No description provided for @notConnectedChatGpt.
  ///
  /// In it, this message translates to:
  /// **'Non sei collegato con ChatGPT.'**
  String get notConnectedChatGpt;

  /// No description provided for @noModelForPlan.
  ///
  /// In it, this message translates to:
  /// **'Nessun modello disponibile con il tuo piano ChatGPT.'**
  String get noModelForPlan;

  /// No description provided for @preparingTransactions.
  ///
  /// In it, this message translates to:
  /// **'Preparo i movimenti…'**
  String get preparingTransactions;

  /// No description provided for @savingBudget.
  ///
  /// In it, this message translates to:
  /// **'Salvo il budget…'**
  String get savingBudget;

  /// No description provided for @recordingTransaction.
  ///
  /// In it, this message translates to:
  /// **'Registro il movimento…'**
  String get recordingTransaction;

  /// No description provided for @readingYourTransactions.
  ///
  /// In it, this message translates to:
  /// **'Leggo i tuoi movimenti…'**
  String get readingYourTransactions;

  /// No description provided for @analyzingData.
  ///
  /// In it, this message translates to:
  /// **'Analizzo i tuoi dati…'**
  String get analyzingData;

  /// No description provided for @openAiNoAnswer.
  ///
  /// In it, this message translates to:
  /// **'OpenAI non ha dato una risposta.'**
  String get openAiNoAnswer;

  /// No description provided for @assistantCouldNotAnswer.
  ///
  /// In it, this message translates to:
  /// **'L\'assistente non è riuscito a rispondere.'**
  String get assistantCouldNotAnswer;

  /// No description provided for @writing.
  ///
  /// In it, this message translates to:
  /// **'Scrivo…'**
  String get writing;

  /// No description provided for @aiNumberStyle.
  ///
  /// In it, this message translates to:
  /// **'all\'italiana'**
  String get aiNumberStyle;

  /// No description provided for @fromSiri.
  ///
  /// In it, this message translates to:
  /// **'da Siri'**
  String get fromSiri;

  /// No description provided for @fromGoogleAssistant.
  ///
  /// In it, this message translates to:
  /// **'dall\'assistente Google'**
  String get fromGoogleAssistant;

  /// No description provided for @fromLink.
  ///
  /// In it, this message translates to:
  /// **'da un collegamento'**
  String get fromLink;

  /// No description provided for @oneExpenseAdded.
  ///
  /// In it, this message translates to:
  /// **'1 spesa aggiunta{from}'**
  String oneExpenseAdded(Object from);

  /// No description provided for @expensesAdded.
  ///
  /// In it, this message translates to:
  /// **'{count} spese aggiunte{from}'**
  String expensesAdded(Object count, Object from);

  /// No description provided for @oneExpenseToComplete.
  ///
  /// In it, this message translates to:
  /// **'1 spesa da completare'**
  String get oneExpenseToComplete;

  /// No description provided for @expensesToComplete.
  ///
  /// In it, this message translates to:
  /// **'{count} spese da completare'**
  String expensesToComplete(Object count);

  /// No description provided for @checkAmountCategoryAccount.
  ///
  /// In it, this message translates to:
  /// **'Controlla che importo, categoria e conto siano giusti.'**
  String get checkAmountCategoryAccount;

  /// No description provided for @deletedFeminine.
  ///
  /// In it, this message translates to:
  /// **'Eliminata'**
  String get deletedFeminine;

  /// No description provided for @fix.
  ///
  /// In it, this message translates to:
  /// **'Correggi'**
  String get fix;

  /// No description provided for @amountMissing.
  ///
  /// In it, this message translates to:
  /// **'Manca l\'importo'**
  String get amountMissing;

  /// No description provided for @complete.
  ///
  /// In it, this message translates to:
  /// **'Completa'**
  String get complete;

  /// No description provided for @allExpenses.
  ///
  /// In it, this message translates to:
  /// **'Tutte le uscite'**
  String get allExpenses;

  /// No description provided for @allIncome.
  ///
  /// In it, this message translates to:
  /// **'Tutte le entrate'**
  String get allIncome;

  /// No description provided for @allTransactions.
  ///
  /// In it, this message translates to:
  /// **'Tutti i movimenti'**
  String get allTransactions;

  /// No description provided for @wholePeriod.
  ///
  /// In it, this message translates to:
  /// **'Tutto il periodo'**
  String get wholePeriod;

  /// No description provided for @untilDate.
  ///
  /// In it, this message translates to:
  /// **'Fino al {date}'**
  String untilDate(Object date);

  /// No description provided for @widgetTotalBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo totale'**
  String get widgetTotalBalance;

  /// No description provided for @widgetBudgets.
  ///
  /// In it, this message translates to:
  /// **'Budget'**
  String get widgetBudgets;

  /// No description provided for @widgetUpcoming.
  ///
  /// In it, this message translates to:
  /// **'Prossime spese'**
  String get widgetUpcoming;

  /// No description provided for @widgetAddExpense.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa'**
  String get widgetAddExpense;

  /// No description provided for @onboardingWelcomeMessage.
  ///
  /// In it, this message translates to:
  /// **'Tieni traccia di spese, entrate e risparmi in un posto solo, con calma e senza fogli di calcolo.'**
  String get onboardingWelcomeMessage;

  /// No description provided for @onboardingFeatureTrack.
  ///
  /// In it, this message translates to:
  /// **'Registri una spesa in pochi secondi, anche a voce'**
  String get onboardingFeatureTrack;

  /// No description provided for @onboardingFeatureBudgets.
  ///
  /// In it, this message translates to:
  /// **'Imposti dei budget e vedi in anticipo le scadenze'**
  String get onboardingFeatureBudgets;

  /// No description provided for @onboardingFeatureReports.
  ///
  /// In it, this message translates to:
  /// **'Capisci dove vanno i soldi con report e previsioni'**
  String get onboardingFeatureReports;

  /// No description provided for @onboardingDataTitle.
  ///
  /// In it, this message translates to:
  /// **'Come sono organizzati i dati'**
  String get onboardingDataTitle;

  /// No description provided for @onboardingDataMessage.
  ///
  /// In it, this message translates to:
  /// **'Pochi concetti, sempre gli stessi in tutta l\'app.'**
  String get onboardingDataMessage;

  /// No description provided for @onboardingDataAccounts.
  ///
  /// In it, this message translates to:
  /// **'Dove stanno i soldi: conto corrente, contanti, carte, buoni pasto.'**
  String get onboardingDataAccounts;

  /// No description provided for @onboardingDataMovements.
  ///
  /// In it, this message translates to:
  /// **'Spese, entrate e trasferimenti tra conti, ognuno con data e categoria.'**
  String get onboardingDataMovements;

  /// No description provided for @onboardingDataCategoriesTitle.
  ///
  /// In it, this message translates to:
  /// **'Categorie e budget'**
  String get onboardingDataCategoriesTitle;

  /// No description provided for @onboardingDataCategories.
  ///
  /// In it, this message translates to:
  /// **'Raggruppano i movimenti; a ogni categoria di spesa puoi dare un tetto mensile.'**
  String get onboardingDataCategories;

  /// No description provided for @onboardingDataPlanningTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricorrenti, debiti e obiettivi'**
  String get onboardingDataPlanningTitle;

  /// No description provided for @onboardingDataPlanning.
  ///
  /// In it, this message translates to:
  /// **'Spese che si ripetono, prestiti da restituire e risparmi da mettere da parte.'**
  String get onboardingDataPlanning;

  /// No description provided for @onboardingPrivacyTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati restano tuoi'**
  String get onboardingPrivacyTitle;

  /// No description provided for @onboardingPrivacyMessage.
  ///
  /// In it, this message translates to:
  /// **'Financee funziona senza account e senza connessione.'**
  String get onboardingPrivacyMessage;

  /// No description provided for @onboardingPrivacyDevice.
  ///
  /// In it, this message translates to:
  /// **'Tutto è salvato solo su questo dispositivo'**
  String get onboardingPrivacyDevice;

  /// No description provided for @onboardingPrivacyBackup.
  ///
  /// In it, this message translates to:
  /// **'Il backup è un file che conservi dove vuoi, anche in automatico'**
  String get onboardingPrivacyBackup;

  /// No description provided for @onboardingPrivacyAssistant.
  ///
  /// In it, this message translates to:
  /// **'L\'assistente AI è facoltativo: lo colleghi tu, se ti serve'**
  String get onboardingPrivacyAssistant;

  /// No description provided for @onboardingSetupTitle.
  ///
  /// In it, this message translates to:
  /// **'Prepariamo i conti'**
  String get onboardingSetupTitle;

  /// No description provided for @onboardingSetupMessage.
  ///
  /// In it, this message translates to:
  /// **'Bastano un paio di scelte. Potrai cambiare tutto dalle impostazioni.'**
  String get onboardingSetupMessage;

  /// No description provided for @onboardingFirstAccount.
  ///
  /// In it, this message translates to:
  /// **'Il tuo primo conto'**
  String get onboardingFirstAccount;

  /// No description provided for @onboardingFirstAccountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Altri conti, come contanti o carte, li aggiungi quando vuoi.'**
  String get onboardingFirstAccountSubtitle;

  /// No description provided for @onboardingAccountName.
  ///
  /// In it, this message translates to:
  /// **'Nome del conto'**
  String get onboardingAccountName;

  /// No description provided for @onboardingHaveBackup.
  ///
  /// In it, this message translates to:
  /// **'Hai già un backup? Ripristinalo'**
  String get onboardingHaveBackup;

  /// No description provided for @onboardingRestored.
  ///
  /// In it, this message translates to:
  /// **'Dati ripristinati dal backup: conti e movimenti sono già pronti.'**
  String get onboardingRestored;

  /// No description provided for @onboardingStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get onboardingStart;

  /// No description provided for @tourStepCounter.
  ///
  /// In it, this message translates to:
  /// **'{current} di {total}'**
  String tourStepCounter(Object current, Object total);

  /// No description provided for @tourNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get tourNext;

  /// No description provided for @tourBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get tourBack;

  /// No description provided for @tourOverviewTitle.
  ///
  /// In it, this message translates to:
  /// **'La tua panoramica'**
  String get tourOverviewTitle;

  /// No description provided for @tourOverviewMessage.
  ///
  /// In it, this message translates to:
  /// **'Il saldo di tutti i conti con entrate e uscite del mese. Cambi mese dalle frecce in alto; più sotto trovi budget, scadenze e grafici.'**
  String get tourOverviewMessage;

  /// No description provided for @tourAddTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un movimento'**
  String get tourAddTitle;

  /// No description provided for @tourAddMessage.
  ///
  /// In it, this message translates to:
  /// **'Tocca qui per registrare una spesa, un\'entrata o un trasferimento tra conti. Bastano importo e categoria.'**
  String get tourAddMessage;

  /// No description provided for @tourAccountsTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi conti'**
  String get tourAccountsTitle;

  /// No description provided for @tourAccountsMessage.
  ///
  /// In it, this message translates to:
  /// **'Ogni movimento appartiene a un conto. Tocca un conto per vederne i movimenti; aggiungine altri dalla scheda Conti.'**
  String get tourAccountsMessage;

  /// No description provided for @tourSectionsTitle.
  ///
  /// In it, this message translates to:
  /// **'Le sezioni'**
  String get tourSectionsTitle;

  /// No description provided for @tourSectionsMessage.
  ///
  /// In it, this message translates to:
  /// **'Movimenti, Conti, Report e Ricorrenti. Tieni premuta una scheda e trascinala per cambiarne l\'ordine.'**
  String get tourSectionsMessage;

  /// No description provided for @tourBudgetsTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget e impostazioni'**
  String get tourBudgetsTitle;

  /// No description provided for @tourBudgetsMessage.
  ///
  /// In it, this message translates to:
  /// **'Qui imposti i budget per categoria e gestisci categorie, valuta, lingua e backup. Un numero sul pulsante segnala i budget oltre la soglia.'**
  String get tourBudgetsMessage;

  /// No description provided for @tourAssistantTitle.
  ///
  /// In it, this message translates to:
  /// **'Assistente AI'**
  String get tourAssistantTitle;

  /// No description provided for @tourAssistantMessage.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo: collegalo dalle impostazioni per dettare spese, leggere scontrini e fare domande sui tuoi conti.'**
  String get tourAssistantMessage;

  /// No description provided for @tourAssistantMessagePhone.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo: collegalo dalle impostazioni per dettare spese, leggere scontrini e fare domande sui tuoi conti. Poi tieni premuto + e scorri verso l\'alto.'**
  String get tourAssistantMessagePhone;

  /// No description provided for @guide.
  ///
  /// In it, this message translates to:
  /// **'Guida'**
  String get guide;

  /// No description provided for @guideSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Il tour e i suggerimenti per scoprire l\'app'**
  String get guideSubtitle;

  /// No description provided for @replayTour.
  ///
  /// In it, this message translates to:
  /// **'Rivedi il tour'**
  String get replayTour;

  /// No description provided for @replayTourSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Le funzioni principali, evidenziate sulla Home'**
  String get replayTourSubtitle;

  /// No description provided for @showHintsAgain.
  ///
  /// In it, this message translates to:
  /// **'Mostra di nuovo i suggerimenti'**
  String get showHintsAgain;

  /// No description provided for @showHintsAgainSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ricompaiono la prima volta che riapri ogni sezione'**
  String get showHintsAgainSubtitle;

  /// No description provided for @hintsWillShowAgain.
  ///
  /// In it, this message translates to:
  /// **'I suggerimenti ricompariranno aprendo le sezioni'**
  String get hintsWillShowAgain;

  /// No description provided for @hintMovementsTitle.
  ///
  /// In it, this message translates to:
  /// **'Tutti i movimenti'**
  String get hintMovementsTitle;

  /// No description provided for @hintMovementsMessage.
  ///
  /// In it, this message translates to:
  /// **'Cerca per descrizione e filtra per conto, tipo o etichetta. Tocca un movimento per modificarlo, scorrilo di lato per eliminarlo.'**
  String get hintMovementsMessage;

  /// No description provided for @hintAccountsTitle.
  ///
  /// In it, this message translates to:
  /// **'Conti, obiettivi e debiti'**
  String get hintAccountsTitle;

  /// No description provided for @hintAccountsMessage.
  ///
  /// In it, this message translates to:
  /// **'Qui vedi il saldo di ogni conto e puoi aggiungerne di nuovi. Più sotto tieni traccia degli obiettivi di risparmio e dei debiti da restituire.'**
  String get hintAccountsMessage;

  /// No description provided for @hintReportsTitle.
  ///
  /// In it, this message translates to:
  /// **'Dove vanno i soldi'**
  String get hintReportsTitle;

  /// No description provided for @hintReportsMessage.
  ///
  /// In it, this message translates to:
  /// **'Scegli un mese, un anno o un intervallo per vedere spese ed entrate per categoria ed etichetta, l\'andamento e il tasso di risparmio. Da qui esporti anche in CSV.'**
  String get hintReportsMessage;

  /// No description provided for @hintRecurringTitle.
  ///
  /// In it, this message translates to:
  /// **'Spese ricorrenti'**
  String get hintRecurringTitle;

  /// No description provided for @hintRecurringMessage.
  ///
  /// In it, this message translates to:
  /// **'Affitto, bollette, abbonamenti: aggiungili una volta e l\'app ti ricorda le scadenze, nell\'elenco o sul calendario. Puoi anche farli registrare da soli.'**
  String get hintRecurringMessage;

  /// No description provided for @hintBudgetsTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget e categorie'**
  String get hintBudgetsTitle;

  /// No description provided for @hintBudgetsMessage.
  ///
  /// In it, this message translates to:
  /// **'Con «Aggiungi» dai un budget mensile a una categoria di spesa: un avviso ti segnala quando ti avvicini al limite. Qui crei e modifichi anche le categorie.'**
  String get hintBudgetsMessage;

  /// No description provided for @hintSalaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo stipendio'**
  String get hintSalaryTitle;

  /// No description provided for @hintSalaryMessage.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo contratto per tenere sotto controllo RAL e RAT e avere una stima del netto in busta paga.'**
  String get hintSalaryMessage;

  /// No description provided for @hintForecastTitle.
  ///
  /// In it, this message translates to:
  /// **'Previsione del saldo'**
  String get hintForecastTitle;

  /// No description provided for @hintForecastMessage.
  ///
  /// In it, this message translates to:
  /// **'Dal saldo di oggi, dalle spese ricorrenti e dalla media delle spese variabili stima come andrà il saldo nei prossimi mesi e se rischia di scendere sotto zero.'**
  String get hintForecastMessage;

  /// No description provided for @hintTagsTitle.
  ///
  /// In it, this message translates to:
  /// **'Etichette'**
  String get hintTagsTitle;

  /// No description provided for @hintTagsMessage.
  ///
  /// In it, this message translates to:
  /// **'Le etichette raggruppano movimenti di categorie diverse, come una vacanza o un progetto. Le aggiungi dal modulo del movimento e le ritrovi nei filtri e nei report.'**
  String get hintTagsMessage;

  /// No description provided for @budgetFixedDue.
  ///
  /// In it, this message translates to:
  /// **'{due} di spese fisse ancora da pagare · liberi {free}'**
  String budgetFixedDue(Object due, Object free);

  /// No description provided for @budgetFixedDueOver.
  ///
  /// In it, this message translates to:
  /// **'{due} di spese fisse ancora da pagare: sforerai di {over}'**
  String budgetFixedDueOver(Object due, Object over);

  /// No description provided for @budgetFixedDueHidden.
  ///
  /// In it, this message translates to:
  /// **'Ci sono spese fisse ancora da pagare'**
  String get budgetFixedDueHidden;

  /// No description provided for @linkedRecurringPayment.
  ///
  /// In it, this message translates to:
  /// **'Pagamento di «{name}» del {date}'**
  String linkedRecurringPayment(Object name, Object date);

  /// No description provided for @linkedRecurringHint.
  ///
  /// In it, this message translates to:
  /// **'Collegato in automatico: la scadenza risulterà pagata.'**
  String get linkedRecurringHint;

  /// No description provided for @linkedRecurringExisting.
  ///
  /// In it, this message translates to:
  /// **'Collegato alla spesa ricorrente «{name}»'**
  String linkedRecurringExisting(Object name);

  /// No description provided for @unlink.
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get unlink;

  /// No description provided for @changeFromUsual.
  ///
  /// In it, this message translates to:
  /// **'{change} rispetto al solito ({usual})'**
  String changeFromUsual(Object change, Object usual);

  /// No description provided for @higherThanUsual.
  ///
  /// In it, this message translates to:
  /// **'Più alto del solito'**
  String get higherThanUsual;

  /// No description provided for @lowerThanUsual.
  ///
  /// In it, this message translates to:
  /// **'Più basso del solito'**
  String get lowerThanUsual;

  /// No description provided for @unusualAmounts.
  ///
  /// In it, this message translates to:
  /// **'Importi insoliti'**
  String get unusualAmounts;

  /// No description provided for @unusualAmountsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Pagamenti recenti diversi dal solito'**
  String get unusualAmountsSubtitle;

  /// No description provided for @amountInsteadOf.
  ///
  /// In it, this message translates to:
  /// **'{amount} invece di {usual}'**
  String amountInsteadOf(Object amount, Object usual);

  /// No description provided for @thisMonthCapital.
  ///
  /// In it, this message translates to:
  /// **'Questo mese'**
  String get thisMonthCapital;

  /// No description provided for @expectedIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate previste'**
  String get expectedIncome;

  /// No description provided for @incomeAverageNote.
  ///
  /// In it, this message translates to:
  /// **'media degli ultimi 3 mesi'**
  String get incomeAverageNote;

  /// No description provided for @incomeReceivedNote.
  ///
  /// In it, this message translates to:
  /// **'già ricevute'**
  String get incomeReceivedNote;

  /// No description provided for @fixedExpensesLabel.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse'**
  String get fixedExpensesLabel;

  /// No description provided for @fixedStillDue.
  ///
  /// In it, this message translates to:
  /// **'{amount} ancora da pagare'**
  String fixedStillDue(Object amount);

  /// No description provided for @fixedAllPaid.
  ///
  /// In it, this message translates to:
  /// **'tutte pagate'**
  String get fixedAllPaid;

  /// No description provided for @spendableLabel.
  ///
  /// In it, this message translates to:
  /// **'Spendibile'**
  String get spendableLabel;

  /// No description provided for @otherExpensesSoFar.
  ///
  /// In it, this message translates to:
  /// **'Altre spese finora'**
  String get otherExpensesSoFar;

  /// No description provided for @leftToSpend.
  ///
  /// In it, this message translates to:
  /// **'Resta da spendere'**
  String get leftToSpend;

  /// No description provided for @syncDevices.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza dispositivi'**
  String get syncDevices;

  /// No description provided for @syncDevicesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Copia i dati da un dispositivo all\'altro con un codice QR, sulla stessa rete Wi-Fi e senza server'**
  String get syncDevicesSubtitle;

  /// No description provided for @syncShowQr.
  ///
  /// In it, this message translates to:
  /// **'Mostra il codice QR'**
  String get syncShowQr;

  /// No description provided for @syncShowQrSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Su questo dispositivo ci sono i dati giusti'**
  String get syncShowQrSubtitle;

  /// No description provided for @syncScanQr.
  ///
  /// In it, this message translates to:
  /// **'Scansiona il codice QR'**
  String get syncScanQr;

  /// No description provided for @syncScanQrSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Allinea questo dispositivo all\'altro'**
  String get syncScanQrSubtitle;

  /// No description provided for @syncPreparing.
  ///
  /// In it, this message translates to:
  /// **'Preparo i dati…'**
  String get syncPreparing;

  /// No description provided for @syncShowHow.
  ///
  /// In it, this message translates to:
  /// **'Sull\'altro dispositivo apri Impostazioni > Sincronizza dispositivi > Scansiona il codice QR.'**
  String get syncShowHow;

  /// No description provided for @syncShowNotes.
  ///
  /// In it, this message translates to:
  /// **'Tieni aperta questa schermata: tutti e due i dispositivi devono essere sulla stessa rete Wi-Fi. Il codice vale una volta sola, per 5 minuti: non mostrarlo ad altri.'**
  String get syncShowNotes;

  /// No description provided for @syncSent.
  ///
  /// In it, this message translates to:
  /// **'Dati inviati'**
  String get syncSent;

  /// No description provided for @syncSentMessage.
  ///
  /// In it, this message translates to:
  /// **'Completa la sincronizzazione sull\'altro dispositivo. I dati di questo dispositivo non sono cambiati.'**
  String get syncSentMessage;

  /// No description provided for @syncCodeExpired.
  ///
  /// In it, this message translates to:
  /// **'Codice scaduto'**
  String get syncCodeExpired;

  /// No description provided for @syncCodeExpiredMessage.
  ///
  /// In it, this message translates to:
  /// **'Per sicurezza il codice vale 5 minuti.'**
  String get syncCodeExpiredMessage;

  /// No description provided for @syncNewCode.
  ///
  /// In it, this message translates to:
  /// **'Nuovo codice'**
  String get syncNewCode;

  /// No description provided for @syncFailedTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non riuscita'**
  String get syncFailedTitle;

  /// No description provided for @syncRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get syncRetry;

  /// No description provided for @syncScanHint.
  ///
  /// In it, this message translates to:
  /// **'Inquadra il codice mostrato dall\'altro dispositivo'**
  String get syncScanHint;

  /// No description provided for @syncNotACode.
  ///
  /// In it, this message translates to:
  /// **'Questo non è un codice di sincronizzazione di Financee.'**
  String get syncNotACode;

  /// No description provided for @syncCameraDenied.
  ///
  /// In it, this message translates to:
  /// **'Per leggere il codice permetti a Financee di usare la fotocamera nelle impostazioni del dispositivo.'**
  String get syncCameraDenied;

  /// No description provided for @syncCameraUnavailable.
  ///
  /// In it, this message translates to:
  /// **'La fotocamera non è disponibile.'**
  String get syncCameraUnavailable;

  /// No description provided for @syncReceiving.
  ///
  /// In it, this message translates to:
  /// **'Ricevo i dati dall\'altro dispositivo…'**
  String get syncReceiving;

  /// No description provided for @syncReceivingHint.
  ///
  /// In it, this message translates to:
  /// **'Se compare la richiesta, permetti l\'accesso ai dispositivi sulla rete locale.'**
  String get syncReceivingHint;

  /// No description provided for @syncReceivedData.
  ///
  /// In it, this message translates to:
  /// **'Dati dell\'altro dispositivo'**
  String get syncReceivedData;

  /// No description provided for @syncReplaceWarning.
  ///
  /// In it, this message translates to:
  /// **'I dati di questo dispositivo verranno sostituiti: quelli inseriti solo qui non ci saranno più. Prima ne viene salvata una copia.'**
  String get syncReplaceWarning;

  /// No description provided for @syncAlign.
  ///
  /// In it, this message translates to:
  /// **'Allinea questo dispositivo'**
  String get syncAlign;

  /// No description provided for @syncReplaceMessage.
  ///
  /// In it, this message translates to:
  /// **'Conti, movimenti e tutto il resto su questo dispositivo diventeranno uguali a quelli dell\'altro. Prima viene salvata una copia dei dati attuali.'**
  String get syncReplaceMessage;

  /// No description provided for @syncDone.
  ///
  /// In it, this message translates to:
  /// **'Dispositivi allineati'**
  String get syncDone;

  /// No description provided for @syncDoneMessage.
  ///
  /// In it, this message translates to:
  /// **'Questo dispositivo ha ora gli stessi dati dell\'altro.'**
  String get syncDoneMessage;

  /// No description provided for @syncSafetyCopy.
  ///
  /// In it, this message translates to:
  /// **'I dati di prima sono in {folder}, nel file {file}.'**
  String syncSafetyCopy(Object folder, Object file);

  /// No description provided for @syncNoNetwork.
  ///
  /// In it, this message translates to:
  /// **'Collega il dispositivo a una rete Wi-Fi e riprova.'**
  String get syncNoNetwork;

  /// No description provided for @syncUnreachable.
  ///
  /// In it, this message translates to:
  /// **'L\'altro dispositivo non risponde. Controlla che siano sulla stessa rete Wi-Fi, che il codice sia ancora sullo schermo e che Financee possa accedere alla rete locale.'**
  String get syncUnreachable;

  /// No description provided for @syncExpired.
  ///
  /// In it, this message translates to:
  /// **'Il codice non è più valido: mostrane uno nuovo sull\'altro dispositivo.'**
  String get syncExpired;

  /// No description provided for @syncDamaged.
  ///
  /// In it, this message translates to:
  /// **'I dati ricevuti non sono leggibili. Riprova con un nuovo codice.'**
  String get syncDamaged;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
