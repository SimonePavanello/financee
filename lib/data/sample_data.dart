import 'dart:math';

import 'package:drift/drift.dart';

import '../core/utils/formatters.dart';
import '../l10n/l10n.dart';
import 'app_database.dart';
import 'default_categories.dart';

/// Colore dell'etichetta dei dati di esempio (arancio).
const kSampleTagColor = 0xFFF97316;

/// Genera sei mesi di movimenti realistici per esplorare l'app.
/// Usa le categorie predefinite (se rinominate, quei movimenti vengono
/// saltati) e crea, se mancano, i conti "Contanti" e "Risparmi".
/// Le spese di un weekend a Roma hanno l'etichetta "Weekend a Roma".
/// Restituisce il numero di righe inserite (movimenti + trasferimenti).
Future<int> insertSampleData(AppDatabase db, {DateTime? now}) async {
  final categories = await db.getCategories();
  // Per nome italiano della categoria predefinita, in qualunque lingua sia
  // salvata.
  final byName = {
    for (final d in kDefaultCategories)
      if (categories.where((c) => c.type == d.type && d.matches(c.name))
          case final found when found.isNotEmpty)
        d.italianName: found.first,
  };
  final today = now ?? DateTime.now();
  final rnd = Random(42);

  // Conti
  var accounts = await db.getAccounts();
  Future<int> ensureAccount(String name, String icon, int color, int initial) async {
    final existing = accounts
        .where((a) => a.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (existing != null) return existing.id;
    return db.createAccount(
      name: name,
      iconKey: icon,
      color: color,
      initialBalanceCents: initial,
    );
  }

  final main = accounts.firstOrNull?.id ??
      await ensureAccount(
        kDefaultAccount.name,
        kDefaultAccount.iconKey,
        kDefaultAccount.color,
        0,
      );
  final cash = await ensureAccount(
    kCashAccount.name,
    kCashAccount.iconKey,
    kCashAccount.color,
    8000,
  );
  final savings = await ensureAccount(
    kSavingsAccount.name,
    kSavingsAccount.iconKey,
    kSavingsAccount.color,
    250000,
  );
  accounts = await db.getAccounts();

  final rows = <TransactionsCompanion>[];
  // Movimenti con l'etichetta del weekend a Roma: (giorno, descrizione).
  final romeTrip = <(DateTime, String)>[];
  final transfers = <TransfersCompanion>[];

  T pick<T>(List<T> items) => items[rnd.nextInt(items.length)];

  void add(String category, double amount, DateTime date, String note,
      {int? account}) {
    final c = byName[category];
    if (c == null || date.isAfter(today)) return;
    rows.add(
      TransactionsCompanion.insert(
        type: c.type,
        amountCents: (amount * 100).round(),
        categoryId: c.id,
        accountId: account ?? main,
        date: DateTime(date.year, date.month, date.day),
        note: Value(_t(note)),
      ),
    );
  }

  void move(int from, int to, double amount, DateTime date, String note) {
    if (date.isAfter(today)) return;
    transfers.add(
      TransfersCompanion.insert(
        fromAccountId: from,
        toAccountId: to,
        amountCents: (amount * 100).round(),
        date: DateTime(date.year, date.month, date.day),
        note: Value(_t(note)),
      ),
    );
  }

  for (var m = 5; m >= 0; m--) {
    final month = DateTime(today.year, today.month - m);
    DateTime day(int d) => DateTime(month.year, month.month, d);

    // Entrate
    add('Stipendio', 1950 + rnd.nextInt(120).toDouble(), day(1),
        '${_t('Stipendio')} ${formatMonthName(month)}');
    if (m.isEven) {
      add('Freelance', 250 + rnd.nextInt(350).toDouble(), day(20),
          pick(['Progetto sito web', 'Consulenza', 'Logo per cliente']));
    }
    if (m == 4) add('Rimborsi', 85, day(9), 'Rimborso 730');
    if (m == 1) {
      add('Investimenti', 64.3, day(15), 'Cedola BTP', account: savings);
    }

    // Trasferimenti
    move(main, savings, 200, day(2), 'Accantonamento mensile');
    move(main, cash, 100, day(4), 'Prelievo bancomat');
    if (m.isOdd) move(main, cash, 50, day(18), 'Prelievo bancomat');

    // Casa e bollette
    add('Casa', 650, day(3), 'Affitto');
    add('Bollette', 55 + rnd.nextInt(45) + rnd.nextInt(99) / 100, day(8), 'Luce');
    add('Bollette', 30 + rnd.nextInt(60) + rnd.nextInt(99) / 100, day(12), 'Gas');
    add('Bollette', 27.99, day(15), 'Internet fibra');

    // Abbonamenti
    add('Abbonamenti', 13.99, day(5), 'Netflix');
    add('Abbonamenti', 11.99, day(10), 'Spotify');
    add('Abbonamenti', 39, day(2), 'Palestra');

    // Spesa settimanale
    for (final d in [2, 9, 16, 23]) {
      add('Spesa', 38 + rnd.nextInt(70) + rnd.nextInt(99) / 100,
          day(d + rnd.nextInt(3)),
          pick(['Esselunga', 'Coop', 'Conad', 'Lidl', 'Carrefour']));
    }

    // Ristoranti: spesso in contanti
    final dinners = 3 + rnd.nextInt(3);
    for (var i = 0; i < dinners; i++) {
      add('Ristoranti e bar', 8 + rnd.nextInt(45) + 0.5, day(1 + rnd.nextInt(28)),
          pick(['Pizzeria da Gino', 'Aperitivo', 'Sushi', 'Colazione al bar', 'Trattoria']),
          account: rnd.nextBool() ? cash : main);
    }

    // Trasporti
    add('Trasporti', 35, day(1), 'Abbonamento mezzi');
    add('Trasporti', 55 + rnd.nextInt(25).toDouble(), day(6 + rnd.nextInt(5)), 'Benzina');

    // Svago, shopping, salute
    if (rnd.nextBool()) {
      add('Svago', 9.5 * (1 + rnd.nextInt(2)), day(14 + rnd.nextInt(10)), 'Cinema',
          account: cash);
    }
    if (m == 3) add('Svago', 68, day(21), 'Concerto');
    if (rnd.nextInt(3) > 0) {
      add('Shopping', 30 + rnd.nextInt(90).toDouble(), day(18 + rnd.nextInt(8)),
          pick(['Zalando', 'Amazon', 'Decathlon', 'IKEA']));
    }
    if (rnd.nextBool()) {
      add('Salute', 12 + rnd.nextInt(30).toDouble(), day(1 + rnd.nextInt(27)), 'Farmacia',
          account: cash);
    }
    if (m == 2) {
      for (final (category, amount, d, note) in [
        ('Viaggi', 320.0, 12, 'Treno e hotel'),
        ('Ristoranti e bar', 46.0, 12, 'Cena a Trastevere'),
        ('Svago', 22.0, 13, 'Musei Vaticani'),
      ]) {
        add(category, amount, day(d), note);
        romeTrip.add((day(d), _t(note)));
      }
    }
    if (m == 4) add('Regali', 45, day(18), 'Regalo compleanno Marta', account: cash);
    if (m == 5) add('Istruzione', 120, day(10), 'Corso di inglese');
  }

  await db.insertTransactions(rows);
  await db.insertTransfers(transfers);
  await _tagRomeTrip(db, romeTrip.where((t) => !t.$1.isAfter(today)));
  return rows.length + transfers.length;
}

Future<void> _tagRomeTrip(
  AppDatabase db,
  Iterable<(DateTime, String)> trip,
) async {
  if (trip.isEmpty) return;
  final first = trip.first.$1;
  final txs = await db
      .watchTransactionsBetween(first, first.add(const Duration(days: 3)))
      .first;
  final ids = [
    for (final t in txs)
      if (trip.any((r) => r.$1 == t.tx.date && r.$2 == t.tx.note)) t.tx.id,
  ];
  if (ids.isEmpty) return;
  final tagId = await db.createTag(
    name: _t('Weekend a Roma'),
    color: kSampleTagColor,
  );
  for (final id in ids) {
    final current = txs.firstWhere((t) => t.tx.id == id).tags;
    await db.setTransactionTags(id, {...current.map((t) => t.id), tagId});
  }
}

/// Descrizioni dei dati di esempio in inglese.
const _english = {
  'Stipendio': 'Salary',
  'Progetto sito web': 'Website project',
  'Consulenza': 'Consulting',
  'Logo per cliente': 'Client logo',
  'Rimborso 730': 'Tax refund',
  'Cedola BTP': 'Bond coupon',
  'Accantonamento mensile': 'Monthly savings',
  'Prelievo bancomat': 'ATM withdrawal',
  'Affitto': 'Rent',
  'Luce': 'Electricity',
  'Gas': 'Gas',
  'Internet fibra': 'Fibre internet',
  'Palestra': 'Gym',
  'Aperitivo': 'Drinks',
  'Colazione al bar': 'Breakfast at the café',
  'Abbonamento mezzi': 'Public transport pass',
  'Benzina': 'Petrol',
  'Cinema': 'Cinema',
  'Concerto': 'Concert',
  'Farmacia': 'Pharmacy',
  'Treno e hotel': 'Train and hotel',
  'Cena a Trastevere': 'Dinner in Trastevere',
  'Musei Vaticani': 'Vatican Museums',
  'Regalo compleanno Marta': "Marta's birthday present",
  'Corso di inglese': 'English course',
  'Weekend a Roma': 'Weekend in Rome',
};

/// [text] nella lingua dell'app (i nomi propri restano com'erano).
String _t(String text) =>
    appLanguage == AppLanguage.en ? _english[text] ?? text : text;
