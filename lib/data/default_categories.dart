import '../l10n/l10n.dart';
import 'app_database.dart';

/// Categoria predefinita, con il nome in ogni lingua dell'app.
class DefaultCategory {
  const DefaultCategory(
    this.italianName,
    this.englishName,
    this.type,
    this.iconKey,
    this.color,
  );

  final String italianName;
  final String englishName;
  final TxType type;
  final String iconKey;
  final int color;

  /// Nome nella lingua dell'app.
  String get name => nameIn(appLanguage);

  String nameIn(AppLanguage language) => switch (language) {
    AppLanguage.it => italianName,
    AppLanguage.en => englishName,
  };

  /// `true` se [name] è il nome di questa categoria in una delle lingue.
  bool matches(String name) {
    final n = name.trim().toLowerCase();
    return AppLanguage.values.any((l) => nameIn(l).toLowerCase() == n);
  }
}

/// Conto predefinito, con il nome in ogni lingua dell'app.
class DefaultAccount {
  const DefaultAccount(
    this.italianName,
    this.englishName,
    this.iconKey,
    this.color,
  );

  final String italianName;
  final String englishName;
  final String iconKey;
  final int color;

  /// Nome nella lingua dell'app.
  String get name => nameIn(appLanguage);

  String nameIn(AppLanguage language) => switch (language) {
    AppLanguage.it => italianName,
    AppLanguage.en => englishName,
  };

  /// `true` se [name] è il nome di questo conto in una delle lingue.
  bool matches(String name) {
    final n = name.trim().toLowerCase();
    return AppLanguage.values.any((l) => nameIn(l).toLowerCase() == n);
  }
}

/// Conto creato al primo avvio (e in migrazione, per i movimenti esistenti).
const kDefaultAccount = DefaultAccount(
  'Conto principale',
  'Main account',
  'bank',
  0xFF6366F1,
);

/// Conto creato attivando i buoni pasto nelle impostazioni.
const kMealVoucherAccount = DefaultAccount(
  'Buoni pasto',
  'Meal vouchers',
  'ticket',
  0xFFF97316,
);

/// Conti creati dai dati di esempio.
const kCashAccount = DefaultAccount('Contanti', 'Cash', 'cash', 0xFF22C55E);
const kSavingsAccount = DefaultAccount(
  'Risparmi',
  'Savings',
  'savings',
  0xFFF59E0B,
);

/// Tutti i conti con un nome predefinito, tradotti quando cambia la lingua.
const kDefaultAccounts = [
  kDefaultAccount,
  kMealVoucherAccount,
  kCashAccount,
  kSavingsAccount,
];

/// Categoria di entrata per i buoni ricevuti (creata quando serve).
const kMealVoucherCategory = DefaultCategory(
  'Buoni pasto',
  'Meal vouchers',
  TxType.income,
  'ticket',
  0xFFF97316,
);

const kGroceriesCategory = DefaultCategory(
  'Spesa',
  'Groceries',
  TxType.expense,
  'cart',
  0xFF22C55E,
);
const kRestaurantsCategory = DefaultCategory(
  'Ristoranti e bar',
  'Restaurants & bars',
  TxType.expense,
  'restaurant',
  0xFFF97316,
);
const kTransportCategory = DefaultCategory(
  'Trasporti',
  'Transport',
  TxType.expense,
  'car',
  0xFF0EA5E9,
);
const kOtherExpensesCategory = DefaultCategory(
  'Altre spese',
  'Other expenses',
  TxType.expense,
  'other',
  0xFF64748B,
);
const kSalaryCategory = DefaultCategory(
  'Stipendio',
  'Salary',
  TxType.income,
  'work',
  0xFF10B981,
);

/// Categorie create al primo avvio. L'utente può modificarle o eliminarle.
const kDefaultCategories = <DefaultCategory>[
  // Uscite
  kGroceriesCategory,
  kRestaurantsCategory,
  DefaultCategory('Casa', 'Home', TxType.expense, 'home', 0xFF6366F1),
  DefaultCategory('Bollette', 'Bills', TxType.expense, 'bolt', 0xFFF59E0B),
  kTransportCategory,
  DefaultCategory('Salute', 'Health', TxType.expense, 'health', 0xFFEF4444),
  DefaultCategory(
    'Svago',
    'Leisure',
    TxType.expense,
    'movie',
    0xFFA855F7,
  ),
  DefaultCategory(
    'Shopping',
    'Shopping',
    TxType.expense,
    'shopping',
    0xFFEC4899,
  ),
  DefaultCategory(
    'Abbonamenti',
    'Subscriptions',
    TxType.expense,
    'subscriptions',
    0xFF8B5CF6,
  ),
  DefaultCategory('Viaggi', 'Travel', TxType.expense, 'flight', 0xFF14B8A6),
  DefaultCategory(
    'Istruzione',
    'Education',
    TxType.expense,
    'school',
    0xFF3B82F6,
  ),
  DefaultCategory('Regali', 'Gifts', TxType.expense, 'gift', 0xFFD946EF),
  kOtherExpensesCategory,
  // Entrate
  kSalaryCategory,
  DefaultCategory(
    'Freelance',
    'Freelance',
    TxType.income,
    'laptop',
    0xFF06B6D4,
  ),
  DefaultCategory(
    'Investimenti',
    'Investments',
    TxType.income,
    'trending',
    0xFF84CC16,
  ),
  DefaultCategory('Rimborsi', 'Refunds', TxType.income, 'refund', 0xFF0EA5E9),
  DefaultCategory(
    'Regali ricevuti',
    'Gifts received',
    TxType.income,
    'redeem',
    0xFFEC4899,
  ),
  DefaultCategory(
    'Altre entrate',
    'Other income',
    TxType.income,
    'payments',
    0xFF64748B,
  ),
];

/// La categoria predefinita col nome italiano [italianName] (che fa da
/// identificativo nel codice).
DefaultCategory defaultCategory(String italianName) =>
    kDefaultCategories.firstWhere((c) => c.italianName == italianName);
