// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Financee';

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String fileSizeBytes(Object count) {
    return '$count byte';
  }

  @override
  String get previous => 'Precedente';

  @override
  String get next => 'Successivo';

  @override
  String get somethingWentWrong => 'Qualcosa è andato storto';

  @override
  String get showBalances => 'Mostra saldi';

  @override
  String get hideBalances => 'Nascondi saldi';

  @override
  String inVouchers(Object amount) {
    return '$amount in buoni';
  }

  @override
  String inVouchersOf(Object amount) {
    return 'in buoni, su $amount';
  }

  @override
  String plusInVouchers(Object amount) {
    return '+ $amount in buoni';
  }

  @override
  String get income => 'Entrata';

  @override
  String get expense => 'Uscita';

  @override
  String debtLabel(Object name) {
    return 'Debito: $name';
  }

  @override
  String get paidPartlyWithVouchers => 'Pagato in parte con i buoni pasto';

  @override
  String get debtPayment => 'Pagamento di un debito';

  @override
  String get oneAttachment => 'Un allegato';

  @override
  String attachmentsCount(Object count) {
    return '$count allegati';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabMovements => 'Movimenti';

  @override
  String get tabAccounts => 'Conti';

  @override
  String get tabReports => 'Report';

  @override
  String get tabRecurring => 'Ricorrenti';

  @override
  String get addFabSemantics =>
      'Nuovo movimento. Tieni premuto e scorri verso l\'alto per l\'assistente.';

  @override
  String get openAssistant => 'Apri l\'assistente';

  @override
  String get releaseToTalk => 'Lascia per parlare';

  @override
  String get swipeUpForAssistant => 'Scorri su per l\'assistente';

  @override
  String get review => 'Rivedi';

  @override
  String get transactionSaved => 'Movimento salvato';

  @override
  String budgetsReachedThreshold(Object count, Object names) {
    return '$count budget hanno raggiunto la soglia: $names.';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get viewBudgets => 'Vedi budget';

  @override
  String get newTransaction => 'Nuovo movimento';

  @override
  String get goodNight => 'Buonanotte';

  @override
  String get goodMorning => 'Buongiorno';

  @override
  String get goodAfternoon => 'Buon pomeriggio';

  @override
  String get goodEvening => 'Buonasera';

  @override
  String get yourOverview => 'La tua panoramica';

  @override
  String get settings => 'Impostazioni';

  @override
  String get assistant => 'Assistente';

  @override
  String sampleTransactionsAdded(Object count) {
    return 'Aggiunti $count movimenti di esempio';
  }

  @override
  String get welcome => 'Benvenuto!';

  @override
  String get welcomeMessage =>
      'Registra il tuo primo movimento oppure esplora l\'app con sei mesi di dati di esempio.';

  @override
  String get addTransaction => 'Aggiungi movimento';

  @override
  String get sampleData => 'Dati di esempio';

  @override
  String balanceOfMonth(Object month) {
    return 'Saldo di $month';
  }

  @override
  String savingsRate(Object percent) {
    return 'Risparmio $percent';
  }

  @override
  String expensesSameAs(Object month) {
    return 'Spese uguali a $month';
  }

  @override
  String expensesChangeVs(Object change, Object month) {
    return 'Spese $change rispetto a $month';
  }

  @override
  String get incomePlural => 'Entrate';

  @override
  String get expensesPlural => 'Uscite';

  @override
  String get dailyAverage => 'Media giornaliera';

  @override
  String overDays(Object days) {
    return 'su $days';
  }

  @override
  String get dayOne => 'giorno';

  @override
  String get dayMany => 'giorni';

  @override
  String get incomeOne => 'entrata';

  @override
  String get incomeMany => 'entrate';

  @override
  String get expenseOne => 'uscita';

  @override
  String get expenseMany => 'uscite';

  @override
  String get biggestExpense => 'Spesa più alta';

  @override
  String get noExpenses => 'Nessuna spesa';

  @override
  String get topCategory => 'Categoria top';

  @override
  String shareOfExpenses(Object percent) {
    return '$percent delle uscite';
  }

  @override
  String get noExpensesThisMonth => 'Nessuna spesa registrata in questo mese.';

  @override
  String get noIncomeThisMonth => 'Nessuna entrata registrata in questo mese.';

  @override
  String get whereYourMoneyGoes => 'Dove vanno i tuoi soldi';

  @override
  String get byCategory => 'Ripartizione per categoria';

  @override
  String get trend => 'Andamento';

  @override
  String get last6Months => 'Ultimi 6 mesi';

  @override
  String get avgIncomePerMonth => 'Media entrate / mese';

  @override
  String get avgExpensesPerMonth => 'Media uscite / mese';

  @override
  String get chartWillFill =>
      'Il grafico si riempirà man mano che registri movimenti.';

  @override
  String get latestTransactions => 'Ultimi movimenti';

  @override
  String get viewAll => 'Vedi tutti';

  @override
  String get noTransactionsThisMonth => 'Nessun movimento in questo mese.';

  @override
  String get yourAccounts => 'I tuoi conti';

  @override
  String netWorth(Object amount) {
    return 'Patrimonio $amount';
  }

  @override
  String get manage => 'Gestisci';

  @override
  String andMoreAccounts(Object accounts) {
    return 'e $accounts';
  }

  @override
  String get otherAccountOne => 'altro conto';

  @override
  String get otherAccountMany => 'altri conti';

  @override
  String itemDeleted(Object name) {
    return '\"$name\" eliminato';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get searchHintNoTags =>
      'Cerca per descrizione, categoria, conto o debito';

  @override
  String get searchHint =>
      'Cerca per descrizione, categoria, conto, etichetta…';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get all => 'Tutti';

  @override
  String get transfers => 'Trasferimenti';

  @override
  String get allAccounts => 'Tutti i conti';

  @override
  String get allTags => 'Tutte le etichette';

  @override
  String expensesTotal(Object amount) {
    return 'Uscite $amount';
  }

  @override
  String incomeTotal(Object amount) {
    return 'Entrate $amount';
  }

  @override
  String totalAmount(Object amount) {
    return 'Totale $amount';
  }

  @override
  String get transactionOne => 'movimento';

  @override
  String get transactionMany => 'movimenti';

  @override
  String get removeFilter => 'Rimuovi filtro';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get noTransactions => 'Nessun movimento';

  @override
  String get tryChangingFilters =>
      'Prova a cambiare i filtri, il conto o il testo di ricerca.';

  @override
  String get noTransactionsThisMonthTapPlus =>
      'Non ci sono movimenti in questo mese. Tocca + per aggiungerne uno.';

  @override
  String accountLabel(Object name) {
    return 'Conto: $name';
  }

  @override
  String get filteredItemOne => 'voce filtrata';

  @override
  String get filteredItemMany => 'voci filtrate';

  @override
  String get balance => 'Saldo';

  @override
  String get change => 'Variazione';

  @override
  String get transactionDate => 'Data del movimento';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseFromGallery => 'Scegli dalla galleria';

  @override
  String cannotOpenPhoto(Object error) {
    return 'Impossibile aprire la foto: $error';
  }

  @override
  String get receiptNoTotal =>
      'Non ho letto il totale: inseriscilo tu, il resto è compilato';

  @override
  String get receiptFilled => 'Compilato dallo scontrino: controlla e salva';

  @override
  String receiptReadFailed(Object error) {
    return 'Lettura dello scontrino non riuscita: $error';
  }

  @override
  String vouchersExceedAmount(Object amount) {
    return 'I buoni ($amount) superano l\'importo della spesa: i buoni non danno resto, togline qualcuno.';
  }

  @override
  String get chooseFromAndToAccounts =>
      'Scegli il conto di origine e quello di destinazione';

  @override
  String get accountsMustDiffer => 'I due conti devono essere diversi';

  @override
  String get enterAmountAboveZero => 'Inserisci un importo maggiore di zero';

  @override
  String get deleteTransferQ => 'Eliminare il trasferimento?';

  @override
  String get deleteTransactionQ => 'Eliminare il movimento?';

  @override
  String get cannotBeUndone => 'L\'operazione non può essere annullata.';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String debtPaidOffWithThis(Object name) {
    return 'Con questo pagamento \"$name\" è estinto';
  }

  @override
  String afterPaymentInstallmentsLeft(Object installments, Object amount) {
    return 'Dopo questo pagamento: $installments, restano $amount';
  }

  @override
  String afterPaymentInstallments(Object installments) {
    return 'Dopo questo pagamento: $installments';
  }

  @override
  String afterPaymentLeftOf(Object amount, Object total) {
    return 'Dopo questo pagamento restano $amount su $total';
  }

  @override
  String afterPaymentLeft(Object amount) {
    return 'Dopo questo pagamento restano $amount';
  }

  @override
  String get editTransfer => 'Modifica trasferimento';

  @override
  String get editTransaction => 'Modifica movimento';

  @override
  String get newTransfer => 'Nuovo trasferimento';

  @override
  String get account => 'Conto';

  @override
  String get chooseAccount => 'Scegli il conto';

  @override
  String get category => 'Categoria';

  @override
  String get chooseCategory => 'Scegli una categoria';

  @override
  String get newFeminine => 'Nuova';

  @override
  String get tags => 'Etichette';

  @override
  String get attachments => 'Allegati';

  @override
  String get date => 'Data';

  @override
  String get otherDate => 'Altra data';

  @override
  String get description => 'Descrizione';

  @override
  String get hintIncome => 'Es. Stipendio di novembre';

  @override
  String get hintExpense => 'Es. Spesa al supermercato';

  @override
  String get hintTransfer => 'Es. Accantonamento mensile';

  @override
  String get transferExplanation =>
      'Un trasferimento sposta denaro tra i tuoi conti: non conta né come entrata né come spesa nei report.';

  @override
  String get saveTransfer => 'Salva trasferimento';

  @override
  String get saveTransaction => 'Salva movimento';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get needTwoAccounts => 'Servono almeno due conti';

  @override
  String get needTwoAccountsMessage =>
      'Per spostare denaro crea un altro conto, ad esempio \"Contanti\" o \"Risparmi\".';

  @override
  String get createAccount => 'Crea un conto';

  @override
  String get from => 'Da';

  @override
  String get swap => 'Inverti';

  @override
  String fromTo(Object from, Object to) {
    return 'Da $from a $to';
  }

  @override
  String get amount => 'Importo';

  @override
  String get expenseKind => 'Spesa';

  @override
  String get transfer => 'Trasferimento';

  @override
  String get newAccount => 'Nuovo conto';

  @override
  String get readingReceipt => 'Leggo lo scontrino…';

  @override
  String get scanReceipt => 'Scansiona scontrino';

  @override
  String get receiptSentToOpenAi =>
      'La foto viene inviata a OpenAI per compilare la spesa; poi controlli e salvi tu.';

  @override
  String get tapAccountToSeeTransactions =>
      'Tocca un conto per vederne i movimenti';

  @override
  String get totalNetWorth => 'Patrimonio totale';

  @override
  String sumOfBalances(Object accounts) {
    return 'Somma dei saldi di $accounts';
  }

  @override
  String get accountOne => 'conto';

  @override
  String get accountMany => 'conti';

  @override
  String get createAnotherAccountToTransfer =>
      'Crea un altro conto per trasferire';

  @override
  String get transferAction => 'Trasferisci';

  @override
  String mealVouchersDetails(Object details) {
    return 'Buoni pasto · $details';
  }

  @override
  String goalReached(Object name) {
    return '$name: raggiunto';
  }

  @override
  String get addReceivedVouchers => 'Aggiungi buoni ricevuti';

  @override
  String get editAccount => 'Modifica conto';

  @override
  String get giveAccountTitle => 'Dai un titolo al conto';

  @override
  String get accountNameExists => 'Esiste già un conto con questo nome';

  @override
  String get invalidAmount => 'Importo non valido';

  @override
  String get preview => 'Anteprima';

  @override
  String currentBalance(Object amount) {
    return 'Saldo attuale $amount';
  }

  @override
  String get title => 'Titolo';

  @override
  String get accountNameHint =>
      'Es. Conto corrente, Contanti, Carta di credito';

  @override
  String get initialBalance => 'Saldo iniziale';

  @override
  String get initialBalanceHelpNew =>
      'Quanto c\'è oggi sul conto. Usa il segno meno per una carta di credito o un debito.';

  @override
  String get initialBalanceHelp =>
      'Il saldo del conto prima di tutti i movimenti registrati.';

  @override
  String get color => 'Colore';

  @override
  String get icon => 'Icona';

  @override
  String get createAccountAction => 'Crea conto';

  @override
  String get deleteAccount => 'Elimina conto';

  @override
  String get cannotDelete => 'Impossibile eliminare';

  @override
  String get needOneAccount =>
      'Serve almeno un conto su cui registrare i movimenti. Puoi rinominare questo conto invece di eliminarlo.';

  @override
  String get gotIt => 'Ho capito';

  @override
  String deleteNamedQ(Object name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get accountEmptyZero => 'Il conto non ha movimenti e il saldo è zero.';

  @override
  String theBalanceOf(Object amount) {
    return 'il saldo di $amount';
  }

  @override
  String mergeIntoAccount(Object what) {
    return '$what verranno uniti al conto che scegli. Gli eventuali trasferimenti tra i due conti verranno eliminati perché diventerebbero interni.';
  }

  @override
  String get andSeparator => ' e ';

  @override
  String get mergeAndDelete => 'Unisci ed elimina';

  @override
  String get budgetsAndCategories => 'Budget e categorie';

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get expensesTab => 'Spese';

  @override
  String get noCategories => 'Nessuna categoria';

  @override
  String get createIncomeCategory =>
      'Crea una categoria per classificare le tue entrate.';

  @override
  String get createExpenseCategory =>
      'Crea una categoria per classificare le tue spese.';

  @override
  String get oneTransaction => '1 movimento';

  @override
  String transactionsCount(Object count) {
    return '$count movimenti';
  }

  @override
  String get nameTheCategory => 'Dai un nome alla categoria';

  @override
  String get categoryNameExists => 'Esiste già una categoria con questo nome';

  @override
  String get editCategory => 'Modifica categoria';

  @override
  String get name => 'Nome';

  @override
  String get categoryNameHint => 'Es. Palestra';

  @override
  String get monthlyBudgetOptional => 'Budget mensile (facoltativo)';

  @override
  String get noLimit => 'Nessun limite';

  @override
  String get budgetHelper => 'Ti avviso quando ti avvicini al limite.';

  @override
  String get createCategory => 'Crea categoria';

  @override
  String get deleteCategory => 'Elimina categoria';

  @override
  String get categoryHasNoTransactions =>
      'La categoria non ha movimenti associati.';

  @override
  String cannotMoveTransactions(Object name, Object count, Object kind) {
    return '\"$name\" ha $count movimenti e non esiste un\'altra categoria di $kind in cui spostarli. Creane una e riprova.';
  }

  @override
  String get incomeWord => 'entrate';

  @override
  String get expensesWord => 'spese';

  @override
  String get oneTransactionMoveIt =>
      'C\'è 1 movimento in questa categoria. Scegli dove spostarlo:';

  @override
  String transactionsMoveThem(Object count) {
    return 'Ci sono $count movimenti in questa categoria. Scegli dove spostarli:';
  }

  @override
  String get moveAndDelete => 'Sposta ed elimina';

  @override
  String get newTag => 'Nuova etichetta';

  @override
  String get noTags => 'Nessuna etichetta';

  @override
  String get tagsEmptyMessage =>
      'Le etichette raggruppano movimenti di categorie diverse, come \"Vacanza Sardegna\" o \"Lavori casa\". Creane una qui o direttamente da un movimento.';

  @override
  String get edit => 'Modifica';

  @override
  String removeNamed(Object name) {
    return 'Togli $name';
  }

  @override
  String get addTag => 'Aggiungi etichetta';

  @override
  String get tagNameHint => 'Es. Vacanza Sardegna';

  @override
  String get searchOrCreateTag => 'Cerca o crea un\'etichetta';

  @override
  String createNamed(Object name) {
    return 'Crea \"$name\"';
  }

  @override
  String get tagsPickerEmpty =>
      'Le etichette raggruppano movimenti di categorie diverse: scrivi un nome per creare la prima.';

  @override
  String doneWithTags(Object tags) {
    return 'Fatto · $tags';
  }

  @override
  String get tagOne => 'etichetta';

  @override
  String get tagMany => 'etichette';

  @override
  String get nameTheTag => 'Dai un nome all\'etichetta';

  @override
  String get tagNameExists => 'Esiste già un\'etichetta con questo nome';

  @override
  String get noTransactionUsesTag => 'Nessun movimento usa questa etichetta.';

  @override
  String tagWillBeRemovedFrom(Object transactions) {
    return 'L\'etichetta verrà tolta da $transactions: i movimenti restano.';
  }

  @override
  String get editTag => 'Modifica etichetta';

  @override
  String get createTag => 'Crea etichetta';

  @override
  String get deleteTag => 'Elimina etichetta';

  @override
  String get welcomeToFinancee => 'Benvenuto in Financee';

  @override
  String get currency => 'Valuta';

  @override
  String get savedAmountsNotConverted =>
      'Gli importi già salvati non vengono convertiti';

  @override
  String currencySet(Object name, Object code) {
    return 'Valuta impostata: $name ($code)';
  }

  @override
  String get howAmountsAreShown => 'Come vengono mostrati tutti gli importi';

  @override
  String exampleAmount(Object amount) {
    return 'Esempio: $amount';
  }

  @override
  String get loadSampleDataQ => 'Caricare i dati di esempio?';

  @override
  String get loadSampleDataMessage =>
      'Verranno aggiunti circa 170 movimenti e trasferimenti degli ultimi sei mesi, più i conti \"Contanti\" e \"Risparmi\" se mancano. I tuoi dati restano invariati.';

  @override
  String get load => 'Carica';

  @override
  String sampleTransactionsTransfersAdded(Object count) {
    return 'Aggiunti $count movimenti e trasferimenti di esempio';
  }

  @override
  String get deleteAllTransactionsQ => 'Eliminare tutti i movimenti?';

  @override
  String deleteAllTransactionsMessage(Object count) {
    return 'Verranno eliminati definitivamente $count movimenti e tutti i trasferimenti tra conti. Conti, categorie, debiti e obiettivi restano (i debiti senza pagamenti). Se vuoi conservarli, esporta prima un backup.';
  }

  @override
  String get deleteAll => 'Elimina tutto';

  @override
  String transactionsDeleted(Object count) {
    return 'Eliminati $count movimenti';
  }

  @override
  String get appearance => 'Aspetto';

  @override
  String get chooseTheme => 'Scegli il tema dell\'app';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacySubtitle =>
      'Saldi e conti coperti da •••• finché non tocchi l\'occhio';

  @override
  String get hideBalancesOnStart => 'Nascondi saldi all\'avvio';

  @override
  String get hideBalancesOnStartSubtitle =>
      'Saldo del mese, patrimonio e saldi dei conti non sono in chiaro quando apri l\'app';

  @override
  String get data => 'Dati';

  @override
  String get savedOnlyOnDevice => 'Salvati solo su questo dispositivo';

  @override
  String savedTransactionsOnDevice(Object transactions) {
    return '$transactions su questo dispositivo';
  }

  @override
  String get savedTransactionOne => 'movimento salvato';

  @override
  String get savedTransactionMany => 'movimenti salvati';

  @override
  String get loadSampleData => 'Carica dati di esempio';

  @override
  String get sixMonthsRealistic => 'Sei mesi di movimenti realistici';

  @override
  String get deleteAllTransactions => 'Elimina tutti i movimenti';

  @override
  String get deleteAllSubtitle =>
      'Conti, categorie, debiti e obiettivi non vengono toccati';

  @override
  String get openSourceLicenses => 'Licenze open source';

  @override
  String get versionLabel => 'Financee · versione 1.0.0';

  @override
  String get work => 'Lavoro';

  @override
  String get workSubtitle => 'Contratto, retribuzione e benefit';

  @override
  String get salaryRalRat => 'Stipendio: RAL e RAT';

  @override
  String get salaryTileEmpty =>
      'Com\'è composta la tua retribuzione, con lo storico';

  @override
  String salaryTileRal(Object title, Object amount) {
    return '$title · RAL $amount';
  }

  @override
  String get organize => 'Organizza';

  @override
  String get organizeSubtitle =>
      'Categorie, budget, etichette e schede della barra';

  @override
  String get oneBudgetOverThreshold => '1 budget oltre la soglia';

  @override
  String budgetsOverThreshold(Object count) {
    return '$count budget oltre la soglia';
  }

  @override
  String get budgetsTileSubtitle =>
      'Categorie di entrate e uscite, limiti di spesa mensili';

  @override
  String get tagsTileSubtitle => 'Raggruppa movimenti di categorie diverse';

  @override
  String tagsAndOthers(Object names, Object count) {
    return '$names e altre $count';
  }

  @override
  String get tabOrder => 'Ordine delle schede';

  @override
  String get tabOrderSubtitle =>
      'Tieni premuta una scheda della barra e trascinala dove vuoi';

  @override
  String get reset => 'Ripristina';

  @override
  String get language => 'Lingua';

  @override
  String get languageSubtitle => 'Testi, date e numeri dell\'app';

  @override
  String get deviceLanguage => 'Lingua del dispositivo';

  @override
  String deviceLanguageNow(Object language) {
    return 'Lingua del dispositivo ($language)';
  }

  @override
  String overBy(Object amount) {
    return 'Superato di $amount';
  }

  @override
  String remaining(Object amount) {
    return 'Restano $amount';
  }

  @override
  String atThisPaceSpend(Object amount, Object limit) {
    return 'A questo ritmo spenderai $amount su $limit';
  }

  @override
  String amountOf(Object amount, Object total) {
    return '$amount su $total';
  }

  @override
  String get budgetExceeded => 'Budget superato';

  @override
  String get withinBudget => 'Entro il budget';

  @override
  String get willExceedAtPace => 'A questo ritmo supererai il budget';

  @override
  String get willStayAtPace => 'A questo ritmo resterai nel budget';

  @override
  String get add => 'Aggiungi';

  @override
  String budgetsOfMonth(Object month) {
    return 'Budget di $month';
  }

  @override
  String spentOf(Object amount, Object total) {
    return 'Speso $amount su $total';
  }

  @override
  String get budgetAlerts => 'Avvisi dei budget';

  @override
  String get budgetsEmptyMessage =>
      'Fissa un limite di spesa mensile per una categoria: vedrai quanto ti resta e verrai avvisato quando ti avvicini al limite.';

  @override
  String get oneBudgetExceeded => '1 budget superato';

  @override
  String budgetsExceeded(Object count) {
    return '$count budget superati';
  }

  @override
  String get oneBudgetNearLimit => '1 budget vicino al limite';

  @override
  String budgetsNearLimit(Object count) {
    return '$count budget vicini al limite';
  }

  @override
  String get newBudget => 'Nuovo budget';

  @override
  String budgetOf(Object name) {
    return 'Budget di $name';
  }

  @override
  String get limitPerMonth => 'Limite di spesa per ogni mese.';

  @override
  String get monthlyBudget => 'Budget mensile';

  @override
  String get createBudget => 'Crea budget';

  @override
  String get saveBudget => 'Salva budget';

  @override
  String get deleteBudget => 'Elimina budget';

  @override
  String get budgetAlertsExplanation =>
      'Ti avviso quando una categoria arriva a questa percentuale del budget e quando lo supera.';

  @override
  String get notifications => 'Notifiche';

  @override
  String get alsoOutsideAppNoAmounts =>
      'Anche fuori dall\'app, senza importi nel testo.';

  @override
  String get notificationsPermissionDenied =>
      'Permesso negato: attiva le notifiche di Financee nelle impostazioni del telefono.';

  @override
  String budgetOverMessage(Object name, Object month, Object percent) {
    return '$name: hai superato il budget di $month ($percent).';
  }

  @override
  String budgetUsedMessage(Object name, Object percent, Object month) {
    return '$name: hai usato il $percent del budget di $month.';
  }

  @override
  String get budgetChannel => 'Budget';

  @override
  String get budgetChannelDescription =>
      'Avvisi quando una categoria si avvicina al budget o lo supera.';

  @override
  String get budgetAlmostUsed => 'Budget quasi finito';

  @override
  String get everyWeek => 'Ogni settimana';

  @override
  String get everyMonth => 'Ogni mese';

  @override
  String get every2Months => 'Ogni 2 mesi';

  @override
  String get every3Months => 'Ogni 3 mesi';

  @override
  String get every6Months => 'Ogni 6 mesi';

  @override
  String get everyYear => 'Ogni anno';

  @override
  String get weekly => 'Settimanale';

  @override
  String get monthly => 'Mensile';

  @override
  String get bimonthly => 'Bimestrale';

  @override
  String get quarterly => 'Trimestrale';

  @override
  String get semiannual => 'Semestrale';

  @override
  String get yearly => 'Annuale';

  @override
  String get sameDay => 'Il giorno stesso';

  @override
  String get oneDayBefore => '1 giorno prima';

  @override
  String get oneWeekBefore => 'Una settimana prima';

  @override
  String daysBefore(Object count) {
    return '$count giorni prima';
  }

  @override
  String get todayLower => 'oggi';

  @override
  String get tomorrowLower => 'domani';

  @override
  String get yesterdayLower => 'ieri';

  @override
  String inDays(Object count) {
    return 'tra $count giorni';
  }

  @override
  String daysAgo(Object count) {
    return '$count giorni fa';
  }

  @override
  String get dueToday => 'scade oggi';

  @override
  String get dueTomorrow => 'scade domani';

  @override
  String dueInDays(Object count) {
    return 'scade tra $count giorni';
  }

  @override
  String get recurringExpenseComing => 'Spesa ricorrente in arrivo';

  @override
  String get recurringExpenses => 'Spese ricorrenti';

  @override
  String get list => 'Elenco';

  @override
  String get calendar => 'Calendario';

  @override
  String get noRecurringExpenses => 'Nessuna spesa ricorrente';

  @override
  String get recurringEmptyMessage =>
      'Aggiungi affitto, bollette e abbonamenti: alle scadenze la spesa si registra da sola o dopo una tua conferma, e puoi ricevere un promemoria qualche giorno prima.';

  @override
  String get addRecurringExpense => 'Aggiungi spesa ricorrente';

  @override
  String get activeExpenseOne => 'spesa attiva';

  @override
  String get activeExpenseMany => 'spese attive';

  @override
  String aboutPerMonth(Object amount) {
    return 'Circa $amount al mese';
  }

  @override
  String get toConfirm => 'Da confermare';

  @override
  String get oneDueArrived => 'Una scadenza è arrivata';

  @override
  String duesArrived(Object count) {
    return '$count scadenze sono arrivate';
  }

  @override
  String get ended => 'Terminate';

  @override
  String get noMoreDues => 'Non hanno più scadenze';

  @override
  String nextDue(Object date, Object when) {
    return 'prossima $date ($when)';
  }

  @override
  String get debtPaidOff => 'debito saldato';

  @override
  String endedOn(Object date) {
    return 'terminata il $date';
  }

  @override
  String get automatic => 'Automatica';

  @override
  String get withConfirmation => 'Con conferma';

  @override
  String debtRemaining(Object name, Object amount) {
    return '$name: restano $amount';
  }

  @override
  String get noDuesThisMonth => 'Nessuna scadenza in questo mese.';

  @override
  String monthDuesTotal(Object amount, Object dues) {
    return 'In tutto $amount in $dues.';
  }

  @override
  String get dueOne => 'scadenza';

  @override
  String get dueMany => 'scadenze';

  @override
  String inTotal(Object amount) {
    return 'In tutto $amount.';
  }

  @override
  String get noRecurringThisDay => 'Nessuna spesa ricorrente in questo giorno.';

  @override
  String expenseRecorded(Object name) {
    return '$name: spesa registrata';
  }

  @override
  String dueSkipped(Object name, Object date) {
    return '$name: scadenza del $date saltata';
  }

  @override
  String dueOnAccount(Object weekday, Object date, Object account) {
    return 'Scadenza di $weekday $date · $account';
  }

  @override
  String debtPaymentRemaining(Object name, Object amount) {
    return '\nPagamento di $name: restano $amount';
  }

  @override
  String get amountPaid => 'Importo pagato';

  @override
  String get recordExpense => 'Registra spesa';

  @override
  String get skipThisDue => 'Salta questa scadenza';

  @override
  String get recorded => 'Registrata';

  @override
  String get notRecorded => 'Non registrata';

  @override
  String get recordsItself => 'Si registra da sola';

  @override
  String get record => 'Registra';

  @override
  String get otherAmount => 'Altro importo';

  @override
  String get skip => 'Salta';

  @override
  String get recurringCardEmpty =>
      'Affitto, bollette, abbonamenti: aggiungili una volta e si registrano alle scadenze, con un promemoria.';

  @override
  String get viewAllFeminine => 'Vedi tutte';

  @override
  String andMoreToConfirm(Object count) {
    return 'e altre $count da confermare';
  }

  @override
  String get noDuesNext14Days => 'Nessuna scadenza nei prossimi 14 giorni.';

  @override
  String get recurringChannelDescription =>
      'Promemoria delle scadenze delle spese ricorrenti.';

  @override
  String get recordedOneRecurring => 'Registrata 1 spesa ricorrente';

  @override
  String recordedRecurring(Object count) {
    return 'Registrate $count spese ricorrenti';
  }

  @override
  String get firstDue => 'Prima scadenza';

  @override
  String get lastDueBy => 'Ultima scadenza entro il';

  @override
  String get writeDescription => 'Scrivi una descrizione';

  @override
  String get endBeforeStart => 'La fine non può essere prima dell\'inizio';

  @override
  String get notificationsNotAllowedReminder =>
      'Notifiche non consentite: attivale nelle impostazioni del telefono per ricevere il promemoria.';

  @override
  String get deleteRecurringMessage =>
      'Non verranno più create spese per le prossime scadenze. Le spese già registrate restano tra i movimenti.';

  @override
  String get newRecurringExpense => 'Nuova spesa ricorrente';

  @override
  String get editRecurringExpense => 'Modifica spesa ricorrente';

  @override
  String get recurringNameHint => 'Es. Affitto, Bolletta luce, Netflix';

  @override
  String get expectedAmountHelp =>
      'L\'importo previsto: confermando una scadenza puoi cambiarlo (es. una bolletta più alta).';

  @override
  String get linkedDebt => 'Debito collegato';

  @override
  String get noneMasculine => 'Nessuno';

  @override
  String get linkDebtHelp =>
      'Se è la rata di un prestito o un rimborso, collegala: ogni scadenza registrata riduce il debito.';

  @override
  String linkedDebtPaidOff(Object name) {
    return '$name è saldato: non ci sono più scadenze.';
  }

  @override
  String linkedDebtHelp(Object name, Object amount) {
    return 'Ogni scadenza registrata è un pagamento di $name (restano $amount). Quando è saldato, le scadenze si fermano da sole.';
  }

  @override
  String get frequency => 'Frequenza';

  @override
  String get endOptional => 'Fine (facoltativa)';

  @override
  String get noneFeminine => 'Nessuna';

  @override
  String get removeEnd => 'Togli la fine';

  @override
  String get noDuesFromToday => 'Nessuna scadenza da oggi in poi.';

  @override
  String nextDueDate(Object weekday, Object date) {
    return 'Prossima scadenza: $weekday $date.';
  }

  @override
  String get recordPastDueToo => 'Registra anche la scadenza passata';

  @override
  String recordPastDuesToo(Object count) {
    return 'Registra anche le $count scadenze passate';
  }

  @override
  String get leaveOffIfAlreadyEntered =>
      'Se le hai già inserite tra i movimenti lascialo spento.';

  @override
  String get onDueDate => 'Alla scadenza';

  @override
  String get askConfirmation => 'Chiedi conferma';

  @override
  String get recordAutomatically => 'Registra da sola';

  @override
  String get autoRecordHelp =>
      'La spesa viene aggiunta ai movimenti da sola, il giorno della scadenza (o alla prima apertura dell\'app dopo).';

  @override
  String get confirmRecordHelp =>
      'La scadenza compare tra quelle da confermare: la registri con un tocco, cambiando l\'importo se serve, o la salti.';

  @override
  String get reminder => 'Promemoria';

  @override
  String reminderAtHour(Object hour) {
    return 'Una notifica alle $hour del mattino.';
  }

  @override
  String get notificationsOnApps =>
      'Le notifiche arrivano sull\'app per Android e iPhone.';

  @override
  String get createRecurringExpense => 'Crea spesa ricorrente';

  @override
  String get deleteRecurringExpense => 'Elimina spesa ricorrente';

  @override
  String installmentsPaidOne(Object paid, Object total) {
    return '$paid rata su $total pagata';
  }

  @override
  String installmentsPaidMany(Object paid, Object total) {
    return '$paid rate su $total pagate';
  }

  @override
  String paidOffInstallments(Object count) {
    return 'Estinto · $count rate';
  }

  @override
  String paidOffPayments(Object payments) {
    return 'Estinto · $payments';
  }

  @override
  String get paymentOne => 'pagamento';

  @override
  String get paymentMany => 'pagamenti';

  @override
  String installmentsRemaining(Object installments, Object amount) {
    return '$installments · restano $amount';
  }

  @override
  String remainingOf(Object amount, Object total) {
    return 'Restano $amount su $total';
  }

  @override
  String get debts => 'Debiti';

  @override
  String get debtsSubtitleEmpty => 'Prestiti e rate da restituire';

  @override
  String get allPaidOff => 'Tutti estinti';

  @override
  String remainingToRepay(Object amount) {
    return 'Restano $amount da restituire';
  }

  @override
  String get newDebt => 'Nuovo debito';

  @override
  String get debtsEmptyMessage =>
      'Crea un debito (es. un prestito) e collega le spese con cui lo restituisci: vedrai quanto manca per estinguerlo.';

  @override
  String get paidOff => 'Estinto';

  @override
  String installmentsLeft(Object installments) {
    return 'Restano $installments';
  }

  @override
  String get installmentOne => 'rata';

  @override
  String get installmentMany => 'rate';

  @override
  String get nameTheDebt => 'Dai un nome al debito';

  @override
  String get enterInstallmentAmount => 'Inserisci l\'importo della rata';

  @override
  String get enterInstallmentCount => 'Inserisci quante rate sono in tutto';

  @override
  String get cannotExceedTotalInstallments =>
      'Non possono essere più delle rate totali';

  @override
  String get editDebt => 'Modifica debito';

  @override
  String get totalAmountLabel => 'Importo totale';

  @override
  String get inInstallments => 'A rate';

  @override
  String get installmentsDebtHelp =>
      'Per prestiti e finanziamenti: indichi la rata, quante sono e quante ne hai già pagate. Ogni spesa collegata paga le rate successive. Gli interessi non si calcolano: il totale è rata × numero di rate.';

  @override
  String get amountDebtHelp =>
      'Per gli acquisti divisi in poche rate, come PayPal in 3 rate o Klarna, o per soldi da restituire a qualcuno: indichi il totale e ogni spesa collegata lo riduce.';

  @override
  String get installmentDebtNameHint =>
      'Es. Prestito auto, Mutuo, Finanziamento divano';

  @override
  String get amountDebtNameHint =>
      'Es. PayPal in 3 rate, Klarna, Soldi da Marco';

  @override
  String get installmentAmount => 'Importo della rata';

  @override
  String get installmentCount => 'Numero di rate';

  @override
  String get installmentCountHint => 'Es. 60';

  @override
  String get installmentsAlreadyPaid => 'Rate già pagate';

  @override
  String get alreadyPaidHelp =>
      'Le rate già pagate sono quelle saldate prima di registrarle qui: contano come restituite.';

  @override
  String get amountToRepay => 'Importo da restituire';

  @override
  String get amountToRepayHelp =>
      'Quanto devi restituire in tutto. Ogni spesa che colleghi al debito lo riduce, fino a estinguerlo.';

  @override
  String get createDebt => 'Crea debito';

  @override
  String debtTotalAllPaid(Object total, Object count) {
    return 'Totale $total: tutte le $count rate sono già pagate, il debito risulterà estinto.';
  }

  @override
  String debtTotalSummary(
    Object total,
    Object paid,
    Object left,
    Object installments,
  ) {
    return 'Totale $total$paid. Restano $left in $installments.';
  }

  @override
  String alreadyPaidAmount(Object amount) {
    return ', già pagati $amount';
  }

  @override
  String get debtHasNoPayments => 'Il debito non ha pagamenti collegati.';

  @override
  String get linkedPaymentStays =>
      'Il pagamento collegato resta tra i movimenti, senza debito.';

  @override
  String linkedPaymentsStay(Object count) {
    return 'I $count pagamenti collegati restano tra i movimenti, senza debito.';
  }

  @override
  String get debtNotFound => 'Debito non trovato';

  @override
  String get maybeDeleted => 'Forse è stato eliminato.';

  @override
  String get deleteDebt => 'Elimina debito';

  @override
  String get recordPayment => 'Registra un pagamento';

  @override
  String get recurringExpense => 'Spesa ricorrente';

  @override
  String get debtPaidOffDuesStopped =>
      'Debito saldato: le scadenze si sono fermate';

  @override
  String paidOffOnDate(Object date) {
    return 'Saldato il $date pagando ogni scadenza';
  }

  @override
  String get eachDueIsPayment => 'Ogni scadenza registrata è un pagamento';

  @override
  String get remainingAfterEachPayment => 'Quanto restava dopo ogni pagamento';

  @override
  String get payments => 'Pagamenti';

  @override
  String get noLinkedPayments => 'Nessun pagamento collegato';

  @override
  String paymentsLastOn(Object payments, Object date) {
    return '$payments · ultimo il $date';
  }

  @override
  String get noPayments => 'Nessun pagamento';

  @override
  String get noPaymentsMessage =>
      'Registra un pagamento da qui oppure, quando inserisci una spesa, scegli questo debito.';

  @override
  String get debtPaidOffTitle => 'Debito estinto';

  @override
  String get remainingLabel => 'Restano';

  @override
  String get allRepaid => 'Tutto restituito';

  @override
  String get repaid => 'Restituiti';

  @override
  String get debtTotal => 'Totale del debito';

  @override
  String get installment => 'Rata';

  @override
  String get installmentsPaid => 'Rate pagate';

  @override
  String countOfTotal(Object count, Object total) {
    return '$count di $total';
  }

  @override
  String get recordedPayments => 'Pagamenti registrati';

  @override
  String paidBeforeRecording(Object installments) {
    return '$installments prima di registrare i pagamenti qui.';
  }

  @override
  String get paidInstallmentOne => 'rata pagata';

  @override
  String get paidInstallmentMany => 'rate pagate';

  @override
  String overpaidBy(Object amount) {
    return 'Hai pagato $amount più del totale del debito.';
  }

  @override
  String get overpaid => 'Hai pagato più del totale del debito.';

  @override
  String get goalReachedTitle => 'Obiettivo raggiunto';

  @override
  String deadlinePassedOn(Object date) {
    return 'Scadenza passata il $date';
  }

  @override
  String onTrackFor(Object date) {
    return 'In linea per il $date';
  }

  @override
  String atCurrentPace(Object when) {
    return 'Al ritmo attuale: $when';
  }

  @override
  String behindFor(Object date) {
    return 'In ritardo per il $date';
  }

  @override
  String get balanceStalled => 'Saldo fermo negli ultimi mesi';

  @override
  String get noDeadline => 'Nessuna scadenza';

  @override
  String byDate(Object date) {
    return 'Entro il $date';
  }

  @override
  String goalReachedExtra(Object amount) {
    return 'Obiettivo raggiunto, con $amount in più. Puoi alzarlo o crearne uno nuovo.';
  }

  @override
  String get goalReachedRaise =>
      'Obiettivo raggiunto! Puoi alzarlo o crearne uno nuovo.';

  @override
  String goalOverdueVisible(Object date, Object amount) {
    return 'La scadenza del $date è passata e mancano ancora $amount. Puoi spostarla dalla modifica dell\'obiettivo.';
  }

  @override
  String goalOverdueHidden(Object date) {
    return 'La scadenza del $date è passata. Puoi spostarla dalla modifica dell\'obiettivo.';
  }

  @override
  String goalOnTrackVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  ) {
    return 'Sei in linea: per arrivare al $date servono $needed al mese e negli ultimi 3 mesi ne hai messi da parte in media $pace$when.';
  }

  @override
  String goalWhenAtPace(Object when) {
    return ' (al ritmo attuale ci arrivi a $when)';
  }

  @override
  String goalOnTrackHidden(Object date, Object when) {
    return 'Sei in linea per arrivare al $date$when.';
  }

  @override
  String goalPaceVisible(Object pace, Object when) {
    return 'Negli ultimi 3 mesi hai messo da parte in media $pace al mese: a questo ritmo lo raggiungi a $when.';
  }

  @override
  String goalPaceHidden(Object when) {
    return 'A questo ritmo lo raggiungi a $when.';
  }

  @override
  String goalBehindVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  ) {
    return 'Per arrivare al $date servono $needed al mese, ma negli ultimi 3 mesi ne hai messi da parte in media $pace$when.';
  }

  @override
  String goalWhenThisPace(Object when) {
    return ': a questo ritmo ci arrivi a $when';
  }

  @override
  String goalBehindHidden(Object date, Object when) {
    return 'Al ritmo attuale non arrivi entro il $date$when.';
  }

  @override
  String goalWhenShort(Object when) {
    return ' (ci arrivi a $when)';
  }

  @override
  String get goalStalled =>
      'Negli ultimi 3 mesi il saldo del conto non è cresciuto.';

  @override
  String goalStalledNeeded(Object date, Object needed) {
    return 'Negli ultimi 3 mesi il saldo del conto non è cresciuto: per arrivare al $date servono $needed al mese.';
  }

  @override
  String goalUnknownMissing(Object amount) {
    return 'Mancano $amount. Dopo qualche settimana di movimenti vedrai a che ritmo stai risparmiando.';
  }

  @override
  String goalNeededPerMonth(Object date, Object needed) {
    return 'Per arrivare al $date servono $needed al mese.';
  }

  @override
  String get goalAfterFewWeeks =>
      'Dopo qualche settimana di movimenti vedrai a che ritmo stai risparmiando.';

  @override
  String deadlineDate(Object date) {
    return 'Scadenza: $date.';
  }

  @override
  String accountBalanceOfTarget(Object account, Object amount, Object total) {
    return '$account · $amount su $total';
  }

  @override
  String get savingsGoals => 'Obiettivi di risparmio';

  @override
  String get goalsSubtitleEmpty => 'Un traguardo per il saldo di un conto';

  @override
  String get allReached => 'Tutti raggiunti';

  @override
  String goalsToReach(Object count, Object reached) {
    return '$count da raggiungere$reached';
  }

  @override
  String get reachedOne => 'raggiunto';

  @override
  String get reachedMany => 'raggiunti';

  @override
  String get newGoal => 'Nuovo obiettivo';

  @override
  String get goalsEmptyMessage =>
      'Dai un obiettivo a un conto (es. 5.000 € su \"Risparmi\" entro fine anno): vedrai quanto manca, quanto mettere da parte ogni mese e se sei in linea.';

  @override
  String get oneToReach => '1 da raggiungere';

  @override
  String countToReach(Object count) {
    return '$count da raggiungere';
  }

  @override
  String get byWhenReach => 'Entro quando vuoi raggiungerlo?';

  @override
  String get nameTheGoal => 'Dai un nome all\'obiettivo';

  @override
  String get newSavingsGoal => 'Nuovo obiettivo di risparmio';

  @override
  String get editGoal => 'Modifica obiettivo';

  @override
  String get chooseGoalAccount =>
      'Scegli il conto su cui metti da parte i soldi: il suo saldo è quanto hai già risparmiato.';

  @override
  String get chooseAnAccount => 'Scegli un conto';

  @override
  String get allAccountsHaveGoal => 'Tutti i conti hanno già un obiettivo';

  @override
  String get createDedicatedAccount =>
      'Crea un conto dedicato, ad esempio \"Risparmi\" o \"Vacanze\", e collega lì il nuovo obiettivo.';

  @override
  String get goalNameHint => 'Es. Fondo emergenza, Vacanze, Auto nuova';

  @override
  String get balanceToReach => 'Saldo da raggiungere';

  @override
  String get deadlineOptional => 'Scadenza (facoltativa)';

  @override
  String get chooseDate => 'Scegli una data';

  @override
  String get createGoal => 'Crea obiettivo';

  @override
  String alreadyOnAccount(Object account, Object amount) {
    return 'Su \"$account\" ci sono già $amount.';
  }

  @override
  String balanceCountsForGoal(Object account) {
    return 'Il saldo di \"$account\" conta già per l\'obiettivo.';
  }

  @override
  String goalAlreadyReachedWith(Object amount, Object account) {
    return 'Con $amount su \"$account\" l\'obiettivo è già raggiunto.';
  }

  @override
  String get goalAlreadyReachedCurrent =>
      'Con il saldo attuale l\'obiettivo è già raggiunto.';

  @override
  String aboutPerMonthUntil(Object amount, Object date) {
    return ': circa $amount al mese fino al $date';
  }

  @override
  String alreadyHaveMissing(Object amount, Object missing, Object perMonth) {
    return 'Hai già $amount, mancano $missing$perMonth.';
  }

  @override
  String get currentBalanceCountsForGoal =>
      'Il saldo attuale del conto conta già per l\'obiettivo.';

  @override
  String accountAndTransactionsStay(Object account) {
    return 'Il conto \"$account\" e i suoi movimenti restano.';
  }

  @override
  String get goalNotFound => 'Obiettivo non trovato';

  @override
  String get deleteGoal => 'Elimina obiettivo';

  @override
  String get addMoney => 'Aggiungi soldi';

  @override
  String get balanceTrend => 'Andamento del saldo';

  @override
  String balanceTrendSubtitle(Object account) {
    return '\"$account\" nell\'ultimo anno, con la linea dell\'obiettivo';
  }

  @override
  String amountPerMonth(Object amount) {
    return '$amount al mese';
  }

  @override
  String accountReached(Object account) {
    return '$account · raggiunto';
  }

  @override
  String accountPutAside(Object account) {
    return '$account · messi da parte';
  }

  @override
  String get goal => 'Obiettivo';

  @override
  String get toGo => 'Mancano';

  @override
  String get deadline => 'Scadenza';

  @override
  String get needed => 'Servono';

  @override
  String get paceLast3Months => 'Ritmo (ultimi 3 mesi)';

  @override
  String goalAmount(Object amount) {
    return 'Obiettivo $amount';
  }

  @override
  String balanceAmount(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String vouchersCount(Object count) {
    return '$count buoni';
  }

  @override
  String get voucherOne => 'buono';

  @override
  String get voucherMany => 'buoni';

  @override
  String get mealVoucherAccountReady =>
      'Conto \"Buoni pasto\" pronto: aggiungi i buoni che hai e usali nelle spese';

  @override
  String get addVouchers => 'Aggiungi buoni';

  @override
  String get mealVoucherAccount => 'Conto dei buoni pasto';

  @override
  String get noneDisableVouchers => 'Nessuno: disattiva i buoni';

  @override
  String get accountAndTransactionsStayShort =>
      'Il conto e i suoi movimenti restano';

  @override
  String vouchersDisabled(Object name) {
    return 'Buoni pasto disattivati. \"$name\" resta tra i tuoi conti.';
  }

  @override
  String get mealVouchers => 'Buoni pasto';

  @override
  String get mealVouchersSubtitleOff =>
      'Gestiscili come un conto e usali per pagare una parte delle spese';

  @override
  String get mealVouchersSubtitleOn =>
      'Nelle spese puoi pagare una parte con i buoni';

  @override
  String get voucherValue => 'Valore di un buono';

  @override
  String get voucherValueSubtitle => 'Serve a contare i buoni nelle spese';

  @override
  String get enableMealVouchers => 'Attiva i buoni pasto';

  @override
  String get enableMealVouchersSubtitle =>
      'Crea il conto \"Buoni pasto\" su cui caricare i buoni ricevuti';

  @override
  String voucherAccountNamed(Object name) {
    return 'Conto dei buoni: $name';
  }

  @override
  String get addReceivedVouchersSubtitle =>
      'Es. i buoni del mese: entrano nel conto come entrata';

  @override
  String get enterValueAboveZero => 'Inserisci un valore maggiore di zero';

  @override
  String get singleVoucherValue => 'Quanto vale un singolo buono pasto';

  @override
  String get save => 'Salva';

  @override
  String get dateVouchersReceived => 'Data in cui hai ricevuto i buoni';

  @override
  String vouchersAddedTo(Object vouchers, Object amount, Object account) {
    return 'Aggiunti $vouchers ($amount) a \"$account\"';
  }

  @override
  String get vouchersReceived => 'Buoni ricevuti';

  @override
  String get enableVouchersFirst =>
      'Attiva prima i buoni pasto nelle impostazioni.';

  @override
  String vouchersGoIntoAccount(Object account) {
    return 'Entrano nel conto \"$account\" come entrata della categoria Buoni pasto.';
  }

  @override
  String totalEach(Object total, Object each) {
    return '$total · $each l\'uno';
  }

  @override
  String vouchersOfMonthHint(Object month) {
    return 'Es. Buoni di $month';
  }

  @override
  String addCountVouchers(Object vouchers) {
    return 'Aggiungi $vouchers';
  }

  @override
  String get oneVoucherLess => 'Un buono in meno';

  @override
  String get oneVoucherMore => 'Un buono in più';

  @override
  String get payPartlyWithVouchers => 'Paga in parte con i buoni';

  @override
  String available(Object count) {
    return 'Disponibili: $count';
  }

  @override
  String useMax(Object count) {
    return 'Usa il massimo: $count';
  }

  @override
  String get accountChosenAbove => 'Conto scelto sopra';

  @override
  String allPaidWithVouchers(Object account) {
    return 'Tutta la spesa è pagata con i buoni: verrà registrata sul conto \"$account\".';
  }

  @override
  String onlyVouchersLeft(Object count) {
    return 'Sul conto ci sono solo $count: il saldo dei buoni andrà sotto zero.';
  }

  @override
  String get moreVouchersThanAvailable =>
      'Stai usando più buoni di quelli disponibili: il saldo andrà sotto zero.';

  @override
  String vouchersCoverageEmpty(Object month) {
    return 'Quanto delle spese di $month copri con i buoni';
  }

  @override
  String vouchersCoverageTotal(Object amount, Object month) {
    return '$amount in buoni a $month · tocca una categoria per la percentuale';
  }

  @override
  String noVoucherExpensesInMonth(Object month) {
    return 'A $month non hai pagato spese con i buoni pasto.';
  }

  @override
  String get youSpentPrefix => 'Hai speso ';

  @override
  String get ofWhichInfix => ' di cui ';

  @override
  String get inMealVouchersSuffix => ' in buoni pasto';

  @override
  String shareCoveredByVouchers(Object category) {
    return 'della spesa per $category coperto dai buoni';
  }

  @override
  String vouchersLegend(Object amount, Object count) {
    return 'Buoni $amount ($count)';
  }

  @override
  String fromAccountsLegend(Object amount) {
    return 'Dai conti $amount';
  }

  @override
  String get endOfMonth => 'A fine mese';

  @override
  String get inOneMonth => 'Tra 1 mese';

  @override
  String inMonths(Object count) {
    return 'Tra $count mesi';
  }

  @override
  String get byMonthEnd => 'entro fine mese';

  @override
  String atEndOf(Object month) {
    return 'a fine $month';
  }

  @override
  String accountMayGoNegative(Object account, Object when) {
    return 'Il conto \"$account\" potrebbe andare sotto zero $when';
  }

  @override
  String balanceMayGoNegative(Object when) {
    return 'Il saldo potrebbe andare sotto zero $when';
  }

  @override
  String get balanceForecast => 'Previsione del saldo';

  @override
  String get noAccount => 'Nessun conto';

  @override
  String get addAccountForForecast =>
      'Aggiungi un conto per vedere la previsione.';

  @override
  String get forecastTrendSubtitle => 'Saldo reale a fine mese e previsione';

  @override
  String get actual => 'Reale';

  @override
  String get forecasted => 'Previsto';

  @override
  String atEndOfCapital(Object month) {
    return 'A fine $month';
  }

  @override
  String todayAmountChange(Object amount, Object change) {
    return 'Oggi $amount · $change';
  }

  @override
  String todayAmount(Object amount) {
    return 'Oggi $amount';
  }

  @override
  String endOfMonthYear(Object month, Object year) {
    return 'Fine $month $year';
  }

  @override
  String endOfMonthYearForecast(Object month, Object year) {
    return 'Fine $month $year (prevista)';
  }

  @override
  String get perAccount => 'Per conto';

  @override
  String perAccountSubtitle(Object month, Object count) {
    return 'Oggi, a fine $month e tra $count mesi';
  }

  @override
  String amountInMonths(Object amount, Object count) {
    return '$amount tra $count mesi';
  }

  @override
  String get upcomingDues => 'Scadenze in arrivo';

  @override
  String upcomingDuesSubtitle(Object month) {
    return 'Spese ricorrenti e movimenti futuri fino a fine $month';
  }

  @override
  String get noDues => 'Nessuna scadenza.';

  @override
  String get toPay => 'Da pagare';

  @override
  String andMore(Object count) {
    return 'e altre $count';
  }

  @override
  String get howItIsCalculated => 'Come è calcolata';

  @override
  String get noFullMonth =>
      'Nessun mese intero registrato: contano solo le scadenze';

  @override
  String get everyMonthLastFull => 'Ogni mese, secondo l\'ultimo mese intero';

  @override
  String everyMonthAverage(Object count) {
    return 'Ogni mese, in media negli ultimi $count mesi interi';
  }

  @override
  String get variableExpenses => 'Spese variabili';

  @override
  String get perMonth => 'Al mese';

  @override
  String get variableExpensesByCategory => 'Spese variabili per categoria';

  @override
  String get forecastExplanation =>
      'È una stima: le spese ricorrenti e i movimenti con data futura cadono nel loro giorno (quelle collegate a un debito si fermano quando è saldato); entrate, altre spese e trasferimenti tra conti seguono la media degli ultimi mesi. Nel mese in corso si conta solo la parte che manca rispetto alla media.';

  @override
  String atEndOfAmount(Object month, Object amount) {
    return 'A fine $month: $amount';
  }

  @override
  String get choosePeriod => 'Scegli il periodo';

  @override
  String get apply => 'Applica';

  @override
  String get month => 'Mese';

  @override
  String get year => 'Anno';

  @override
  String get range => 'Intervallo';

  @override
  String get changePeriod => 'Cambia periodo';

  @override
  String get expensesByCategory => 'Uscite per categoria';

  @override
  String get noExpensesInPeriod => 'Nessuna uscita nel periodo.';

  @override
  String get incomeByCategory => 'Entrate per categoria';

  @override
  String get noIncomeInPeriod => 'Nessuna entrata nel periodo.';

  @override
  String get monthlyTrend => 'Andamento mensile';

  @override
  String get saved => 'Risparmiati';

  @override
  String get inNegative => 'In negativo';

  @override
  String get savingsRateLabel => 'Tasso di risparmio';

  @override
  String get noIncome => 'Nessuna entrata';

  @override
  String get ofIncome => 'delle entrate';

  @override
  String get avgDailyExpense => 'Spesa media al giorno';

  @override
  String transactionsAverage(Object transactions, Object amount) {
    return '$transactions · media $amount';
  }

  @override
  String get byTag => 'Per etichetta';

  @override
  String get multiTagCountsInEach =>
      'Un movimento con più etichette conta in ognuna';

  @override
  String get monthByMonth => 'Mese per mese';

  @override
  String exportFailed(Object error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get exportCsv => 'Esporta in CSV';

  @override
  String exportSubtitle(Object period, Object items) {
    return '$period · $items · pronto per Excel, Numbers e Google Sheets';
  }

  @override
  String get itemOne => 'voce';

  @override
  String get itemMany => 'voci';

  @override
  String get fullReport => 'Report completo';

  @override
  String get fullReportSubtitle =>
      'Riepilogo con spiegazioni, saldi dei conti, totali per categoria, andamento mensile, trasferimenti e tutti i movimenti con saldo progressivo.';

  @override
  String get transactionsOnly => 'Solo movimenti';

  @override
  String get transactionsOnlySubtitle =>
      'Una riga per movimento con conto e importo positivo o negativo: ideale per filtri e tabelle pivot.';

  @override
  String get noTransactionsToExport =>
      'Non ci sono movimenti da esportare in questo periodo.';

  @override
  String netWorthFromTo(Object from, Object to) {
    return 'Patrimonio da $from a $to';
  }

  @override
  String get unchanged => 'invariato';

  @override
  String yearLabel(Object year) {
    return 'Anno $year';
  }

  @override
  String fileShared(Object name) {
    return 'File condiviso: $name';
  }

  @override
  String get shareCancelled => 'Condivisione annullata';

  @override
  String fileReady(Object name) {
    return 'File pronto: $name';
  }

  @override
  String downloadStarted(Object name) {
    return 'Download avviato: $name';
  }

  @override
  String get csvTitle => 'REPORT FINANZE PERSONALI';

  @override
  String get csvPeriod => 'Periodo';

  @override
  String get csvFrom => 'Dal';

  @override
  String get csvTo => 'Al';

  @override
  String get csvGeneratedOn => 'Generato il';

  @override
  String get csvSummary => 'RIEPILOGO';

  @override
  String get csvItem => 'Voce';

  @override
  String get csvValue => 'Valore';

  @override
  String get csvExplanation => 'Spiegazione';

  @override
  String csvTotalIncome(Object symbol) {
    return 'Entrate totali ($symbol)';
  }

  @override
  String csvTotalExpenses(Object symbol) {
    return 'Uscite totali ($symbol)';
  }

  @override
  String csvPeriodBalance(Object symbol) {
    return 'Saldo del periodo ($symbol)';
  }

  @override
  String csvYouSaved(Object amount) {
    return 'Hai messo da parte $amount';
  }

  @override
  String csvYouOverspent(Object amount) {
    return 'Hai speso $amount più di quanto hai incassato';
  }

  @override
  String get notAvailable => 'n.d.';

  @override
  String get csvNoIncomeInPeriod => 'Nessuna entrata nel periodo';

  @override
  String get csvShareNotSpent => 'Quota delle entrate non spesa';

  @override
  String csvDailyAverage(Object symbol) {
    return 'Spesa media giornaliera ($symbol)';
  }

  @override
  String csvExpensesDividedBy(Object days) {
    return 'Uscite divise per $days';
  }

  @override
  String csvBiggestExpense(Object symbol) {
    return 'Spesa più alta ($symbol)';
  }

  @override
  String csvBiggestDetail(
    Object title,
    Object category,
    Object account,
    Object date,
  ) {
    return '$title ($category, $account) del $date';
  }

  @override
  String get csvTopCategory => 'Categoria di spesa principale';

  @override
  String csvTopShare(Object percent, Object amount) {
    return '$percent delle uscite ($amount)';
  }

  @override
  String csvTransfersBetween(Object symbol) {
    return 'Trasferimenti tra conti ($symbol)';
  }

  @override
  String csvTransfersExplanation(Object transfers) {
    return '$transfers: spostano denaro tra i tuoi conti, non sono né entrate né uscite';
  }

  @override
  String get transferOne => 'trasferimento';

  @override
  String get transferMany => 'trasferimenti';

  @override
  String get csvAccounts => 'CONTI';

  @override
  String csvStartBalance(Object symbol) {
    return 'Saldo a inizio periodo ($symbol)';
  }

  @override
  String csvIncome(Object symbol) {
    return 'Entrate ($symbol)';
  }

  @override
  String csvExpenses(Object symbol) {
    return 'Uscite ($symbol)';
  }

  @override
  String csvNetTransfers(Object symbol) {
    return 'Trasferimenti netti ($symbol)';
  }

  @override
  String csvEndBalance(Object symbol) {
    return 'Saldo a fine periodo ($symbol)';
  }

  @override
  String csvChange(Object symbol) {
    return 'Variazione ($symbol)';
  }

  @override
  String get csvTotalNetWorth => 'TOTALE (patrimonio)';

  @override
  String get csvExpensesByCategory => 'USCITE PER CATEGORIA';

  @override
  String get expensesWordCsv => 'uscite';

  @override
  String get csvIncomeByCategory => 'ENTRATE PER CATEGORIA';

  @override
  String get csvByTag => 'PER ETICHETTA';

  @override
  String get csvTag => 'Etichetta';

  @override
  String get csvTransactionCount => 'N. movimenti';

  @override
  String get csvMainCategories => 'Categorie principali';

  @override
  String get csvMonthlyTrend => 'ANDAMENTO MENSILE';

  @override
  String csvMonthBalance(Object symbol) {
    return 'Saldo del mese ($symbol)';
  }

  @override
  String csvCumulativeBalance(Object symbol) {
    return 'Saldo cumulato ($symbol)';
  }

  @override
  String get csvTransfersSection => 'TRASFERIMENTI TRA CONTI';

  @override
  String get csvDay => 'Giorno';

  @override
  String get csvToAccount => 'A';

  @override
  String csvAmount(Object symbol) {
    return 'Importo ($symbol)';
  }

  @override
  String get csvTotal => 'TOTALE';

  @override
  String get csvTransactionDetail => 'DETTAGLIO MOVIMENTI';

  @override
  String get csvType => 'Tipo';

  @override
  String csvIncomeOne(Object symbol) {
    return 'Entrata ($symbol)';
  }

  @override
  String csvExpenseOne(Object symbol) {
    return 'Uscita ($symbol)';
  }

  @override
  String csvRunningBalance(Object symbol) {
    return 'Saldo progressivo ($symbol)';
  }

  @override
  String get csvNoTransactionsInPeriod => 'Nessun movimento nel periodo';

  @override
  String get csvTransferOut => 'Trasferimento in uscita';

  @override
  String get csvTransferIn => 'Trasferimento in entrata';

  @override
  String csvTotalSymbol(Object symbol) {
    return 'Totale ($symbol)';
  }

  @override
  String csvShareOf(Object noun) {
    return '% sulle $noun';
  }

  @override
  String csvAverageAmount(Object symbol) {
    return 'Importo medio ($symbol)';
  }

  @override
  String get reportFileName => 'report_finanze';

  @override
  String get transactionsFileName => 'movimenti';

  @override
  String get everyDay => 'Ogni giorno';

  @override
  String get backupNotFinancee => 'Il file non è un backup di Financee.';

  @override
  String get backupDamaged => 'Il backup è incompleto o danneggiato.';

  @override
  String get backupTooNew =>
      'Il backup è stato creato con una versione più recente di Financee: aggiorna l\'app per ripristinarlo.';

  @override
  String get backupNoAccounts => 'Il backup non contiene nessun conto.';

  @override
  String backupInvalidRefs(Object count) {
    return 'Il backup contiene $count riferimenti non validi: nessun dato è stato modificato.';
  }

  @override
  String backupFailed(Object error) {
    return 'Backup non riuscito: $error';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupCardSubtitle =>
      'I dati sono salvati solo su questo dispositivo (sul web, in questo browser): un backup li mette al sicuro';

  @override
  String get noBackupYet => 'Non hai ancora fatto un backup';

  @override
  String lastBackupOn(Object date) {
    return 'Ultimo backup il $date';
  }

  @override
  String get exportBackup => 'Esporta backup';

  @override
  String get exportBackupSubtitle =>
      'Un file .json con conti, movimenti, categorie, debiti e obiettivi: conservalo su Drive, sul PC o su una chiavetta';

  @override
  String get restoreFromBackup => 'Ripristina da un backup';

  @override
  String get restoreFromBackupSubtitle =>
      'Sostituisce tutti i dati con quelli del file, dopo un\'anteprima';

  @override
  String get includeAttachments => 'Includi gli allegati';

  @override
  String attachmentsSize(Object attachments, Object size, Object note) {
    return '$attachments, $size$note';
  }

  @override
  String get attachmentOne => 'allegato';

  @override
  String get attachmentMany => 'allegati';

  @override
  String get withoutRestoreNoAttachments =>
      ': senza, il ripristino non li riporta';

  @override
  String get autoBackup => 'Backup automatico';

  @override
  String autoBackupSubtitle(Object location) {
    return 'Ad ogni apertura dell\'app, se è ora, salva da solo in $location';
  }

  @override
  String get howOften => 'Ogni quanto';

  @override
  String get keepYourDataSafe => 'Metti al sicuro i tuoi dati';

  @override
  String get timeForNewBackup => 'È ora di un nuovo backup';

  @override
  String get backupReminderFirst =>
      'I dati sono salvati solo su questo dispositivo: se svuoti il browser o cambi telefono li perdi. Esporta un backup e conservalo al sicuro.';

  @override
  String backupReminderAgain(Object date) {
    return 'L\'ultimo backup è del $date. Esportane uno nuovo per non perdere i movimenti registrati da allora.';
  }

  @override
  String get later => 'Più tardi';

  @override
  String get financeeBackup => 'Backup di Financee';

  @override
  String cannotReadFile(Object error) {
    return 'Impossibile leggere il file: $error';
  }

  @override
  String get replaceAllDataQ => 'Sostituire tutti i dati?';

  @override
  String replaceAllDataMessage(Object date, Object after) {
    return 'Conti, movimenti, trasferimenti, categorie, debiti e obiettivi attuali verranno sostituiti da quelli del backup del $date.$after';
  }

  @override
  String get currentBackupFirst =>
      ' Prima verrà scaricato un backup dei dati attuali.';

  @override
  String get currentDataUnrecoverable =>
      ' I dati attuali non si potranno recuperare.';

  @override
  String get replaceData => 'Sostituisci i dati';

  @override
  String get currentBackupNotSaved =>
      'Il backup dei dati attuali non è stato salvato: ripristino annullato, nessun dato è stato modificato.';

  @override
  String restoreFailed(Object error) {
    return 'Ripristino non riuscito, nessun dato è stato modificato: $error';
  }

  @override
  String get chooseBackup => 'Scegli un backup';

  @override
  String get chooseBackupMessage =>
      'Seleziona un file financee-backup-….json creato con \"Esporta backup\". Prima di sostituire i dati vedrai cosa contiene.';

  @override
  String get chooseFile => 'Scegli il file';

  @override
  String get allDataReplaced =>
      'Tutti i dati attuali verranno sostituiti da quelli del backup: non si aggiungono, li rimpiazzano.';

  @override
  String get downloadCurrentFirst => 'Prima scarica un backup dei dati attuali';

  @override
  String get downloadCurrentFirstSubtitle =>
      'Così puoi tornare indietro se hai scelto il file sbagliato';

  @override
  String get restoreTheBackup => 'Ripristina il backup';

  @override
  String createdOnAt(Object date, Object time) {
    return 'Creato il $date alle $time';
  }

  @override
  String get changeAction => 'Cambia';

  @override
  String get categoryOne => 'categoria';

  @override
  String get categoryMany => 'categorie';

  @override
  String get debtOne => 'debito';

  @override
  String get debtMany => 'debiti';

  @override
  String get goalOne => 'obiettivo';

  @override
  String get goalMany => 'obiettivi';

  @override
  String get recurringExpenseOne => 'spesa ricorrente';

  @override
  String get recurringExpenseMany => 'spese ricorrenti';

  @override
  String get noTransactionsInBackup => 'Nessun movimento nel backup.';

  @override
  String transactionsFromTo(Object from, Object to) {
    return 'Movimenti dal $from al $to.';
  }

  @override
  String nowInApp(Object accounts, Object transactions) {
    return 'Ora nell\'app: $accounts e $transactions.';
  }

  @override
  String get backupNoAttachmentsOne =>
      'Il backup non contiene allegati: quello attuale verrà eliminato.';

  @override
  String backupNoAttachmentsMany(Object count) {
    return 'Il backup non contiene allegati: i $count attuali verranno eliminati.';
  }

  @override
  String get backupRestored => 'Backup ripristinato';

  @override
  String backupRestoredMessage(
    Object date,
    Object accounts,
    Object transactions,
    Object transfers,
  ) {
    return 'Ora l\'app contiene i dati del $date: $accounts, $transactions e $transfers.';
  }

  @override
  String get done => 'Fine';

  @override
  String autoBackupLocationAndroid(Object folder) {
    return 'Download → $folder';
  }

  @override
  String autoBackupLocationIos(Object folder) {
    return 'app File → Su iPhone/iPad → $folder';
  }

  @override
  String autoBackupSavedIn(Object folder) {
    return 'Backup automatico salvato in $folder';
  }

  @override
  String get autoBackupNeedsAndroid10 =>
      'Backup automatico non riuscito (serve Android 10 o più recente)';

  @override
  String autoBackupFailed(Object error) {
    return 'Backup automatico non riuscito: $error';
  }

  @override
  String get notAvailableOnWeb => 'Non disponibile sul web';

  @override
  String get attachPdf => 'Allega un PDF';

  @override
  String upTo(Object size) {
    return 'Fino a $size';
  }

  @override
  String cannotOpenFile(Object error) {
    return 'Impossibile aprire il file: $error';
  }

  @override
  String fileTooBigOne(Object size) {
    return 'Un file supera $size: non allegato.';
  }

  @override
  String filesTooBig(Object count, Object size) {
    return '$count file superano $size: non allegati.';
  }

  @override
  String attachmentNamed(Object name) {
    return 'Allegato $name';
  }

  @override
  String get removeAttachment => 'Togli allegato';

  @override
  String get download => 'Scarica';

  @override
  String get share => 'Condividi';

  @override
  String errorMessage(Object error) {
    return 'Errore: $error';
  }

  @override
  String get attachmentGone => 'L\'allegato non c\'è più.';

  @override
  String get previewNotAvailable => 'Anteprima non disponibile';

  @override
  String get downloadPdf => 'Scarica il PDF';

  @override
  String get openPdf => 'Apri il PDF';

  @override
  String get contractPermanent => 'Tempo indeterminato';

  @override
  String get contractFixedTerm => 'Tempo determinato';

  @override
  String get contractApprenticeship => 'Apprendistato';

  @override
  String get other => 'Altro';

  @override
  String get itemBasePay => 'Paga base';

  @override
  String get itemContingency => 'Contingenza';

  @override
  String get itemSuperminimum => 'Superminimo';

  @override
  String get itemSeniority => 'Scatti di anzianità';

  @override
  String get itemOtherFixed => 'Altra voce fissa';

  @override
  String get itemBonus => 'Bonus';

  @override
  String get itemPerformanceBonus => 'Premio di risultato';

  @override
  String get itemWelfare => 'Welfare aziendale';

  @override
  String get itemFringeBenefit => 'Fringe benefit';

  @override
  String get itemCompanyCar => 'Auto aziendale';

  @override
  String get itemPensionFund => 'Fondo pensione (azienda)';

  @override
  String get itemInsurance => 'Assicurazioni';

  @override
  String get itemOvertime => 'Straordinari medi';

  @override
  String get hintBasePay => 'Minimo tabellare del CCNL per il tuo livello.';

  @override
  String get hintContingency => 'Indennità di contingenza ed EDR.';

  @override
  String get hintSuperminimum =>
      'Parte concordata con l\'azienda oltre il minimo del contratto.';

  @override
  String get hintSeniority => 'Gli aumenti maturati con l\'anzianità.';

  @override
  String get hintOtherFixed =>
      'Altre voci fisse in busta paga (indennità di funzione…).';

  @override
  String get hintBonus => 'Bonus e una tantum, al lordo.';

  @override
  String get hintPerformanceBonus =>
      'Premio di produttività, spesso detassato.';

  @override
  String get hintMealVouchers => 'Valore dei buoni pasto ricevuti in un anno.';

  @override
  String get hintWelfare =>
      'Credito welfare da spendere in servizi e rimborsi.';

  @override
  String get hintFringeBenefit =>
      'Beni e servizi pagati dall\'azienda (bollette, affitto…).';

  @override
  String get hintCompanyCar => 'Valore dell\'auto aziendale a uso promiscuo.';

  @override
  String get hintPensionFund => 'Contributo dell\'azienda al fondo pensione.';

  @override
  String get hintInsurance => 'Polizze sanitarie, vita o infortuni.';

  @override
  String get hintOvertime => 'Quanto prendi in media di straordinari.';

  @override
  String get hintOtherBenefit => 'Qualsiasi altro beneficio.';

  @override
  String get perPaymentLabel => 'A mensilità';

  @override
  String get perYearLabel => 'All\'anno';

  @override
  String get perPaymentSuffix => 'a mensilità';

  @override
  String get perMonthSuffix => 'al mese';

  @override
  String get perYearSuffix => 'all\'anno';

  @override
  String ccnlNamed(Object name) {
    return 'CCNL $name';
  }

  @override
  String levelNamed(Object name) {
    return 'livello $name';
  }

  @override
  String get myContract => 'Il mio contratto';

  @override
  String get regionBolzano => 'Provincia di Bolzano';

  @override
  String get regionTrento => 'Provincia di Trento';

  @override
  String get regionAosta => 'Valle d\'Aosta';

  @override
  String get regionLombardia => 'Lombardia';

  @override
  String get regionPiemonte => 'Piemonte';

  @override
  String get regionPuglia => 'Puglia';

  @override
  String get regionSardegna => 'Sardegna';

  @override
  String get regionSicilia => 'Sicilia';

  @override
  String get regionToscana => 'Toscana';

  @override
  String get netGross => 'Lordo in denaro';

  @override
  String get netInps => 'Contributi INPS';

  @override
  String get netIrpef => 'IRPEF';

  @override
  String get netRegional => 'Addizionale regionale';

  @override
  String get netMunicipal => 'Addizionale comunale';

  @override
  String get netSubstitute => 'Imposta sul premio di risultato';

  @override
  String get netCuneo => 'Taglio del cuneo fiscale';

  @override
  String get netIntegrativo => 'Trattamento integrativo';

  @override
  String get newItem => 'Nuova voce';

  @override
  String get editItem => 'Modifica voce';

  @override
  String get fixedItemsRal => 'Voci fisse (RAL)';

  @override
  String get variablesAndBenefitsRat => 'Variabili e benefit (RAT)';

  @override
  String get grossAmount => 'Importo lordo';

  @override
  String useVouchersLast12Months(Object amount) {
    return 'Usa i buoni ricevuti negli ultimi 12 mesi: $amount';
  }

  @override
  String get perPaymentHelp =>
      'L\'importo di una mensilità: si moltiplica per le mensilità (13ª e 14ª comprese).';

  @override
  String get perMonthHelp => 'L\'importo di un mese: si moltiplica per 12.';

  @override
  String get perYearHelp => 'Il totale di un anno.';

  @override
  String get descriptionOptional => 'Descrizione (facoltativa)';

  @override
  String get addItem => 'Aggiungi voce';

  @override
  String get saveItem => 'Salva voce';

  @override
  String get deleteProfileQ => 'Eliminare questo profilo?';

  @override
  String deleteProfileMessage(Object title, Object date) {
    return '\"$title\", in vigore dal $date, e le sue voci. I movimenti non cambiano.';
  }

  @override
  String get salary => 'Stipendio';

  @override
  String get newProfile => 'Nuovo profilo';

  @override
  String get ralAndRat => 'RAL e RAT';

  @override
  String get salaryEmptyMessage =>
      'Inserisci il tuo contratto e le voci della busta paga: vedrai la retribuzione annua lorda (RAL), quella totale con bonus e benefit (RAT) e come cambiano nel tempo.';

  @override
  String get createProfile => 'Crea il profilo';

  @override
  String get noFixedItems =>
      'Nessuna voce fissa: aggiungi paga base, contingenza, superminimo…';

  @override
  String get variablesAndBenefits => 'Variabili e benefit';

  @override
  String get extrasEmptyText =>
      'Bonus, premi, buoni pasto, welfare e benefit si aggiungono alla RAL per la RAT.';

  @override
  String monthlyPaymentsCount(Object count) {
    return '$count mensilità';
  }

  @override
  String partTimePercent(Object percent) {
    return 'part-time $percent%';
  }

  @override
  String hoursPerWeek(Object count) {
    return '$count ore a settimana';
  }

  @override
  String fromDatePrevious(Object date) {
    return 'Dal $date (precedente)';
  }

  @override
  String validFromDate(Object date) {
    return 'In vigore dal $date';
  }

  @override
  String fromDateCurrent(Object date, Object current) {
    return 'Dal $date$current';
  }

  @override
  String get inForceSuffix => ' · in vigore';

  @override
  String fromDate(Object date) {
    return 'Dal $date';
  }

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get deleteProfile => 'Elimina profilo';

  @override
  String ralRatTooltip(Object label, Object amount) {
    return '$label $amount';
  }

  @override
  String get ralShort => 'RAL';

  @override
  String get ratShort => 'RAT';

  @override
  String get monthlyGross => 'Lordo mensile';

  @override
  String get fullTimeRal => 'RAL a tempo pieno';

  @override
  String seniority(Object years, Object date) {
    return 'Anzianità: $years (assunzione il $date)';
  }

  @override
  String get lessThanAYear => 'meno di un anno';

  @override
  String get yearOne => 'anno';

  @override
  String get yearMany => 'anni';

  @override
  String ralChangeVsPrevious(Object change) {
    return 'RAL $change rispetto al profilo precedente';
  }

  @override
  String get ratComposition => 'Composizione della RAT';

  @override
  String ralShareOfRat(Object percent) {
    return 'La RAL vale il $percent della RAT';
  }

  @override
  String get yearlyValues => 'Valori all\'anno';

  @override
  String totalPerYear(Object amount) {
    return 'Totale $amount all\'anno';
  }

  @override
  String get history => 'Storico';

  @override
  String get historySubtitle => 'Aumenti, cambi di livello e di lavoro';

  @override
  String get regionNotSet => 'regione non indicata';

  @override
  String get netShort => 'Netto';

  @override
  String get surtaxes => 'Addizionali';

  @override
  String employmentDeductionLine(Object amount) {
    return 'Detrazione per lavoro dipendente: $amount';
  }

  @override
  String familyDeductionLine(Object amount) {
    return 'Detrazioni per familiari a carico: $amount';
  }

  @override
  String cuneoDeductionLine(Object amount) {
    return 'Detrazione aggiuntiva del cuneo fiscale: $amount';
  }

  @override
  String taxableFringeLine(Object amount) {
    return 'Fringe benefit oltre la soglia, tassati: $amount';
  }

  @override
  String exemptBenefitsLine(Object amount) {
    return 'Benefit esenti, non in denaro: $amount';
  }

  @override
  String get estimatedNet => 'Netto stimato';

  @override
  String taxRulesRegion(Object year, Object region) {
    return 'Regole fiscali $year · $region';
  }

  @override
  String get taxData => 'Dati fiscali';

  @override
  String get netPerPayment => 'Netto per mensilità';

  @override
  String get netPerYear => 'Netto all\'anno';

  @override
  String netSummary(
    Object payments,
    Object monthly,
    Object ratio,
    Object marginal,
  ) {
    return '$payments mensilità con le voci fisse; in media $monthly al mese con bonus e premi. Ti resta il $ratio del lordo, aliquota IRPEF marginale $marginal.';
  }

  @override
  String get netDisclaimer =>
      'Stima su un anno intero di lavoro, a regime: le addizionali in busta paga sono quelle dell\'anno prima, trattenute da marzo a novembre, e la tredicesima ha meno detrazioni. Non considera altri redditi, oneri detraibili (spese mediche, mutuo…) né la tassazione agevolata degli aumenti contrattuali.';

  @override
  String get salariesReceived => 'Stipendi ricevuti';

  @override
  String get recordSalaryAsIncome =>
      'Registra lo stipendio come entrata nella categoria \"Stipendio\" per confrontarlo con il netto stimato.';

  @override
  String get last12MonthsSalaryCategory =>
      'Ultimi 12 mesi, dalla categoria Stipendio';

  @override
  String get received => 'Ricevuto';

  @override
  String get averageReceivedPerMonth => 'Media al mese ricevuta';

  @override
  String get estimatedNetPerPayment => 'Netto stimato per mensilità';

  @override
  String get inLineWithEstimate => 'In linea con la stima.';

  @override
  String receivedMoreThanEstimate(Object percent) {
    return 'Ricevi in media il $percent in più della stima: straordinari, rimborsi o detrazioni non inserite?';
  }

  @override
  String receivedLessThanEstimate(Object percent) {
    return 'Ricevi in media il $percent in meno della stima: addizionali dell\'anno prima, trattenute o voci mancanti?';
  }

  @override
  String get extraMonthsExcluded =>
      'I mesi con tredicesima o quattordicesima non entrano nella media.';

  @override
  String get whenHired => 'Quando sei stato assunto?';

  @override
  String get validFromWhen => 'Da quando vale?';

  @override
  String get between1And100 => 'Tra 1 e 100';

  @override
  String get between0And1Percent => 'Tra 0 e 1%';

  @override
  String get between0And15Percent => 'Tra 0 e 15%';

  @override
  String get toEstimateNet => 'Per stimare il netto in busta paga';

  @override
  String get regionOfResidence => 'Regione di residenza';

  @override
  String get forRegionalSurtax => 'Per l\'addizionale regionale';

  @override
  String get regionNotSetBaseRate => 'Non indicata (aliquota base 1,23%)';

  @override
  String get usuallyBetween => 'Di solito tra 0 e 0,8%';

  @override
  String get exemptionUpTo => 'Esenzione fino a';

  @override
  String get optionalFeminine => 'Facoltativa';

  @override
  String get employeeInps => 'Contributi INPS a tuo carico';

  @override
  String inpsDefaultHelp(Object rate, Object who) {
    return 'Vuoto = $rate% ($who)';
  }

  @override
  String get apprentices => 'apprendisti';

  @override
  String get mostContracts => 'la maggior parte dei contratti';

  @override
  String get dependants => 'Familiari a carico';

  @override
  String get dependentSpouse => 'Coniuge a carico';

  @override
  String get childrenUnder21 => 'Figli sotto i 21 anni';

  @override
  String get childrenUnder21Hint =>
      'Niente detrazione (c\'è l\'assegno unico), ma alzano la soglia dei fringe benefit';

  @override
  String get children21To29 => 'Figli dai 21 ai 29 anni';

  @override
  String get otherDependants => 'Altri familiari';

  @override
  String get parentsGrandparents => 'Genitori o nonni conviventi';

  @override
  String get dependantIncomeLimit =>
      'A carico: reddito fino a 2.840,51 € all\'anno (4.000 € per i figli fino a 24 anni).';

  @override
  String get detaxedPerformanceBonus => 'Premio di risultato detassato';

  @override
  String get detaxedPerformanceBonusHelp =>
      'Imposta sostitutiva dell\'1% fino a 5.000 €, se c\'è l\'accordo aziendale';

  @override
  String get addFixedItemsHint =>
      'Aggiungi paga base, contingenza, superminimo…';

  @override
  String get addExtrasHint => 'Bonus, premi, buoni pasto, welfare, benefit…';

  @override
  String amountPerYearSuffix(Object amount) {
    return ' · $amount all\'anno';
  }

  @override
  String get deleteItem => 'Elimina voce';

  @override
  String get newContractProfile => 'Nuovo profilo contrattuale';

  @override
  String get netPerYearShort => 'Netto/anno';

  @override
  String get contract => 'Contratto';

  @override
  String get employer => 'Datore di lavoro';

  @override
  String get employerHint => 'Es. Rossi S.p.A.';

  @override
  String get ccnlLabel => 'CCNL';

  @override
  String get ccnlHint => 'Es. Commercio, Metalmeccanici';

  @override
  String get level => 'Livello';

  @override
  String get levelHint => 'Es. 3°, C2, Quadro';

  @override
  String get contractType => 'Tipo di contratto';

  @override
  String get monthlyPayments => 'Mensilità';

  @override
  String get monthlyPaymentsHelp =>
      '13 con la tredicesima, 14 con anche la quattordicesima.';

  @override
  String get workingTimePercent => 'Orario (%)';

  @override
  String get fullTimeHelp => '100 = tempo pieno';

  @override
  String get hoursPerWeekLabel => 'Ore a settimana';

  @override
  String get optionalMasculine => 'Facoltativo';

  @override
  String get validFromLabel => 'In vigore dal';

  @override
  String get hireDate => 'Assunzione';

  @override
  String get notes => 'Note';

  @override
  String get notesHint => 'Es. Passaggio al 2° livello';

  @override
  String get payItems => 'Voci della retribuzione';

  @override
  String get grossAsOnPayslip => 'Importi lordi, come in busta paga';

  @override
  String get removeDate => 'Togli la data';

  @override
  String get remove => 'Togli';

  @override
  String get suggestedQ1 => 'In cosa ho speso di più questo mese?';

  @override
  String get suggestedQ2 =>
      'Quale mese dell\'ultimo anno ho speso di più, e perché?';

  @override
  String get suggestedQ3 =>
      'Confronta le mie spese di questo mese con la media degli ultimi 6 mesi';

  @override
  String get suggestedQ4 => 'Come sto messo coi budget questo mese?';

  @override
  String get suggestedQ5 => 'Quali abbonamenti e spese ricorrenti ho?';

  @override
  String suggestedQ6(Object amount) {
    return 'Dove posso risparmiare $amount al mese?';
  }

  @override
  String suggestedQ7(Object amount) {
    return 'Posso permettermi una spesa di $amount?';
  }

  @override
  String get suggestedQ8 =>
      'Sto andando bene con i miei obiettivi di risparmio?';

  @override
  String get newConversation => 'Nuova conversazione';

  @override
  String get openAiNotConnected => 'OpenAI non è collegato';

  @override
  String get connectFromSettings =>
      'Collegalo dalle impostazioni per usare l\'assistente.';

  @override
  String get askMeAboutFinances => 'Chiedimi qualcosa sulle tue finanze';

  @override
  String get assistantIntro =>
      'Leggo i tuoi movimenti, conti, obiettivi e debiti per rispondere e darti consigli. Non sono un consulente finanziario: verifica sempre le decisioni importanti.';

  @override
  String movementUndone(Object kind) {
    return '$kind annullata';
  }

  @override
  String movementAdded(Object kind) {
    return '$kind aggiunta';
  }

  @override
  String get viewTransactions => 'Vedi movimenti';

  @override
  String get thinking => 'Sto pensando…';

  @override
  String get askAQuestion => 'Fai una domanda…';

  @override
  String get send => 'Invia';

  @override
  String get openAiModel => 'Modello OpenAI';

  @override
  String get orTypeModelName => 'Oppure scrivi il nome del modello';

  @override
  String get disconnectAssistantQ => 'Scollegare l\'assistente?';

  @override
  String get disconnectChatGptMessage =>
      'Esci dall\'account ChatGPT su questo dispositivo: l\'accesso viene revocato e la conversazione in corso chiusa.';

  @override
  String get disconnectApiKeyMessage =>
      'La chiave API viene cancellata da questo dispositivo e la conversazione in corso chiusa. La chiave resta valida su OpenAI: se non ti serve più, revocala dalla dashboard.';

  @override
  String get disconnect => 'Scollega';

  @override
  String get chatGptAccount => 'account ChatGPT';

  @override
  String connectedWithChatGpt(Object who, Object plan) {
    return 'Collegato con ChatGPT: $who$plan';
  }

  @override
  String get connectedWithApiKey => 'Collegato con una chiave API OpenAI';

  @override
  String get assistantOptional =>
      'Facoltativo: fai domande sui tuoi movimenti con ChatGPT';

  @override
  String get aiAssistant => 'Assistente AI';

  @override
  String get connectChatGpt => 'Collega ChatGPT';

  @override
  String get connectOpenAi => 'Collega OpenAI';

  @override
  String get connectChatGptSubtitle =>
      'Con il tuo abbonamento Go o Plus, oppure una chiave API';

  @override
  String get connectOpenAiSubtitle =>
      'Con una chiave API. I dati partono solo quando fai una domanda';

  @override
  String get openAssistantSubtitle =>
      'Chiedi dove spendi di più, consigli, se puoi permetterti una spesa. A voce: tieni premuto + e scorri verso l\'alto.';

  @override
  String get model => 'Modello';

  @override
  String get chosenAutomatically => 'Scelto automaticamente';

  @override
  String get signOutChatGpt => 'Esci da ChatGPT';

  @override
  String get disconnectOpenAi => 'Scollega OpenAI';

  @override
  String get revokeAccessSubtitle =>
      'Revoca l\'accesso e cancella i token da questo dispositivo';

  @override
  String get deleteKeySubtitle => 'Cancella la chiave da questo dispositivo';

  @override
  String get chatGptModel => 'Modello ChatGPT';

  @override
  String get openAiNoModels => 'OpenAI non ha restituito un elenco di modelli.';

  @override
  String connectionFailed(Object error) {
    return 'Collegamento non riuscito: $error';
  }

  @override
  String get checkingKey => 'Verifico la chiave…';

  @override
  String get connectWithKey => 'Collega con la chiave';

  @override
  String get connectTheAssistant => 'Collega l\'assistente';

  @override
  String get connectChatGptIntro =>
      'Accedi con il tuo account ChatGPT: le domande usano il tuo abbonamento (Go, Plus, Pro o Business), senza costi in più.';

  @override
  String get connectWebIntro =>
      'Sul web si usa una chiave API di OpenAI; \"Continua con ChatGPT\" è disponibile nell\'app per telefono.';

  @override
  String get acceptDataSentToOpenAi =>
      'Accetto che i miei dati finanziari vengano inviati a OpenAI';

  @override
  String get signingIn => 'Accesso in corso…';

  @override
  String get continueWithChatGpt => 'Continua con ChatGPT';

  @override
  String get openAiSignInHint =>
      'Si apre la pagina di accesso di OpenAI. Puoi fissare un limite settimanale per Financee in ChatGPT, Impostazioni > Utilizzo.';

  @override
  String get hideApiKey => 'Nascondi la chiave API';

  @override
  String get orUseApiKey => 'Oppure usa una chiave API (a consumo)';

  @override
  String get copyKeyUrl => 'Copia l\'indirizzo per creare la chiave';

  @override
  String copiedUrl(Object url) {
    return 'Copiato: $url';
  }

  @override
  String get apiKey => 'Chiave API';

  @override
  String get apiCostsHelp => 'I costi vanno sul tuo account API OpenAI';

  @override
  String get show => 'Mostra';

  @override
  String get hide => 'Nascondi';

  @override
  String get assistantPrivacyPoints =>
      '• Quando fai una domanda, i tuoi movimenti (date, importi, categorie, descrizioni), conti, obiettivi e debiti vengono inviati a OpenAI per rispondere.\n• Chiave e accesso restano nel portachiavi di questo dispositivo e non finiscono nei backup.\n• Le conversazioni non vengono salvate nell\'app e chiediamo a OpenAI di non conservarle.\n• Puoi scollegare l\'assistente quando vuoi dalle impostazioni.';

  @override
  String get voiceNothingHeard =>
      'Non ho sentito nulla. Tocca il microfono e riprova.';

  @override
  String get voiceNeedsMic =>
      'Serve il permesso del microfono: attivalo nelle impostazioni del telefono.';

  @override
  String get voiceUnreachable =>
      'Il riconoscimento vocale non è raggiungibile. Controlla la connessione.';

  @override
  String get voiceMicBusy => 'Il microfono è occupato. Riprova tra un attimo.';

  @override
  String get voiceLanguageUnavailable =>
      'L\'italiano non è disponibile per la dettatura su questo dispositivo.';

  @override
  String get voiceNotUnderstood =>
      'Non sono riuscito a capire. Riprova o scrivi la domanda.';

  @override
  String get voiceExample => '«Quanto ho speso al ristorante questo mese?»';

  @override
  String get voiceNotAvailable =>
      'Il riconoscimento vocale non è disponibile: scrivi la domanda.';

  @override
  String get openFullChat => 'Apri la chat completa';

  @override
  String get typeTheQuestion => 'Scrivi la domanda';

  @override
  String get typeYourQuestion => 'Scrivi la tua domanda';

  @override
  String get listening => 'Ti ascolto…';

  @override
  String get tapMicAndAsk => 'Tocca il microfono e fai una domanda';

  @override
  String forExample(Object example) {
    return 'Per esempio: $example';
  }

  @override
  String get imDone => 'Ho finito';

  @override
  String get speak => 'Parla';

  @override
  String get cannotReachOpenAi =>
      'Impossibile contattare OpenAI. Controlla la connessione e riprova.';

  @override
  String get openAiResponseInterrupted =>
      'La risposta di OpenAI si è interrotta.';

  @override
  String get chatGptUsageLimit =>
      'Hai raggiunto il limite d\'uso del tuo piano ChatGPT per Financee. Puoi controllarlo in ChatGPT, Impostazioni > Utilizzo.';

  @override
  String get chatGptPlanUnavailable =>
      'Il piano ChatGPT non è disponibile in questo momento. Riprova tra poco.';

  @override
  String get chatGptNotEligible =>
      'Il tuo account ChatGPT non può usare il piano in app esterne (serve Go, Plus, Pro o Business).';

  @override
  String chatGptUnsupported(Object param) {
    return 'Richiesta non supportata dal piano ChatGPT$param: prova un altro modello.';
  }

  @override
  String get chatGptSessionInvalid =>
      'La sessione ChatGPT non è più valida: accedi di nuovo.';

  @override
  String get responseInterruptedRetry =>
      'La risposta è stata interrotta prima della fine. Riprova.';

  @override
  String get chatGptPlanForbidden =>
      'Il piano ChatGPT non è utilizzabile per questa richiesta.';

  @override
  String get modelNotFoundChoose =>
      'Modello non trovato: scegline un altro nelle impostazioni.';

  @override
  String get usageLimitReached => 'Limite d\'uso raggiunto. Riprova più tardi.';

  @override
  String get openAiNotResponding =>
      'OpenAI non risponde in questo momento. Riprova tra poco.';

  @override
  String openAiErrorCode(Object code) {
    return 'Errore OpenAI$code.';
  }

  @override
  String get openAiEmptyResponse => 'Risposta vuota da OpenAI.';

  @override
  String get invalidApiKey => 'Chiave API non valida o revocata.';

  @override
  String get keyNoAccess =>
      'La chiave non ha accesso a questa risorsa o al modello scelto.';

  @override
  String get modelNotFoundCheck =>
      'Modello non trovato: controlla il nome nelle impostazioni.';

  @override
  String get openAiLimitOrCredit =>
      'Limite raggiunto o credito esaurito sull\'account OpenAI. Riprova più tardi o controlla la fatturazione.';

  @override
  String openAiErrorStatus(Object status) {
    return 'Errore OpenAI ($status).';
  }

  @override
  String get invalidSignInState =>
      'Risposta di accesso non valida (state diverso). Riprova.';

  @override
  String get signInCancelled => 'Accesso annullato.';

  @override
  String signInFailedWith(Object error) {
    return 'Accesso non riuscito: $error';
  }

  @override
  String get signInMissingCode => 'Accesso non riuscito: codice mancante.';

  @override
  String get signInNoClientId =>
      'Accesso non riuscito: OpenAI non ha rilasciato un client ID.';

  @override
  String get invalidSignInClient =>
      'Risposta di accesso non valida (client diverso). Riprova.';

  @override
  String get planNotAuthorized =>
      'Non hai autorizzato l\'uso del piano ChatGPT per Financee. Riprova e accetta tutte le autorizzazioni.';

  @override
  String chatGptSignInFailed(Object code) {
    return 'Accesso a ChatGPT non riuscito ($code). Riprova.';
  }

  @override
  String get invalidIdToken => 'ID token non valido.';

  @override
  String get invalidIdTokenClaims =>
      'ID token non valido (emittente, destinatario, scadenza o nonce).';

  @override
  String get chatGptSessionExpired =>
      'La sessione ChatGPT è scaduta: accedi di nuovo.';

  @override
  String get openAiNoToken => 'OpenAI non ha restituito un token.';

  @override
  String get cannotReadReceipt => 'Non sono riuscito a leggere lo scontrino.';

  @override
  String get aiLanguageName => 'italiano';

  @override
  String get connectAssistantFirst =>
      'Collega prima l\'assistente AI nelle impostazioni.';

  @override
  String get noReadableReceipt =>
      'Non ho trovato uno scontrino leggibile nella foto. Riprova con una foto più nitida e dritta.';

  @override
  String get assistantNotConnected => 'Assistente AI non collegato.';

  @override
  String get signInCompleted => 'Accesso completato.';

  @override
  String get backToFinancee => 'Torna a Financee';

  @override
  String get signInTimedOut => 'Accesso scaduto. Riprova.';

  @override
  String get signInNotCompleted => 'Accesso non completato. Riprova.';

  @override
  String get notConnectedChatGpt => 'Non sei collegato con ChatGPT.';

  @override
  String get noModelForPlan =>
      'Nessun modello disponibile con il tuo piano ChatGPT.';

  @override
  String get preparingTransactions => 'Preparo i movimenti…';

  @override
  String get savingBudget => 'Salvo il budget…';

  @override
  String get recordingTransaction => 'Registro il movimento…';

  @override
  String get readingYourTransactions => 'Leggo i tuoi movimenti…';

  @override
  String get analyzingData => 'Analizzo i tuoi dati…';

  @override
  String get openAiNoAnswer => 'OpenAI non ha dato una risposta.';

  @override
  String get assistantCouldNotAnswer =>
      'L\'assistente non è riuscito a rispondere.';

  @override
  String get writing => 'Scrivo…';

  @override
  String get aiNumberStyle => 'all\'italiana';

  @override
  String get fromSiri => 'da Siri';

  @override
  String get fromGoogleAssistant => 'dall\'assistente Google';

  @override
  String get fromLink => 'da un collegamento';

  @override
  String oneExpenseAdded(Object from) {
    return '1 spesa aggiunta$from';
  }

  @override
  String expensesAdded(Object count, Object from) {
    return '$count spese aggiunte$from';
  }

  @override
  String get oneExpenseToComplete => '1 spesa da completare';

  @override
  String expensesToComplete(Object count) {
    return '$count spese da completare';
  }

  @override
  String get checkAmountCategoryAccount =>
      'Controlla che importo, categoria e conto siano giusti.';

  @override
  String get deletedFeminine => 'Eliminata';

  @override
  String get fix => 'Correggi';

  @override
  String get amountMissing => 'Manca l\'importo';

  @override
  String get complete => 'Completa';

  @override
  String get allExpenses => 'Tutte le uscite';

  @override
  String get allIncome => 'Tutte le entrate';

  @override
  String get allTransactions => 'Tutti i movimenti';

  @override
  String get wholePeriod => 'Tutto il periodo';

  @override
  String untilDate(Object date) {
    return 'Fino al $date';
  }

  @override
  String get widgetTotalBalance => 'Saldo totale';

  @override
  String get widgetBudgets => 'Budget';

  @override
  String get widgetUpcoming => 'Prossime spese';

  @override
  String get widgetAddExpense => 'Aggiungi spesa';

  @override
  String get onboardingWelcomeMessage =>
      'Tieni traccia di spese, entrate e risparmi in un posto solo, con calma e senza fogli di calcolo.';

  @override
  String get onboardingFeatureTrack =>
      'Registri una spesa in pochi secondi, anche a voce';

  @override
  String get onboardingFeatureBudgets =>
      'Imposti dei budget e vedi in anticipo le scadenze';

  @override
  String get onboardingFeatureReports =>
      'Capisci dove vanno i soldi con report e previsioni';

  @override
  String get onboardingDataTitle => 'Come sono organizzati i dati';

  @override
  String get onboardingDataMessage =>
      'Pochi concetti, sempre gli stessi in tutta l\'app.';

  @override
  String get onboardingDataAccounts =>
      'Dove stanno i soldi: conto corrente, contanti, carte, buoni pasto.';

  @override
  String get onboardingDataMovements =>
      'Spese, entrate e trasferimenti tra conti, ognuno con data e categoria.';

  @override
  String get onboardingDataCategoriesTitle => 'Categorie e budget';

  @override
  String get onboardingDataCategories =>
      'Raggruppano i movimenti; a ogni categoria di spesa puoi dare un tetto mensile.';

  @override
  String get onboardingDataPlanningTitle => 'Ricorrenti, debiti e obiettivi';

  @override
  String get onboardingDataPlanning =>
      'Spese che si ripetono, prestiti da restituire e risparmi da mettere da parte.';

  @override
  String get onboardingPrivacyTitle => 'I tuoi dati restano tuoi';

  @override
  String get onboardingPrivacyMessage =>
      'Financee funziona senza account e senza connessione.';

  @override
  String get onboardingPrivacyDevice =>
      'Tutto è salvato solo su questo dispositivo';

  @override
  String get onboardingPrivacyBackup =>
      'Il backup è un file che conservi dove vuoi, anche in automatico';

  @override
  String get onboardingPrivacyAssistant =>
      'L\'assistente AI è facoltativo: lo colleghi tu, se ti serve';

  @override
  String get onboardingSetupTitle => 'Prepariamo i conti';

  @override
  String get onboardingSetupMessage =>
      'Bastano un paio di scelte. Potrai cambiare tutto dalle impostazioni.';

  @override
  String get onboardingFirstAccount => 'Il tuo primo conto';

  @override
  String get onboardingFirstAccountSubtitle =>
      'Altri conti, come contanti o carte, li aggiungi quando vuoi.';

  @override
  String get onboardingAccountName => 'Nome del conto';

  @override
  String get onboardingHaveBackup => 'Hai già un backup? Ripristinalo';

  @override
  String get onboardingRestored =>
      'Dati ripristinati dal backup: conti e movimenti sono già pronti.';

  @override
  String get onboardingStart => 'Inizia';

  @override
  String tourStepCounter(Object current, Object total) {
    return '$current di $total';
  }

  @override
  String get tourNext => 'Avanti';

  @override
  String get tourBack => 'Indietro';

  @override
  String get tourOverviewTitle => 'La tua panoramica';

  @override
  String get tourOverviewMessage =>
      'Il saldo di tutti i conti con entrate e uscite del mese. Cambi mese dalle frecce in alto; più sotto trovi budget, scadenze e grafici.';

  @override
  String get tourAddTitle => 'Aggiungi un movimento';

  @override
  String get tourAddMessage =>
      'Tocca qui per registrare una spesa, un\'entrata o un trasferimento tra conti. Bastano importo e categoria.';

  @override
  String get tourAccountsTitle => 'I tuoi conti';

  @override
  String get tourAccountsMessage =>
      'Ogni movimento appartiene a un conto. Tocca un conto per vederne i movimenti; aggiungine altri dalla scheda Conti.';

  @override
  String get tourSectionsTitle => 'Le sezioni';

  @override
  String get tourSectionsMessage =>
      'Movimenti, Conti, Report e Ricorrenti. Tieni premuta una scheda e trascinala per cambiarne l\'ordine.';

  @override
  String get tourBudgetsTitle => 'Budget e impostazioni';

  @override
  String get tourBudgetsMessage =>
      'Qui imposti i budget per categoria e gestisci categorie, valuta, lingua e backup. Un numero sul pulsante segnala i budget oltre la soglia.';

  @override
  String get tourAssistantTitle => 'Assistente AI';

  @override
  String get tourAssistantMessage =>
      'Facoltativo: collegalo dalle impostazioni per dettare spese, leggere scontrini e fare domande sui tuoi conti.';

  @override
  String get tourAssistantMessagePhone =>
      'Facoltativo: collegalo dalle impostazioni per dettare spese, leggere scontrini e fare domande sui tuoi conti. Poi tieni premuto + e scorri verso l\'alto.';

  @override
  String get guide => 'Guida';

  @override
  String get guideSubtitle => 'Il tour e i suggerimenti per scoprire l\'app';

  @override
  String get replayTour => 'Rivedi il tour';

  @override
  String get replayTourSubtitle =>
      'Le funzioni principali, evidenziate sulla Home';

  @override
  String get showHintsAgain => 'Mostra di nuovo i suggerimenti';

  @override
  String get showHintsAgainSubtitle =>
      'Ricompaiono la prima volta che riapri ogni sezione';

  @override
  String get hintsWillShowAgain =>
      'I suggerimenti ricompariranno aprendo le sezioni';

  @override
  String get hintMovementsTitle => 'Tutti i movimenti';

  @override
  String get hintMovementsMessage =>
      'Cerca per descrizione e filtra per conto, tipo o etichetta. Tocca un movimento per modificarlo, scorrilo di lato per eliminarlo.';

  @override
  String get hintAccountsTitle => 'Conti, obiettivi e debiti';

  @override
  String get hintAccountsMessage =>
      'Qui vedi il saldo di ogni conto e puoi aggiungerne di nuovi. Più sotto tieni traccia degli obiettivi di risparmio e dei debiti da restituire.';

  @override
  String get hintReportsTitle => 'Dove vanno i soldi';

  @override
  String get hintReportsMessage =>
      'Scegli un mese, un anno o un intervallo per vedere spese ed entrate per categoria ed etichetta, l\'andamento e il tasso di risparmio. Da qui esporti anche in CSV.';

  @override
  String get hintRecurringTitle => 'Spese ricorrenti';

  @override
  String get hintRecurringMessage =>
      'Affitto, bollette, abbonamenti: aggiungili una volta e l\'app ti ricorda le scadenze, nell\'elenco o sul calendario. Puoi anche farli registrare da soli.';

  @override
  String get hintBudgetsTitle => 'Budget e categorie';

  @override
  String get hintBudgetsMessage =>
      'Con «Aggiungi» dai un budget mensile a una categoria di spesa: un avviso ti segnala quando ti avvicini al limite. Qui crei e modifichi anche le categorie.';

  @override
  String get hintSalaryTitle => 'Il tuo stipendio';

  @override
  String get hintSalaryMessage =>
      'Inserisci il tuo contratto per tenere sotto controllo RAL e RAT e avere una stima del netto in busta paga.';

  @override
  String get hintForecastTitle => 'Previsione del saldo';

  @override
  String get hintForecastMessage =>
      'Dal saldo di oggi, dalle spese ricorrenti e dalla media delle spese variabili stima come andrà il saldo nei prossimi mesi e se rischia di scendere sotto zero.';

  @override
  String get hintTagsTitle => 'Etichette';

  @override
  String get hintTagsMessage =>
      'Le etichette raggruppano movimenti di categorie diverse, come una vacanza o un progetto. Le aggiungi dal modulo del movimento e le ritrovi nei filtri e nei report.';

  @override
  String budgetFixedDue(Object due, Object free) {
    return '$due di spese fisse ancora da pagare · liberi $free';
  }

  @override
  String budgetFixedDueOver(Object due, Object over) {
    return '$due di spese fisse ancora da pagare: sforerai di $over';
  }

  @override
  String get budgetFixedDueHidden => 'Ci sono spese fisse ancora da pagare';

  @override
  String linkedRecurringPayment(Object name, Object date) {
    return 'Pagamento di «$name» del $date';
  }

  @override
  String get linkedRecurringHint =>
      'Collegato in automatico: la scadenza risulterà pagata.';

  @override
  String linkedRecurringExisting(Object name) {
    return 'Collegato alla spesa ricorrente «$name»';
  }

  @override
  String get unlink => 'Scollega';

  @override
  String changeFromUsual(Object change, Object usual) {
    return '$change rispetto al solito ($usual)';
  }

  @override
  String get higherThanUsual => 'Più alto del solito';

  @override
  String get lowerThanUsual => 'Più basso del solito';

  @override
  String get unusualAmounts => 'Importi insoliti';

  @override
  String get unusualAmountsSubtitle => 'Pagamenti recenti diversi dal solito';

  @override
  String amountInsteadOf(Object amount, Object usual) {
    return '$amount invece di $usual';
  }

  @override
  String get thisMonthCapital => 'Questo mese';

  @override
  String get expectedIncome => 'Entrate previste';

  @override
  String get incomeAverageNote => 'media degli ultimi 3 mesi';

  @override
  String get incomeReceivedNote => 'già ricevute';

  @override
  String get fixedExpensesLabel => 'Spese fisse';

  @override
  String fixedStillDue(Object amount) {
    return '$amount ancora da pagare';
  }

  @override
  String get fixedAllPaid => 'tutte pagate';

  @override
  String get spendableLabel => 'Spendibile';

  @override
  String get otherExpensesSoFar => 'Altre spese finora';

  @override
  String get leftToSpend => 'Resta da spendere';

  @override
  String get syncDevices => 'Sincronizza dispositivi';

  @override
  String get syncDevicesSubtitle =>
      'Copia i dati da un dispositivo all\'altro con un codice QR, sulla stessa rete Wi-Fi e senza server';

  @override
  String get syncShowQr => 'Mostra il codice QR';

  @override
  String get syncShowQrSubtitle =>
      'Su questo dispositivo ci sono i dati giusti';

  @override
  String get syncScanQr => 'Scansiona il codice QR';

  @override
  String get syncScanQrSubtitle => 'Allinea questo dispositivo all\'altro';

  @override
  String get syncPreparing => 'Preparo i dati…';

  @override
  String get syncShowHow =>
      'Sull\'altro dispositivo apri Impostazioni > Sincronizza dispositivi > Scansiona il codice QR.';

  @override
  String get syncShowNotes =>
      'Tieni aperta questa schermata: tutti e due i dispositivi devono essere sulla stessa rete Wi-Fi. Il codice vale una volta sola, per 5 minuti: non mostrarlo ad altri.';

  @override
  String get syncSent => 'Dati inviati';

  @override
  String get syncSentMessage =>
      'Completa la sincronizzazione sull\'altro dispositivo. I dati di questo dispositivo non sono cambiati.';

  @override
  String get syncCodeExpired => 'Codice scaduto';

  @override
  String get syncCodeExpiredMessage => 'Per sicurezza il codice vale 5 minuti.';

  @override
  String get syncNewCode => 'Nuovo codice';

  @override
  String get syncFailedTitle => 'Sincronizzazione non riuscita';

  @override
  String get syncRetry => 'Riprova';

  @override
  String get syncScanHint =>
      'Inquadra il codice mostrato dall\'altro dispositivo';

  @override
  String get syncNotACode =>
      'Questo non è un codice di sincronizzazione di Financee.';

  @override
  String get syncCameraDenied =>
      'Per leggere il codice permetti a Financee di usare la fotocamera nelle impostazioni del dispositivo.';

  @override
  String get syncCameraUnavailable => 'La fotocamera non è disponibile.';

  @override
  String get syncReceiving => 'Ricevo i dati dall\'altro dispositivo…';

  @override
  String get syncReceivingHint =>
      'Se compare la richiesta, permetti l\'accesso ai dispositivi sulla rete locale.';

  @override
  String get syncReceivedData => 'Dati dell\'altro dispositivo';

  @override
  String get syncReplaceWarning =>
      'I dati di questo dispositivo verranno sostituiti: quelli inseriti solo qui non ci saranno più. Prima ne viene salvata una copia.';

  @override
  String get syncAlign => 'Allinea questo dispositivo';

  @override
  String get syncReplaceMessage =>
      'Conti, movimenti e tutto il resto su questo dispositivo diventeranno uguali a quelli dell\'altro. Prima viene salvata una copia dei dati attuali.';

  @override
  String get syncDone => 'Dispositivi allineati';

  @override
  String get syncDoneMessage =>
      'Questo dispositivo ha ora gli stessi dati dell\'altro.';

  @override
  String syncSafetyCopy(Object folder, Object file) {
    return 'I dati di prima sono in $folder, nel file $file.';
  }

  @override
  String get syncNoNetwork =>
      'Collega il dispositivo a una rete Wi-Fi e riprova.';

  @override
  String get syncUnreachable =>
      'L\'altro dispositivo non risponde. Controlla che siano sulla stessa rete Wi-Fi, che il codice sia ancora sullo schermo e che Financee possa accedere alla rete locale.';

  @override
  String get syncExpired =>
      'Il codice non è più valido: mostrane uno nuovo sull\'altro dispositivo.';

  @override
  String get syncDamaged =>
      'I dati ricevuti non sono leggibili. Riprova con un nuovo codice.';
}
