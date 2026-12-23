import 'package:drift/drift.dart';

import '../core/utils/streams.dart';
import '../l10n/l10n.dart';
import 'default_categories.dart';
import 'models.dart';

part 'app_database.g.dart';

/// Tipo di movimento. L'ordine è salvato nel DB: aggiungere solo in coda.
enum TxType { expense, income }

/// Tipo di conto. L'ordine è salvato nel DB: aggiungere solo in coda.
enum AccountKind {
  standard,

  /// Conto dei buoni pasto: al massimo uno. Le spese possono essere pagate
  /// in parte con questo conto (vedi [Transactions.voucherCents]).
  mealVoucher,
}

@DataClassName('AccountEntity')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get iconKey => text()();

  /// Colore ARGB a 32 bit.
  IntColumn get color => integer()();

  /// Saldo del conto al momento della creazione, in centesimi (può essere
  /// negativo, es. una carta di credito).
  IntColumn get initialBalanceCents =>
      integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get kind => intEnum<AccountKind>()
      .withDefault(Constant(AccountKind.standard.index))();
}

@DataClassName('CategoryEntity')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get type => intEnum<TxType>()();
  TextColumn get iconKey => text()();

  /// Colore ARGB a 32 bit.
  IntColumn get color => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tipo di debito. L'ordine è salvato nel DB: aggiungere solo in coda.
enum DebtKind {
  /// Un importo totale (es. PayPal in 3 rate, Klarna): ogni spesa collegata
  /// lo riduce.
  amount,

  /// Un finanziamento a rate (es. prestito auto): importo della rata, numero
  /// di rate e rate già pagate prima di registrarle nell'app. Niente
  /// interessi: il totale è rata × numero di rate.
  installments,
}

/// Debito da restituire (prestito, finanziamento, soldi chiesti a qualcuno).
/// Le spese collegate ([Transactions.debtId]) sono i pagamenti che lo
/// riducono, fino a estinguerlo.
@DataClassName('DebtEntity')
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// Importo da restituire, sempre positivo, in centesimi. Per i debiti a
  /// rate è rata × numero di rate.
  IntColumn get amountCents => integer()();
  TextColumn get iconKey => text()();

  /// Colore ARGB a 32 bit.
  IntColumn get color => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get kind =>
      intEnum<DebtKind>().withDefault(Constant(DebtKind.amount.index))();

  /// Solo per i debiti a rate: importo di una rata, in centesimi.
  IntColumn get installmentCents => integer().nullable()();

  /// Solo per i debiti a rate: numero totale di rate.
  IntColumn get installmentCount => integer().nullable()();

  /// Solo per i debiti a rate: rate già pagate prima di registrarle
  /// nell'app (contano come restituite).
  IntColumn get paidInstallments => integer().withDefault(const Constant(0))();
}

/// Totale di un debito: per quelli a rate è rata × numero di rate.
int debtTotalCents({
  required DebtKind kind,
  required int amountCents,
  int? installmentCents,
  int? installmentCount,
}) =>
    kind == DebtKind.installments &&
            installmentCents != null &&
            installmentCount != null
        ? installmentCents * installmentCount
        : amountCents;

/// Pagamenti di un debito: totale restituito, numero di pagamenti e data
/// dell'ultimo.
typedef DebtPayments = ({int paidCents, int count, DateTime? lastDate});

/// Obiettivo di risparmio di un conto (al massimo uno per conto): quanto è
/// stato messo da parte è il saldo del conto.
@DataClassName('SavingsGoalEntity')
class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Conto su cui si risparmia.
  IntColumn get accountId => integer().unique().references(Accounts, #id)();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// Saldo da raggiungere, sempre positivo, in centesimi.
  IntColumn get targetCents => integer()();

  /// Giorno entro cui raggiungerlo (facoltativo).
  DateTimeColumn get deadline => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Limite di spesa mensile di una categoria di uscita (al massimo uno per
/// categoria).
@DataClassName('BudgetEntity')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().unique().references(Categories, #id)();

  /// Limite mensile, sempre positivo, in centesimi.
  IntColumn get amountCents => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Frequenza di una spesa ricorrente. L'ordine è salvato nel DB: aggiungere
/// solo in coda.
enum RecurrenceFrequency { weekly, monthly, bimonthly, quarterly, semiannual, yearly }

/// Spesa ricorrente (affitto, bollette, abbonamenti…): alle scadenze genera
/// le spese, da sola ([autoRecord]) o dopo una conferma.
@DataClassName('RecurringExpenseEntity')
class RecurringExpenses extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Descrizione, usata anche come nota delle spese generate.
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// Importo previsto, sempre positivo, in centesimi.
  IntColumn get amountCents => integer()();

  /// Categoria di uscita delle spese generate.
  IntColumn get categoryId => integer().references(Categories, #id)();

  /// Conto da cui escono le spese generate.
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get frequency => intEnum<RecurrenceFrequency>()();

  /// Prima scadenza: le successive cadono ogni [frequency] da qui (per i
  /// mesi corti, l'ultimo giorno del mese).
  DateTimeColumn get startDate => dateTime()();

  /// Ultimo giorno in cui può cadere una scadenza (facoltativo).
  DateTimeColumn get endDate => dateTime().nullable()();

  /// `true`: alla scadenza la spesa si registra da sola; `false`: resta da
  /// confermare.
  BoolColumn get autoRecord => boolean().withDefault(const Constant(false))();

  /// Quanti giorni prima della scadenza avvisare con una notifica (0 = il
  /// giorno stesso); nullo per nessuna notifica.
  IntColumn get reminderDaysBefore => integer().nullable()();

  /// Ultima scadenza già gestita (registrata o saltata): quelle fino a qui
  /// non sono più da confermare. Nullo se nessuna è stata gestita.
  DateTimeColumn get lastHandledDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Debito che le spese generate restituiscono (es. la rata di un
  /// prestito): ogni scadenza registrata è un pagamento, e quando il debito
  /// è saldato le scadenze si fermano. Nullo se non è collegata.
  IntColumn get debtId => integer().nullable().references(Debts, #id)();
}

/// Variazione del saldo di un conto: giorno e centesimi con segno.
typedef BalanceDelta = (DateTime date, int cents);

@DataClassName('TransactionEntity')
@TableIndex(name: 'transactions_date_idx', columns: {#date})
@TableIndex(name: 'transactions_account_idx', columns: {#accountId})
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get type => intEnum<TxType>()();

  /// Importo totale, sempre positivo, in centesimi (evita gli errori dei
  /// double). Se c'è una parte pagata con i buoni pasto, è compresa qui.
  IntColumn get amountCents => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();

  /// Conto da cui esce (o in cui entra) l'importo, esclusa l'eventuale
  /// parte pagata con i buoni pasto.
  IntColumn get accountId => integer().references(Accounts, #id)();

  /// Conto dei buoni pasto usati per pagare una parte della spesa
  /// ([voucherCents]). Nullo se la spesa è pagata tutta con [accountId].
  IntColumn get voucherAccountId =>
      integer().nullable().references(Accounts, #id)();

  /// Parte di [amountCents] pagata con i buoni pasto: 0 se non ci sono buoni,
  /// altrimenti tra 0 e [amountCents] esclusi (vedi [normalizeVoucherSplit]).
  IntColumn get voucherCents => integer().withDefault(const Constant(0))();

  /// Debito che questa spesa contribuisce a restituire (solo per le uscite).
  IntColumn get debtId => integer().nullable().references(Debts, #id)();

  /// Spesa ricorrente che ha generato questo movimento (solo per le uscite).
  IntColumn get recurringExpenseId =>
      integer().nullable().references(RecurringExpenses, #id)();

  /// Giorno del movimento (mezzanotte, ora locale).
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Ripartizione di una spesa tra il conto scelto e il conto dei buoni pasto.
typedef VoucherSplit = ({int accountId, int? voucherAccountId, int voucherCents});

/// Riporta la ripartizione in forma canonica:
/// - nessun buono (o buoni dallo stesso conto) → spesa normale;
/// - buoni che coprono tutto l'importo → spesa intera sul conto dei buoni.
VoucherSplit normalizeVoucherSplit({
  required int amountCents,
  required int accountId,
  int? voucherAccountId,
  int voucherCents = 0,
}) {
  if (voucherAccountId == null ||
      voucherCents <= 0 ||
      voucherAccountId == accountId) {
    return (accountId: accountId, voucherAccountId: null, voucherCents: 0);
  }
  if (voucherCents >= amountCents) {
    return (accountId: voucherAccountId, voucherAccountId: null, voucherCents: 0);
  }
  return (
    accountId: accountId,
    voucherAccountId: voucherAccountId,
    voucherCents: voucherCents,
  );
}

/// Spostamento di denaro tra due conti: non è né un'entrata né una spesa.
@DataClassName('TransferEntity')
@TableIndex(name: 'transfers_date_idx', columns: {#date})
class Transfers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fromAccountId => integer().references(Accounts, #id)();
  IntColumn get toAccountId => integer().references(Accounts, #id)();

  /// Importo sempre positivo, in centesimi.
  IntColumn get amountCents => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Etichetta libera con cui raggruppare movimenti di categorie diverse (es.
/// "Vacanza Sardegna", "Lavori casa").
@DataClassName('TagEntity')
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: kTagNameMaxLength)();

  /// Colore ARGB a 32 bit.
  IntColumn get color => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Lunghezza massima del nome di un'etichetta.
const kTagNameMaxLength = 30;

/// Etichetta assegnata a un movimento (un movimento può averne più d'una).
/// Eliminando il movimento o l'etichetta, il collegamento sparisce.
@DataClassName('TransactionTagEntity')
@TableIndex(name: 'transaction_tags_tag_idx', columns: {#tagId})
class TransactionTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer()
      .references(Transactions, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {transactionId, tagId},
      ];
}

/// File allegato a un movimento (foto dello scontrino, ricevuta in PDF),
/// salvato nel database: così funziona uguale su telefono e web, finisce
/// nel backup ed è eliminato insieme al movimento.
@DataClassName('AttachmentEntity')
@TableIndex(name: 'attachments_transaction_idx', columns: {#transactionId})
class Attachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer()
      .references(Transactions, #id, onDelete: KeyAction.cascade)();

  /// Nome del file, per salvarlo o condividerlo.
  TextColumn get name => text()();

  /// Tipo del file: `image/jpeg`, `image/png`, `application/pdf`…
  TextColumn get mimeType => text()();

  /// Dimensione di [data], in byte.
  IntColumn get sizeBytes => integer()();
  BlobColumn get data => blob()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tipo di contratto di lavoro. L'ordine è salvato nel DB: aggiungere solo
/// in coda.
enum ContractType { permanent, fixedTerm, apprenticeship, other }

/// Profilo contrattuale: com'è composta la retribuzione da una certa data
/// ([validFrom]) in poi. Più profili nel tempo formano lo storico (aumenti,
/// cambi di livello o di lavoro); quello in vigore è l'ultimo già iniziato.
@DataClassName('SalaryProfileEntity')
class SalaryProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Datore di lavoro (facoltativo).
  TextColumn get employer =>
      text().withLength(max: 60).withDefault(const Constant(''))();

  /// Contratto collettivo applicato, es. "Commercio" o "Metalmeccanici".
  TextColumn get ccnl =>
      text().withLength(max: 60).withDefault(const Constant(''))();

  /// Livello o qualifica, es. "3°" o "C2".
  TextColumn get level =>
      text().withLength(max: 30).withDefault(const Constant(''))();
  IntColumn get contractType => intEnum<ContractType>()
      .withDefault(Constant(ContractType.permanent.index))();

  /// Mensilità all'anno: 12, 13 (tredicesima), 14 (quattordicesima)…
  IntColumn get monthlyPayments => integer().withDefault(const Constant(13))();

  /// Percentuale dell'orario pieno (100 = tempo pieno).
  IntColumn get partTimePercent =>
      integer().withDefault(const Constant(100))();

  /// Ore settimanali (facoltative).
  IntColumn get weeklyHours => integer().nullable()();

  /// Data di assunzione, per l'anzianità (facoltativa).
  DateTimeColumn get hireDate => dateTime().nullable()();

  /// Da quando vale questo profilo.
  DateTimeColumn get validFrom => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Dati fiscali per la stima del netto (vedi lib/domain/net_salary.dart).

  /// Regione di residenza, per l'addizionale regionale (`null` = aliquota
  /// base).
  TextColumn get taxRegion => textEnum<ItalianRegion>().nullable()();

  /// Addizionale comunale in centesimi di punto (80 = 0,80%).
  IntColumn get municipalRate => integer().withDefault(const Constant(80))();

  /// Reddito fino a cui il comune non applica l'addizionale (0 = nessuna
  /// esenzione).
  IntColumn get municipalExemptionCents =>
      integer().withDefault(const Constant(0))();

  /// Contributi INPS del dipendente in centesimi di punto (`null` = quelli
  /// del tipo di contratto).
  IntColumn get employeeInpsRate => integer().nullable()();
  BoolColumn get spouseDependent =>
      boolean().withDefault(const Constant(false))();

  /// Figli a carico sotto i 21 anni.
  IntColumn get childrenUnder21 => integer().withDefault(const Constant(0))();

  /// Figli a carico dai 21 ai 29 anni.
  IntColumn get childrenOver21 => integer().withDefault(const Constant(0))();

  /// Altri familiari a carico (genitori e nonni conviventi).
  IntColumn get otherDependents => integer().withDefault(const Constant(0))();

  /// Premio di risultato con l'imposta sostitutiva.
  BoolColumn get performanceBonusSubstitute =>
      boolean().withDefault(const Constant(true))();
}

/// Regione o provincia autonoma di residenza, per l'addizionale regionale
/// (aliquote in `lib/domain/net_salary.dart`). Il nome è salvato nel DB:
/// non rinominare.
enum ItalianRegion {
  abruzzo,
  basilicata,
  bolzano,
  calabria,
  campania,
  emiliaRomagna,
  friuliVeneziaGiulia,
  lazio,
  liguria,
  lombardia,
  marche,
  molise,
  piemonte,
  puglia,
  sardegna,
  sicilia,
  toscana,
  trento,
  umbria,
  valleAosta,
  veneto,
}

/// Voce della retribuzione. L'ordine è salvato nel DB: aggiungere solo in
/// coda. Le prime fanno parte della RAL, le altre si aggiungono per la RAT
/// (vedi `lib/domain/salary.dart`).
enum SalaryItemKind {
  basePay,
  contingency,
  superminimum,
  seniority,
  otherFixed,
  bonus,
  performanceBonus,
  mealVouchers,
  welfare,
  fringeBenefit,
  companyCar,
  pensionFund,
  insurance,
  overtime,
  otherBenefit,
}

/// Ogni quanto si riceve una voce. L'ordine è salvato nel DB.
enum SalaryItemFrequency {
  /// A ogni mensilità (13ª e 14ª comprese).
  perPayment,

  /// Ogni mese (12 volte l'anno).
  monthly,

  /// Una volta l'anno (l'importo è il totale annuo).
  yearly,
}

@DataClassName('SalaryItemEntity')
@TableIndex(name: 'salary_items_profile_idx', columns: {#profileId})
class SalaryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer()
      .references(SalaryProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get kind => intEnum<SalaryItemKind>()();

  /// Descrizione facoltativa (es. "Premio di produzione 2026").
  TextColumn get label =>
      text().withLength(max: 60).withDefault(const Constant(''))();

  /// Importo lordo, sempre positivo, in centesimi, per ogni [frequency].
  IntColumn get amountCents => integer()();
  IntColumn get frequency => intEnum<SalaryItemFrequency>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Debts,
    RecurringExpenses,
    Transactions,
    Transfers,
    SavingsGoals,
    Budgets,
    Tags,
    TransactionTags,
    Attachments,
    SalaryProfiles,
    SalaryItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// L'executor arriva da `openAppDatabaseConnection()` (vedi connection.dart)
  /// oppure, nei test, da un database in memoria.
  AppDatabase(super.executor);

  /// v1: categorie e movimenti.
  /// v2: conti (ogni movimento appartiene a un conto) e trasferimenti.
  /// v3: buoni pasto (tipo di conto e parte di una spesa pagata con i buoni).
  /// v4: debiti (le spese possono essere collegate a un debito).
  /// v5: obiettivi di risparmio sui conti.
  /// v6: debiti a rate (rata, numero di rate, rate già pagate).
  /// v7: budget mensili per categoria.
  /// v8: spese ricorrenti (i movimenti possono essere generati da una).
  /// v9: etichette sui movimenti.
  /// v10: spese ricorrenti collegate a un debito.
  /// v11: allegati ai movimenti.
  /// v12: profili contrattuali e voci della retribuzione (RAL e RAT).
  /// v13: dati fiscali dei profili, per la stima del netto.
  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
          await _insertDefaultAccount();
        },
        onUpgrade: (m, from, to) async {
          // Prima di tutto la tabella dei debiti, a cui transactions fa
          // riferimento.
          if (from < 4) await m.createTable(debts);
          if (from < 8) await m.createTable(recurringExpenses);
          if (from < 2) {
            await m.createTable(accounts);
            await m.createTable(transfers);
            await m.createIndex(transfersDateIdx);
            // I movimenti già registrati finiscono nel conto principale.
            final defaultId = await _insertDefaultAccount();
            await m.alterTable(
              TableMigration(
                transactions,
                columnTransformer: {
                  transactions.accountId: Constant(defaultId),
                },
                newColumns: [
                  transactions.accountId,
                  transactions.voucherAccountId,
                  transactions.voucherCents,
                  transactions.debtId,
                  transactions.recurringExpenseId,
                ],
              ),
            );
            await m.createIndex(transactionsAccountIdx);
          }
          // Da v1 i passi qui sopra creano già tabelle e colonne con lo schema
          // attuale (buoni compresi); da v2 vanno aggiunte le colonne nuove.
          if (from == 2) {
            await m.addColumn(accounts, accounts.kind);
            await m.addColumn(transactions, transactions.voucherAccountId);
            await m.addColumn(transactions, transactions.voucherCents);
          }
          if (from == 2 || from == 3) {
            await m.addColumn(transactions, transactions.debtId);
          }
          if (from == 4 || from == 5) {
            await m.addColumn(debts, debts.kind);
            await m.addColumn(debts, debts.installmentCents);
            await m.addColumn(debts, debts.installmentCount);
            await m.addColumn(debts, debts.paidInstallments);
          }
          if (from < 5) await m.createTable(savingsGoals);
          if (from < 7) await m.createTable(budgets);
          if (from >= 2 && from < 8) {
            await m.addColumn(transactions, transactions.recurringExpenseId);
          }
          // Da v8 la tabella c'è già: manca solo la colonna del debito.
          if (from >= 8 && from < 10) {
            await m.addColumn(recurringExpenses, recurringExpenses.debtId);
          }
          if (from < 9) {
            await m.createTable(tags);
            await m.createTable(transactionTags);
            await m.createIndex(transactionTagsTagIdx);
          }
          if (from < 11) {
            await m.createTable(attachments);
            await m.createIndex(attachmentsTransactionIdx);
          }
          if (from < 12) {
            await m.createTable(salaryProfiles);
            await m.createTable(salaryItems);
            await m.createIndex(salaryItemsProfileIdx);
          } else if (from < 13) {
            for (final c in <GeneratedColumn<Object>>[
              salaryProfiles.taxRegion,
              salaryProfiles.municipalRate,
              salaryProfiles.municipalExemptionCents,
              salaryProfiles.employeeInpsRate,
              salaryProfiles.spouseDependent,
              salaryProfiles.childrenUnder21,
              salaryProfiles.childrenOver21,
              salaryProfiles.otherDependents,
              salaryProfiles.performanceBonusSubstitute,
            ]) {
              await m.addColumn(salaryProfiles, c);
            }
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedDefaultCategories() async {
    await batch((b) {
      b.insertAll(categories, [
        for (final (i, c) in kDefaultCategories.indexed)
          CategoriesCompanion.insert(
            name: c.name,
            type: c.type,
            iconKey: c.iconKey,
            color: c.color,
            sortOrder: Value(i),
          ),
      ]);
    });
  }

  Future<int> _insertDefaultAccount() => into(accounts).insert(
        AccountsCompanion.insert(
          name: kDefaultAccount.name,
          iconKey: kDefaultAccount.iconKey,
          color: kDefaultAccount.color,
        ),
      );

  // ---------------------------------------------------------------------------
  // Conti
  // ---------------------------------------------------------------------------

  Stream<List<AccountEntity>> watchAccounts() => (select(accounts)
        ..orderBy([
          (a) => OrderingTerm.asc(a.sortOrder),
          (a) => OrderingTerm.asc(a.id),
        ]))
      .watch();

  Future<List<AccountEntity>> getAccounts() => (select(accounts)
        ..orderBy([
          (a) => OrderingTerm.asc(a.sortOrder),
          (a) => OrderingTerm.asc(a.id),
        ]))
      .get();

  Future<int> createAccount({
    required String name,
    required String iconKey,
    required int color,
    int initialBalanceCents = 0,
    AccountKind kind = AccountKind.standard,
  }) async {
    final maxOrder = accounts.sortOrder.max();
    final current = await (selectOnly(accounts)..addColumns([maxOrder]))
        .map((r) => r.read(maxOrder))
        .getSingle();
    return into(accounts).insert(
      AccountsCompanion.insert(
        name: name,
        iconKey: iconKey,
        color: color,
        initialBalanceCents: Value(initialBalanceCents),
        sortOrder: Value((current ?? -1) + 1),
        kind: Value(kind),
      ),
    );
  }

  Future<bool> updateAccount(AccountEntity account) =>
      update(accounts).replace(account);

  /// Imposta [accountId] come conto dei buoni pasto (al massimo uno: gli
  /// altri tornano conti normali). Con `null` nessun conto è dei buoni.
  Future<void> setMealVoucherAccount(int? accountId) => transaction(() async {
        await (update(accounts)
              ..where((a) => a.kind.equalsValue(AccountKind.mealVoucher)))
            .write(AccountsCompanion(kind: Value(AccountKind.standard)));
        if (accountId != null) {
          await (update(accounts)..where((a) => a.id.equals(accountId)))
              .write(AccountsCompanion(kind: Value(AccountKind.mealVoucher)));
        }
      });

  /// Attiva i buoni pasto: il conto "Buoni pasto" diventa il conto dei buoni
  /// (creandolo se non c'è) e si prepara la categoria per i buoni ricevuti.
  /// Restituisce l'id del conto.
  Future<int> enableMealVouchers() => transaction(() async {
        final existing = (await getAccounts())
            .where((a) => kMealVoucherAccount.matches(a.name))
            .firstOrNull;
        final id = existing?.id ??
            await createAccount(
              name: kMealVoucherAccount.name,
              iconKey: kMealVoucherAccount.iconKey,
              color: kMealVoucherAccount.color,
            );
        await setMealVoucherAccount(id);
        await ensureMealVoucherCategory();
        return id;
      });

  /// Categoria di entrata con cui si registrano i buoni ricevuti; la crea
  /// se non esiste. Restituisce il suo id.
  Future<int> ensureMealVoucherCategory() async {
    final existing = await (select(categories)
          ..where(
            (c) =>
                c.type.equalsValue(TxType.income) &
                c.name.lower().isIn([
                  for (final l in AppLanguage.values)
                    kMealVoucherCategory.nameIn(l).toLowerCase(),
                ]),
          ))
        .get();
    if (existing.isNotEmpty) return existing.first.id;
    return createCategory(
      name: kMealVoucherCategory.name,
      type: TxType.income,
      iconKey: kMealVoucherCategory.iconKey,
      color: kMealVoucherCategory.color,
    );
  }

  /// Traduce da [from] a [to] i nomi predefiniti di categorie e conti
  /// ("Spesa" -> "Groceries"), solo se l'utente non li ha cambiati e se il
  /// nome nuovo non è già usato.
  Future<void> translateDefaultNames(AppLanguage from, AppLanguage to) async {
    if (from == to) return;
    await transaction(() async {
      final cats = await getCategories();
      for (final d in [...kDefaultCategories, kMealVoucherCategory]) {
        final oldName = d.nameIn(from), newName = d.nameIn(to);
        if (oldName == newName) continue;
        final sameType = cats.where((c) => c.type == d.type);
        final match = sameType.where((c) => c.name == oldName).firstOrNull;
        if (match == null ||
            sameType.any((c) => c.name.toLowerCase() == newName.toLowerCase())) {
          continue;
        }
        await (update(categories)..where((c) => c.id.equals(match.id)))
            .write(CategoriesCompanion(name: Value(newName)));
      }
      final accs = await getAccounts();
      for (final d in kDefaultAccounts) {
        final oldName = d.nameIn(from), newName = d.nameIn(to);
        if (oldName == newName) continue;
        final match = accs.where((a) => a.name == oldName).firstOrNull;
        if (match == null ||
            accs.any((a) => a.name.toLowerCase() == newName.toLowerCase())) {
          continue;
        }
        await (update(accounts)..where((a) => a.id.equals(match.id)))
            .write(AccountsCompanion(name: Value(newName)));
      }
    });
  }

  /// Saldo di ogni conto (id conto -> centesimi), considerando solo i
  /// movimenti con data precedente a [before] se indicata. Di una spesa
  /// pagata in parte con i buoni, il conto scelto perde solo la parte non
  /// coperta dai buoni e il conto dei buoni perde il resto.
  Stream<Map<int, int>> watchAccountBalances({DateTime? before}) {
    final dateFilter = before == null ? '' : 'AND x.date < ?1';
    final variables = [
      if (before != null) Variable<DateTime>(before),
    ];
    return customSelect(
      '''
      SELECT a.id AS id,
        a.initial_balance_cents
        + COALESCE((SELECT SUM(CASE WHEN x.type = ${TxType.income.index}
                                    THEN x.amount_cents - x.voucher_cents
                                    ELSE x.voucher_cents - x.amount_cents END)
                    FROM transactions x WHERE x.account_id = a.id $dateFilter), 0)
        + COALESCE((SELECT SUM(CASE WHEN x.type = ${TxType.income.index}
                                    THEN x.voucher_cents ELSE -x.voucher_cents END)
                    FROM transactions x
                    WHERE x.voucher_account_id = a.id $dateFilter), 0)
        + COALESCE((SELECT SUM(x.amount_cents) FROM transfers x
                    WHERE x.to_account_id = a.id $dateFilter), 0)
        - COALESCE((SELECT SUM(x.amount_cents) FROM transfers x
                    WHERE x.from_account_id = a.id $dateFilter), 0) AS balance
      FROM accounts a
      ''',
      variables: variables,
      readsFrom: {accounts, transactions, transfers},
    ).watch().map(
          (rows) => {
            for (final r in rows) r.read<int>('id'): r.read<int>('balance'),
          },
        );
  }

  /// Numero di movimenti e trasferimenti per conto (id conto -> conteggio).
  Stream<Map<int, int>> watchAccountUsage() => customSelect(
        '''
        SELECT a.id AS id,
          (SELECT COUNT(*) FROM transactions x
           WHERE x.account_id = a.id OR x.voucher_account_id = a.id)
          + (SELECT COUNT(*) FROM transfers x
             WHERE x.from_account_id = a.id OR x.to_account_id = a.id) AS n
        FROM accounts a
        ''',
        readsFrom: {accounts, transactions, transfers},
      ).watch().map(
            (rows) => {for (final r in rows) r.read<int>('id'): r.read<int>('n')},
          );

  Future<int> countAccountUsage(int accountId) async {
    final row = await customSelect(
      '''
      SELECT (SELECT COUNT(*) FROM transactions x
              WHERE x.account_id = ?1 OR x.voucher_account_id = ?1)
        + (SELECT COUNT(*) FROM transfers x
           WHERE x.from_account_id = ?1 OR x.to_account_id = ?1) AS n
      ''',
      variables: [Variable.withInt(accountId)],
      readsFrom: {transactions, transfers},
    ).getSingle();
    return row.read<int>('n');
  }

  /// Elimina un conto. Se [mergeInto] è valorizzato, movimenti, trasferimenti,
  /// spese ricorrenti e saldo iniziale vengono uniti a quel conto (il saldo del conto di
  /// destinazione diventa la somma dei due). I trasferimenti tra i due conti
  /// diventano interni e vengono eliminati.
  Future<void> deleteAccount(int accountId, {int? mergeInto}) =>
      transaction(() async {
        // L'obiettivo del conto passa al conto di destinazione, se quello
        // non ne ha già uno; altrimenti viene eliminato.
        final targetGoal = mergeInto == null
            ? null
            : await (select(savingsGoals)
                  ..where((g) => g.accountId.equals(mergeInto)))
                .getSingleOrNull();
        if (mergeInto != null && targetGoal == null) {
          await (update(savingsGoals)
                ..where((g) => g.accountId.equals(accountId)))
              .write(SavingsGoalsCompanion(accountId: Value(mergeInto)));
        } else {
          await (delete(savingsGoals)
                ..where((g) => g.accountId.equals(accountId)))
              .go();
        }
        if (mergeInto != null) {
          final source = await (select(accounts)
                ..where((a) => a.id.equals(accountId)))
              .getSingle();
          final target = await (select(accounts)
                ..where((a) => a.id.equals(mergeInto)))
              .getSingle();
          await update(accounts).replace(
            target.copyWith(
              initialBalanceCents:
                  target.initialBalanceCents + source.initialBalanceCents,
            ),
          );
          await (update(transactions)
                ..where((t) => t.accountId.equals(accountId)))
              .write(TransactionsCompanion(accountId: Value(mergeInto)));
          await (update(transactions)
                ..where((t) => t.voucherAccountId.equals(accountId)))
              .write(TransactionsCompanion(voucherAccountId: Value(mergeInto)));
          // Una spesa divisa tra i due conti uniti torna una spesa normale.
          await (update(transactions)
                ..where((t) => t.voucherAccountId.equalsExp(t.accountId)))
              .write(
            const TransactionsCompanion(
              voucherAccountId: Value(null),
              voucherCents: Value(0),
            ),
          );
          await (delete(transfers)
                ..where(
                  (t) =>
                      (t.fromAccountId.equals(accountId) &
                          t.toAccountId.equals(mergeInto)) |
                      (t.fromAccountId.equals(mergeInto) &
                          t.toAccountId.equals(accountId)),
                ))
              .go();
          await (update(transfers)
                ..where((t) => t.fromAccountId.equals(accountId)))
              .write(TransfersCompanion(fromAccountId: Value(mergeInto)));
          await (update(transfers)
                ..where((t) => t.toAccountId.equals(accountId)))
              .write(TransfersCompanion(toAccountId: Value(mergeInto)));
          await (update(recurringExpenses)
                ..where((r) => r.accountId.equals(accountId)))
              .write(RecurringExpensesCompanion(accountId: Value(mergeInto)));
        } else {
          await _deleteRecurringExpensesWhere(
            (r) => r.accountId.equals(accountId),
          );
        }
        await (delete(accounts)..where((a) => a.id.equals(accountId))).go();
      });

  // ---------------------------------------------------------------------------
  // Categorie
  // ---------------------------------------------------------------------------

  Stream<List<CategoryEntity>> watchCategories() => (select(categories)
        ..orderBy([
          (c) => OrderingTerm.asc(c.sortOrder),
          (c) => OrderingTerm.asc(c.name),
        ]))
      .watch();

  Future<List<CategoryEntity>> getCategories() => select(categories).get();

  Future<int> createCategory({
    required String name,
    required TxType type,
    required String iconKey,
    required int color,
  }) async {
    final maxOrder = categories.sortOrder.max();
    final current = await (selectOnly(categories)..addColumns([maxOrder]))
        .map((r) => r.read(maxOrder))
        .getSingle();
    return into(categories).insert(
      CategoriesCompanion.insert(
        name: name,
        type: type,
        iconKey: iconKey,
        color: color,
        sortOrder: Value((current ?? -1) + 1),
      ),
    );
  }

  Future<bool> updateCategory(CategoryEntity category) =>
      update(categories).replace(category);

  Future<int> countTransactionsForCategory(int categoryId) async {
    final count = transactions.id.count();
    final query = selectOnly(transactions)
      ..addColumns([count])
      ..where(transactions.categoryId.equals(categoryId));
    return query.map((r) => r.read(count) ?? 0).getSingle();
  }

  /// Numero di movimenti per categoria (id categoria -> conteggio).
  Stream<Map<int, int>> watchCategoryUsage() {
    final count = transactions.id.count();
    final query = selectOnly(transactions)
      ..addColumns([transactions.categoryId, count])
      ..groupBy([transactions.categoryId]);
    return query.watch().map(
          (rows) => {
            for (final r in rows)
              r.read(transactions.categoryId)!: r.read(count) ?? 0,
          },
        );
  }

  /// Elimina una categoria. Se [moveTransactionsTo] è valorizzato, i movimenti
  /// e le spese ricorrenti vengono spostati in quella categoria prima
  /// dell'eliminazione; altrimenti le spese ricorrenti vengono eliminate.
  Future<void> deleteCategory(int categoryId, {int? moveTransactionsTo}) =>
      transaction(() async {
        if (moveTransactionsTo != null) {
          await (update(transactions)
                ..where((t) => t.categoryId.equals(categoryId)))
              .write(TransactionsCompanion(categoryId: Value(moveTransactionsTo)));
          await (update(recurringExpenses)
                ..where((r) => r.categoryId.equals(categoryId)))
              .write(
            RecurringExpensesCompanion(categoryId: Value(moveTransactionsTo)),
          );
        } else {
          await _deleteRecurringExpensesWhere(
            (r) => r.categoryId.equals(categoryId),
          );
        }
        await (delete(budgets)..where((b) => b.categoryId.equals(categoryId)))
            .go();
        await (delete(categories)..where((c) => c.id.equals(categoryId))).go();
      });

  // ---------------------------------------------------------------------------
  // Budget
  // ---------------------------------------------------------------------------

  Stream<List<BudgetEntity>> watchBudgets() =>
      (select(budgets)..orderBy([(b) => OrderingTerm.asc(b.id)])).watch();

  Future<List<BudgetEntity>> getBudgets() =>
      (select(budgets)..orderBy([(b) => OrderingTerm.asc(b.id)])).get();

  /// Imposta il limite mensile di una categoria (lo crea o lo sostituisce).
  Future<void> setBudget(int categoryId, int amountCents) =>
      into(budgets).insert(
        BudgetsCompanion.insert(categoryId: categoryId, amountCents: amountCents),
        onConflict: DoUpdate(
          (_) => BudgetsCompanion(amountCents: Value(amountCents)),
          target: [budgets.categoryId],
        ),
      );

  Future<int> deleteBudget(int categoryId) =>
      (delete(budgets)..where((b) => b.categoryId.equals(categoryId))).go();

  // ---------------------------------------------------------------------------
  // Debiti
  // ---------------------------------------------------------------------------

  Stream<List<DebtEntity>> watchDebts() => (select(debts)
        ..orderBy([
          (d) => OrderingTerm.asc(d.sortOrder),
          (d) => OrderingTerm.asc(d.id),
        ]))
      .watch();

  Future<List<DebtEntity>> getDebts() => (select(debts)
        ..orderBy([
          (d) => OrderingTerm.asc(d.sortOrder),
          (d) => OrderingTerm.asc(d.id),
        ]))
      .get();

  /// Crea un debito. Per un debito a rate ([DebtKind.installments]) il
  /// totale è calcolato da rata e numero di rate.
  Future<int> createDebt({
    required String name,
    required int amountCents,
    required String iconKey,
    required int color,
    DebtKind kind = DebtKind.amount,
    int? installmentCents,
    int? installmentCount,
    int paidInstallments = 0,
  }) async {
    final installments = kind == DebtKind.installments;
    final maxOrder = debts.sortOrder.max();
    final current = await (selectOnly(debts)..addColumns([maxOrder]))
        .map((r) => r.read(maxOrder))
        .getSingle();
    return into(debts).insert(
      DebtsCompanion.insert(
        name: name,
        amountCents: debtTotalCents(
          kind: kind,
          amountCents: amountCents,
          installmentCents: installmentCents,
          installmentCount: installmentCount,
        ),
        iconKey: iconKey,
        color: color,
        sortOrder: Value((current ?? -1) + 1),
        kind: Value(kind),
        installmentCents: Value(installments ? installmentCents : null),
        installmentCount: Value(installments ? installmentCount : null),
        paidInstallments: Value(installments ? paidInstallments : 0),
      ),
    );
  }

  /// Aggiorna un debito, ricalcolando il totale di quelli a rate (e
  /// azzerando i campi delle rate per quelli a importo totale).
  Future<bool> updateDebt(DebtEntity debt) {
    final installments = debt.kind == DebtKind.installments;
    return update(debts).replace(
      debt.copyWith(
        amountCents: debtTotalCents(
          kind: debt.kind,
          amountCents: debt.amountCents,
          installmentCents: debt.installmentCents,
          installmentCount: debt.installmentCount,
        ),
        installmentCents: Value(installments ? debt.installmentCents : null),
        installmentCount: Value(installments ? debt.installmentCount : null),
        paidInstallments: installments ? debt.paidInstallments : 0,
      ),
    );
  }

  /// Elimina un debito: le spese collegate restano, senza debito, e le
  /// spese ricorrenti collegate continuano scollegate.
  Future<void> deleteDebt(int debtId) => transaction(() async {
        await (update(transactions)..where((t) => t.debtId.equals(debtId)))
            .write(const TransactionsCompanion(debtId: Value(null)));
        await (update(recurringExpenses)
              ..where((r) => r.debtId.equals(debtId)))
            .write(const RecurringExpensesCompanion(debtId: Value(null)));
        await (delete(debts)..where((d) => d.id.equals(debtId))).go();
      });

  /// Pagamenti di ogni debito (id debito -> totale, numero, ultima data).
  Stream<Map<int, DebtPayments>> watchDebtPayments() {
    final (query, read) = _debtPaymentsQuery();
    return query.watch().map(read);
  }

  /// Come [watchDebtPayments], letti una volta sola.
  Future<Map<int, DebtPayments>> getDebtPayments() {
    final (query, read) = _debtPaymentsQuery();
    return query.get().then(read);
  }

  (JoinedSelectStatement, Map<int, DebtPayments> Function(List<TypedResult>))
      _debtPaymentsQuery() {
    final sum = transactions.amountCents.sum();
    final count = transactions.id.count();
    final last = transactions.date.max();
    final query = selectOnly(transactions)
      ..addColumns([transactions.debtId, sum, count, last])
      ..where(
        transactions.debtId.isNotNull() &
            transactions.type.equalsValue(TxType.expense),
      )
      ..groupBy([transactions.debtId]);
    return (
      query,
      (rows) => {
            for (final r in rows)
              r.read(transactions.debtId)!: (
                paidCents: r.read(sum) ?? 0,
                count: r.read(count) ?? 0,
                lastDate: r.read(last),
              ),
          },
    );
  }

  // ---------------------------------------------------------------------------
  // Spese ricorrenti
  // ---------------------------------------------------------------------------

  Stream<List<RecurringExpenseEntity>> watchRecurringExpenses() =>
      (select(recurringExpenses)..orderBy([(r) => OrderingTerm.asc(r.id)]))
          .watch();

  Future<List<RecurringExpenseEntity>> getRecurringExpenses() =>
      (select(recurringExpenses)..orderBy([(r) => OrderingTerm.asc(r.id)]))
          .get();

  Future<RecurringExpenseEntity?> getRecurringExpense(int id) =>
      (select(recurringExpenses)..where((r) => r.id.equals(id)))
          .getSingleOrNull();

  /// Crea una spesa ricorrente. Le scadenze fino a [lastHandledDate]
  /// compreso non vengono registrate (es. quelle già passate).
  Future<int> createRecurringExpense({
    required String name,
    required int amountCents,
    required int categoryId,
    required int accountId,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
    bool autoRecord = false,
    int? reminderDaysBefore,
    DateTime? lastHandledDate,
    int? debtId,
  }) =>
      into(recurringExpenses).insert(
        RecurringExpensesCompanion.insert(
          name: name,
          amountCents: amountCents,
          categoryId: categoryId,
          accountId: accountId,
          frequency: frequency,
          startDate: _day(startDate),
          endDate: Value(endDate == null ? null : _day(endDate)),
          autoRecord: Value(autoRecord),
          reminderDaysBefore: Value(reminderDaysBefore),
          lastHandledDate:
              Value(lastHandledDate == null ? null : _day(lastHandledDate)),
          debtId: Value(debtId),
        ),
      );

  Future<bool> updateRecurringExpense(RecurringExpenseEntity expense) =>
      update(recurringExpenses).replace(
        expense.copyWith(
          startDate: _day(expense.startDate),
          endDate: Value(expense.endDate == null ? null : _day(expense.endDate!)),
          lastHandledDate: Value(
            expense.lastHandledDate == null
                ? null
                : _day(expense.lastHandledDate!),
          ),
        ),
      );

  /// Elimina una spesa ricorrente: le spese già generate restano, scollegate.
  Future<void> deleteRecurringExpense(int id) =>
      _deleteRecurringExpensesWhere((r) => r.id.equals(id));

  Future<void> _deleteRecurringExpensesWhere(
    Expression<bool> Function(RecurringExpenses r) filter,
  ) =>
      transaction(() async {
        final ids = await (selectOnly(recurringExpenses)
              ..addColumns([recurringExpenses.id])
              ..where(filter(recurringExpenses)))
            .map((r) => r.read(recurringExpenses.id)!)
            .get();
        if (ids.isEmpty) return;
        await (update(transactions)
              ..where((t) => t.recurringExpenseId.isIn(ids)))
            .write(const TransactionsCompanion(recurringExpenseId: Value(null)));
        await (delete(recurringExpenses)..where((r) => r.id.isIn(ids))).go();
      });

  /// Registra la scadenza [date] di una spesa ricorrente come spesa (con
  /// [amountCents] al posto dell'importo previsto, se indicato) e la segna
  /// come gestita. Restituisce l'id del movimento.
  ///
  /// Se la spesa è collegata a un debito, il movimento è un pagamento del
  /// debito.
  Future<int> recordRecurringOccurrence(
    RecurringExpenseEntity expense,
    DateTime date, {
    int? amountCents,
  }) =>
      transaction(() async {
        final id = await addTransaction(
          type: TxType.expense,
          amountCents: amountCents ?? expense.amountCents,
          categoryId: expense.categoryId,
          accountId: expense.accountId,
          date: date,
          note: expense.name,
          debtId: expense.debtId,
          recurringExpenseId: expense.id,
        );
        await _markRecurringHandled(expense.id, date);
        return id;
      });

  /// Salta la scadenza [date]: non viene registrata e non è più da
  /// confermare.
  Future<void> skipRecurringOccurrence(int expenseId, DateTime date) =>
      _markRecurringHandled(expenseId, date);

  /// Segna come pagata la scadenza [date] da una spesa inserita a mano e
  /// collegata alla spesa ricorrente: non è più da confermare.
  Future<void> markRecurringOccurrencePaid(int expenseId, DateTime date) =>
      _markRecurringHandled(expenseId, date);

  /// Sposta in avanti (mai indietro) l'ultima scadenza gestita.
  Future<void> _markRecurringHandled(int expenseId, DateTime date) async {
    final day = _day(date);
    await (update(recurringExpenses)
          ..where(
            (r) =>
                r.id.equals(expenseId) &
                (r.lastHandledDate.isNull() |
                    r.lastHandledDate.isSmallerThanValue(day)),
          ))
        .write(RecurringExpensesCompanion(lastHandledDate: Value(day)));
  }

  /// Spese generate da ogni spesa ricorrente: id -> (giorno -> importo
  /// registrato in quel giorno, in centesimi).
  Stream<Map<int, Map<DateTime, int>>> watchRecurringTransactionAmounts() {
    final sum = transactions.amountCents.sum();
    final query = selectOnly(transactions)
      ..addColumns([transactions.recurringExpenseId, transactions.date, sum])
      ..where(
        transactions.recurringExpenseId.isNotNull() &
            transactions.type.equalsValue(TxType.expense),
      )
      ..groupBy([transactions.recurringExpenseId, transactions.date]);
    return query.watch().map((rows) {
      final result = <int, Map<DateTime, int>>{};
      for (final r in rows) {
        final int id = r.read(transactions.recurringExpenseId)!;
        (result[id] ??= {})[r.read(transactions.date)!] = r.read(sum) ?? 0;
      }
      return result;
    });
  }

  // ---------------------------------------------------------------------------
  // Obiettivi di risparmio
  // ---------------------------------------------------------------------------

  Stream<List<SavingsGoalEntity>> watchSavingsGoals() =>
      (select(savingsGoals)..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();

  Future<List<SavingsGoalEntity>> getSavingsGoals() =>
      (select(savingsGoals)..orderBy([(g) => OrderingTerm.asc(g.id)])).get();

  /// Crea l'obiettivo di [accountId] (un conto ne ha al massimo uno).
  Future<int> createSavingsGoal({
    required int accountId,
    required String name,
    required int targetCents,
    DateTime? deadline,
  }) =>
      into(savingsGoals).insert(
        SavingsGoalsCompanion.insert(
          accountId: accountId,
          name: name,
          targetCents: targetCents,
          deadline: Value(deadline == null ? null : _day(deadline)),
        ),
      );

  Future<bool> updateSavingsGoal(SavingsGoalEntity goal) =>
      update(savingsGoals).replace(
        goal.copyWith(
          deadline: Value(goal.deadline == null ? null : _day(goal.deadline!)),
        ),
      );

  Future<int> deleteSavingsGoal(int id) =>
      (delete(savingsGoals)..where((g) => g.id.equals(id))).go();

  /// Variazioni del saldo dei conti che hanno un obiettivo (id conto ->
  /// variazioni, dalla più vecchia), con le stesse regole di
  /// [watchAccountBalances].
  Stream<Map<int, List<BalanceDelta>>> watchGoalAccountDeltas() => customSelect(
        '''
        SELECT g.account_id AS account_id, x.date AS date,
          CASE WHEN x.type = ${TxType.income.index}
               THEN x.amount_cents - x.voucher_cents
               ELSE x.voucher_cents - x.amount_cents END AS delta
        FROM savings_goals g JOIN transactions x ON x.account_id = g.account_id
        UNION ALL
        SELECT g.account_id, x.date,
          CASE WHEN x.type = ${TxType.income.index}
               THEN x.voucher_cents ELSE -x.voucher_cents END
        FROM savings_goals g
        JOIN transactions x ON x.voucher_account_id = g.account_id
        UNION ALL
        SELECT g.account_id, x.date, x.amount_cents
        FROM savings_goals g JOIN transfers x ON x.to_account_id = g.account_id
        UNION ALL
        SELECT g.account_id, x.date, -x.amount_cents
        FROM savings_goals g JOIN transfers x ON x.from_account_id = g.account_id
        ORDER BY date
        ''',
        readsFrom: {savingsGoals, transactions, transfers},
      ).watch().map((rows) {
        final result = <int, List<BalanceDelta>>{};
        for (final r in rows) {
          final delta = r.read<int>('delta');
          if (delta == 0) continue;
          (result[r.read<int>('account_id')] ??= []).add(
            (r.read<DateTime>('date'), delta),
          );
        }
        return result;
      });

  // ---------------------------------------------------------------------------
  // Etichette
  // ---------------------------------------------------------------------------

  /// Etichette in ordine alfabetico.
  Stream<List<TagEntity>> watchTags() => (select(tags)
        ..orderBy([
          (t) => OrderingTerm.asc(t.name.collate(Collate.noCase)),
          (t) => OrderingTerm.asc(t.id),
        ]))
      .watch();

  Future<List<TagEntity>> getTags() => watchTags().first;

  /// Etichetta con questo nome (senza distinzione di maiuscole), se c'è.
  Future<TagEntity?> findTagByName(String name) async {
    final n = name.trim().toLowerCase();
    return (await getTags())
        .where((t) => t.name.trim().toLowerCase() == n)
        .firstOrNull;
  }

  /// Crea un'etichetta; se ne esiste già una con lo stesso nome (senza
  /// distinzione di maiuscole) restituisce quella. Restituisce l'id.
  Future<int> createTag({required String name, required int color}) =>
      transaction(() async {
        final trimmed = name.trim();
        final existing = await findTagByName(trimmed);
        if (existing != null) return existing.id;
        return into(tags).insert(
          TagsCompanion.insert(name: trimmed, color: color),
        );
      });

  Future<bool> updateTag(TagEntity tag) =>
      update(tags).replace(tag.copyWith(name: tag.name.trim()));

  /// Elimina un'etichetta: i movimenti restano, senza quell'etichetta.
  Future<int> deleteTag(int id) =>
      (delete(tags)..where((t) => t.id.equals(id))).go();

  /// Numero di movimenti per etichetta (id etichetta -> conteggio).
  Stream<Map<int, int>> watchTagUsage() {
    final count = transactionTags.id.count();
    final query = selectOnly(transactionTags)
      ..addColumns([transactionTags.tagId, count])
      ..groupBy([transactionTags.tagId]);
    return query.watch().map(
          (rows) => {
            for (final r in rows)
              r.read(transactionTags.tagId)!: r.read(count) ?? 0,
          },
        );
  }

  /// Etichette di ogni movimento che ne ha (id movimento -> etichette in
  /// ordine alfabetico).
  Stream<Map<int, List<TagEntity>>> watchTransactionTags() {
    final query = select(transactionTags).join([
      innerJoin(tags, tags.id.equalsExp(transactionTags.tagId)),
    ])
      ..orderBy([
        OrderingTerm.asc(tags.name.collate(Collate.noCase)),
        OrderingTerm.asc(tags.id),
      ]);
    return query.watch().map((rows) {
      final result = <int, List<TagEntity>>{};
      for (final r in rows) {
        (result[r.readTable(transactionTags).transactionId] ??= [])
            .add(r.readTable(tags));
      }
      return result;
    });
  }

  /// Sostituisce le etichette del movimento [transactionId] con [tagIds].
  Future<void> setTransactionTags(int transactionId, Iterable<int> tagIds) =>
      transaction(() async {
        await (delete(transactionTags)
              ..where((t) => t.transactionId.equals(transactionId)))
            .go();
        final ids = tagIds.toSet();
        if (ids.isEmpty) return;
        await batch(
          (b) => b.insertAll(transactionTags, [
            for (final id in ids)
              TransactionTagsCompanion.insert(
                transactionId: transactionId,
                tagId: id,
              ),
          ]),
        );
      });

  // ---------------------------------------------------------------------------
  // Allegati
  // ---------------------------------------------------------------------------

  /// Colonne degli allegati senza il contenuto (che può pesare).
  List<GeneratedColumn<Object>> get _attachmentInfoColumns => [
        attachments.id,
        attachments.transactionId,
        attachments.name,
        attachments.mimeType,
        attachments.sizeBytes,
        attachments.createdAt,
      ];

  AttachmentInfo _readAttachmentInfo(TypedResult r) => AttachmentInfo(
        id: r.read(attachments.id)!,
        transactionId: r.read(attachments.transactionId)!,
        name: r.read(attachments.name)!,
        mimeType: r.read(attachments.mimeType)!,
        sizeBytes: r.read(attachments.sizeBytes)!,
        createdAt: r.read(attachments.createdAt)!,
      );

  /// Allegati del movimento [transactionId], senza il contenuto, dal primo
  /// aggiunto.
  Stream<List<AttachmentInfo>> watchAttachments(int transactionId) =>
      (selectOnly(attachments)
            ..addColumns(_attachmentInfoColumns)
            ..where(attachments.transactionId.equals(transactionId))
            ..orderBy([OrderingTerm.asc(attachments.id)]))
          .watch()
          .map((rows) => rows.map(_readAttachmentInfo).toList());

  /// Numero di allegati di ogni movimento che ne ha.
  Stream<Map<int, int>> watchAttachmentCounts() {
    final count = attachments.id.count();
    final query = selectOnly(attachments)
      ..addColumns([attachments.transactionId, count])
      ..groupBy([attachments.transactionId]);
    return query.watch().map(
          (rows) => {
            for (final r in rows)
              r.read(attachments.transactionId)!: r.read(count) ?? 0,
          },
        );
  }

  /// Numero e dimensione totale (in byte) di tutti gli allegati.
  Stream<({int count, int bytes})> watchAttachmentsUsage() {
    final count = attachments.id.count();
    final size = attachments.sizeBytes.sum();
    return (selectOnly(attachments)..addColumns([count, size]))
        .watchSingle()
        .map((r) => (count: r.read(count) ?? 0, bytes: r.read(size) ?? 0));
  }

  /// Contenuto dell'allegato [id] (`null` se non esiste più).
  Future<Uint8List?> getAttachmentData(int id) =>
      (selectOnly(attachments)
            ..addColumns([attachments.data])
            ..where(attachments.id.equals(id)))
          .map((r) => r.read(attachments.data))
          .getSingleOrNull();

  /// Allegati del movimento [transactionId] con il contenuto (per poterli
  /// reinserire con "Annulla").
  Future<List<AttachmentEntity>> getAttachmentsWithData(int transactionId) =>
      (select(attachments)
            ..where((a) => a.transactionId.equals(transactionId))
            ..orderBy([(a) => OrderingTerm.asc(a.id)]))
          .get();

  /// Allega un file al movimento [transactionId].
  Future<int> addAttachment({
    required int transactionId,
    required String name,
    required String mimeType,
    required Uint8List data,
  }) =>
      into(attachments).insert(
        AttachmentsCompanion.insert(
          transactionId: transactionId,
          name: name,
          mimeType: mimeType,
          sizeBytes: data.length,
          data: data,
        ),
      );

  Future<int> deleteAttachment(int id) =>
      (delete(attachments)..where((a) => a.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // Movimenti (entrate e uscite)
  // ---------------------------------------------------------------------------

  /// Movimenti con data in [start, end), dal più recente.
  Stream<List<TransactionWithCategory>> watchTransactionsBetween(
    DateTime start,
    DateTime end,
  ) =>
      _watchTransactions(
        transactions.date.isBiggerOrEqualValue(start) &
            transactions.date.isSmallerThanValue(end),
      );

  /// Tutti i pagamenti collegati a un debito, dal più recente.
  Stream<List<TransactionWithCategory>> watchDebtTransactions(int debtId) =>
      _watchTransactions(transactions.debtId.equals(debtId));

  /// Un movimento con categoria e conto, `null` se non esiste più.
  Future<TransactionWithCategory?> getTransactionWithCategory(int id) async =>
      (await _watchTransactions(transactions.id.equals(id)).first).firstOrNull;

  Stream<List<TransactionWithCategory>> _watchTransactions(
    Expression<bool> filter,
  ) {
    final voucher = alias(accounts, 'voucher_account');
    final query = select(transactions).join([
      innerJoin(categories, categories.id.equalsExp(transactions.categoryId)),
      innerJoin(accounts, accounts.id.equalsExp(transactions.accountId)),
      leftOuterJoin(voucher, voucher.id.equalsExp(transactions.voucherAccountId)),
      leftOuterJoin(debts, debts.id.equalsExp(transactions.debtId)),
    ])
      ..where(filter)
      ..orderBy([
        OrderingTerm.desc(transactions.date),
        OrderingTerm.desc(transactions.id),
      ]);

    return combineLatest2(
      query.watch(),
      combineLatest2(
        watchTransactionTags(),
        watchAttachmentCounts(),
        (tags, files) => (tags: tags, files: files),
      ),
      (rows, extra) => [
        for (final row in rows)
          TransactionWithCategory(
            row.readTable(transactions),
            row.readTable(categories),
            row.readTable(accounts),
            row.readTableOrNull(voucher),
            row.readTableOrNull(debts),
            extra.tags[row.readTable(transactions).id] ?? const [],
            extra.files[row.readTable(transactions).id] ?? 0,
          ),
      ],
    );
  }

  Stream<int> watchTransactionCount() {
    final count = transactions.id.count();
    return (selectOnly(transactions)..addColumns([count]))
        .map((r) => r.read(count) ?? 0)
        .watchSingle();
  }

  /// Aggiunge un movimento. Per una spesa pagata in parte con i buoni pasto,
  /// [voucherCents] (compresi in [amountCents]) escono da [voucherAccountId]
  /// e il resto da [accountId]. Una spesa può essere il pagamento di un
  /// debito ([debtId]); per le entrate il debito viene ignorato.
  Future<int> addTransaction({
    required TxType type,
    required int amountCents,
    required int categoryId,
    required int accountId,
    required DateTime date,
    String note = '',
    int? voucherAccountId,
    int voucherCents = 0,
    int? debtId,
    int? recurringExpenseId,
    Iterable<int> tagIds = const [],
  }) {
    final split = normalizeVoucherSplit(
      amountCents: amountCents,
      accountId: accountId,
      voucherAccountId: type == TxType.expense ? voucherAccountId : null,
      voucherCents: voucherCents,
    );
    // Una funzione, non un Future già avviato: dentro la transazione
    // l'inserimento deve partire lì, altrimenti aspetterebbe la transazione
    // che a sua volta aspetta lui.
    Future<int> insert() => into(transactions).insert(
      TransactionsCompanion.insert(
        type: type,
        amountCents: amountCents,
        categoryId: categoryId,
        accountId: split.accountId,
        voucherAccountId: Value(split.voucherAccountId),
        voucherCents: Value(split.voucherCents),
        debtId: Value(type == TxType.expense ? debtId : null),
        recurringExpenseId:
            Value(type == TxType.expense ? recurringExpenseId : null),
        date: _day(date),
        note: Value(note),
      ),
    );
    if (tagIds.isEmpty) return insert();
    return transaction(() async {
      final id = await insert();
      await setTransactionTags(id, tagIds);
      return id;
    });
  }

  Future<bool> updateTransaction(TransactionEntity tx) {
    final split = normalizeVoucherSplit(
      amountCents: tx.amountCents,
      accountId: tx.accountId,
      voucherAccountId:
          tx.type == TxType.expense ? tx.voucherAccountId : null,
      voucherCents: tx.voucherCents,
    );
    return update(transactions).replace(
      tx.copyWith(
        date: _day(tx.date),
        accountId: split.accountId,
        voucherAccountId: Value(split.voucherAccountId),
        voucherCents: split.voucherCents,
        debtId: Value(tx.type == TxType.expense ? tx.debtId : null),
        recurringExpenseId: Value(
          tx.type == TxType.expense ? tx.recurringExpenseId : null,
        ),
      ),
    );
  }

  Future<int> deleteTransaction(int id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();

  /// Reinserisce un movimento appena eliminato (per "Annulla"), con le sue
  /// etichette e i suoi allegati.
  Future<int> restoreTransaction(
    TransactionEntity tx, {
    Iterable<int> tagIds = const [],
    Iterable<AttachmentEntity> attachments = const [],
  }) =>
      transaction(() async {
        final id =
            await into(transactions).insert(tx, mode: InsertMode.insertOrReplace);
        await setTransactionTags(tx.id, tagIds);
        for (final a in attachments) {
          await into(this.attachments).insert(a);
        }
        return id;
      });

  Future<void> insertTransactions(List<TransactionsCompanion> rows) =>
      batch((b) => b.insertAll(transactions, rows));

  // ---------------------------------------------------------------------------
  // Trasferimenti tra conti
  // ---------------------------------------------------------------------------

  /// Trasferimenti con data in [start, end), dal più recente.
  Stream<List<TransferWithAccounts>> watchTransfersBetween(
    DateTime start,
    DateTime end,
  ) {
    final from = alias(accounts, 'from_account');
    final to = alias(accounts, 'to_account');
    final query = select(transfers).join([
      innerJoin(from, from.id.equalsExp(transfers.fromAccountId)),
      innerJoin(to, to.id.equalsExp(transfers.toAccountId)),
    ])
      ..where(
        transfers.date.isBiggerOrEqualValue(start) &
            transfers.date.isSmallerThanValue(end),
      )
      ..orderBy([
        OrderingTerm.desc(transfers.date),
        OrderingTerm.desc(transfers.id),
      ]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              TransferWithAccounts(
                row.readTable(transfers),
                row.readTable(from),
                row.readTable(to),
              ),
          ],
        );
  }

  /// Movimenti e trasferimenti insieme, dal più recente.
  Stream<List<Movement>> watchMovementsBetween(DateTime start, DateTime end) =>
      combineLatest2(
        watchTransactionsBetween(start, end),
        watchTransfersBetween(start, end),
        mergeMovements,
      );

  Future<int> addTransfer({
    required int fromAccountId,
    required int toAccountId,
    required int amountCents,
    required DateTime date,
    String note = '',
  }) {
    assert(fromAccountId != toAccountId);
    return into(transfers).insert(
      TransfersCompanion.insert(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amountCents: amountCents,
        date: _day(date),
        note: Value(note),
      ),
    );
  }

  Future<bool> updateTransfer(TransferEntity transfer) =>
      update(transfers).replace(transfer.copyWith(date: _day(transfer.date)));

  Future<int> deleteTransfer(int id) =>
      (delete(transfers)..where((t) => t.id.equals(id))).go();

  Future<int> restoreTransfer(TransferEntity transfer) =>
      into(transfers).insert(transfer, mode: InsertMode.insertOrReplace);

  Future<void> insertTransfers(List<TransfersCompanion> rows) =>
      batch((b) => b.insertAll(transfers, rows));

  /// Elimina movimenti e trasferimenti (conti e categorie restano).
  /// Restituisce il numero di righe eliminate.
  Future<int> deleteAllMovements() => transaction(() async {
        final a = await delete(transactions).go();
        final b = await delete(transfers).go();
        return a + b;
      });

  // ---------------------------------------------------------------------------
  // Retribuzione (RAL e RAT)
  // ---------------------------------------------------------------------------

  /// Profili contrattuali, dal più recente.
  Stream<List<SalaryProfileEntity>> watchSalaryProfiles() =>
      (select(salaryProfiles)..orderBy([
            (p) => OrderingTerm.desc(p.validFrom),
            (p) => OrderingTerm.desc(p.id),
          ]))
          .watch();

  /// Voci di tutti i profili, nell'ordine scelto.
  Stream<List<SalaryItemEntity>> watchSalaryItems() =>
      (select(salaryItems)..orderBy([
            (i) => OrderingTerm.asc(i.sortOrder),
            (i) => OrderingTerm.asc(i.id),
          ]))
          .watch();

  Future<List<SalaryProfileEntity>> getSalaryProfiles() =>
      watchSalaryProfiles().first;

  Future<List<SalaryItemEntity>> getSalaryItems() => watchSalaryItems().first;

  /// Crea un profilo (con [id] nullo) o lo modifica, insieme alle sue voci:
  /// quelle che c'erano sono sostituite da [items], in quest'ordine.
  /// Restituisce l'id del profilo.
  Future<int> saveSalaryProfile(
    SalaryProfilesCompanion profile,
    List<SalaryItemsCompanion> items, {
    int? id,
  }) => transaction(() async {
    final validFrom = profile.validFrom;
    final row = validFrom.present
        ? profile.copyWith(validFrom: Value(_day(validFrom.value)))
        : profile;
    final int profileId;
    if (id == null) {
      profileId = await into(salaryProfiles).insert(row);
    } else {
      profileId = id;
      await (update(
        salaryProfiles,
      )..where((p) => p.id.equals(id))).write(row);
      await (delete(
        salaryItems,
      )..where((i) => i.profileId.equals(id))).go();
    }
    for (final (i, item) in items.indexed) {
      await into(salaryItems).insert(
        item.copyWith(profileId: Value(profileId), sortOrder: Value(i)),
      );
    }
    return profileId;
  });

  /// Elimina un profilo e le sue voci.
  Future<int> deleteSalaryProfile(int id) =>
      (delete(salaryProfiles)..where((p) => p.id.equals(id))).go();

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
