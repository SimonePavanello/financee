import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/models.dart';

/// Filtro con cui aprire la pagina Movimenti, preparato dall'assistente
/// ("mostrami i movimenti"): categorie, intervallo di date, conto, tipo e
/// testo da cercare. Tutti i campi sono facoltativi.
class MovementsFilter {
  const MovementsFilter({
    this.categories = const [],
    this.from,
    this.to,
    this.account,
    this.type,
    this.query,
  });

  final List<CategoryEntity> categories;

  /// Primo giorno incluso.
  final DateTime? from;

  /// Ultimo giorno incluso.
  final DateTime? to;

  final AccountEntity? account;

  /// `null` = entrate e uscite.
  final TxType? type;

  /// Testo da cercare (descrizione, categoria, conto, debito).
  final String? query;

  /// Inizio dell'intervallo da leggere (incluso).
  DateTime get start => from ?? DateTime(1970);

  /// Fine dell'intervallo da leggere (esclusa).
  DateTime get end {
    final last = to;
    return last == null
        ? DateTime(2200)
        : DateTime(last.year, last.month, last.day + 1);
  }

  /// `true` se [m] è di una delle categorie del filtro (sempre, se il filtro
  /// non ne indica). I trasferimenti non hanno categoria: con un filtro per
  /// categoria restano fuori.
  bool matchesCategory(Movement m) {
    if (categories.isEmpty) return true;
    return m is TransactionWithCategory &&
        categories.any((c) => c.id == m.category.id);
  }

  /// `true` se [m] rispetta tutto il filtro.
  bool matches(Movement m) {
    if (m.date.isBefore(start) || !m.date.isBefore(end)) return false;
    if (!matchesCategory(m)) return false;
    final q = query?.trim().toLowerCase() ?? '';
    switch (m) {
      case TransactionWithCategory t:
        if (type != null && t.tx.type != type) return false;
        if (account != null && !t.involves(account!.id)) return false;
        return q.isEmpty ||
            t.tx.note.toLowerCase().contains(q) ||
            t.category.name.toLowerCase().contains(q) ||
            t.accountLabel.toLowerCase().contains(q) ||
            (t.debt?.name.toLowerCase().contains(q) ?? false);
      case TransferWithAccounts t:
        if (type != null) return false;
        if (account != null && !t.involves(account!.id)) return false;
        return q.isEmpty ||
            'trasferimento'.contains(q) ||
            t.transfer.note.toLowerCase().contains(q) ||
            t.from.name.toLowerCase().contains(q) ||
            t.to.name.toLowerCase().contains(q);
    }
  }

  /// "Ristoranti e bar", "Spesa, Ristoranti e bar", "Tutte le uscite"…
  String get categoryLabel {
    if (categories.isEmpty) {
      return switch (type) {
        TxType.expense => 'Tutte le uscite',
        TxType.income => 'Tutte le entrate',
        null => 'Tutti i movimenti',
      };
    }
    final names = [for (final c in categories) c.name];
    if (names.length <= 3) return names.join(', ');
    return '${names.take(2).join(', ')} e altre ${names.length - 2}';
  }

  /// "Novembre 2026", "Anno 2026", "01/11/2026 – 15/11/2026"…
  String get periodLabel {
    final f = from;
    final t = to;
    if (f == null && t == null) return 'Tutto il periodo';
    if (f == null) return 'Fino al ${formatDate(t!)}';
    if (t == null) return 'Dal ${formatDate(f)}';
    final lastOfMonth = DateTime(f.year, f.month + 1, 0);
    if (f.day == 1 && t == lastOfMonth) return formatMonthYear(f);
    if (f == DateTime(f.year) && t == DateTime(f.year, 12, 31)) {
      return 'Anno ${f.year}';
    }
    if (f == t) return formatDate(f);
    return '${formatDate(f)} – ${formatDate(t)}';
  }

  /// Descrizione completa, per il pulsante e l'intestazione.
  String get label => [
    categoryLabel,
    periodLabel,
    if (account != null) account!.name,
    if (query?.trim().isNotEmpty ?? false) '"${query!.trim()}"',
  ].join(' · ');
}
