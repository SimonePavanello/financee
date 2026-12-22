import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';

/// Filtro con cui aprire la pagina Movimenti, preparato dall'assistente
/// ("mostrami i movimenti") o dalle etichette: categorie, intervallo di date,
/// conto, tipo, etichetta e testo da cercare. Tutti i campi sono facoltativi.
class MovementsFilter {
  const MovementsFilter({
    this.categories = const [],
    this.from,
    this.to,
    this.account,
    this.type,
    this.query,
    this.tag,
  });

  final List<CategoryEntity> categories;

  /// Primo giorno incluso.
  final DateTime? from;

  /// Ultimo giorno incluso.
  final DateTime? to;

  final AccountEntity? account;

  /// `null` = entrate e uscite.
  final TxType? type;

  /// Testo da cercare (descrizione, categoria, conto, debito, etichette).
  final String? query;

  /// Solo i movimenti con questa etichetta.
  final TagEntity? tag;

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

  /// `true` se [m] ha l'etichetta del filtro (sempre, se il filtro non ne
  /// indica). I trasferimenti non hanno etichette.
  bool matchesTag(Movement m) =>
      tag == null || (m is TransactionWithCategory && m.hasTag(tag!.id));

  /// `true` se [m] rispetta tutto il filtro.
  bool matches(Movement m) {
    if (m.date.isBefore(start) || !m.date.isBefore(end)) return false;
    if (!matchesCategory(m)) return false;
    if (!matchesTag(m)) return false;
    final q = query?.trim().toLowerCase() ?? '';
    switch (m) {
      case TransactionWithCategory t:
        if (type != null && t.tx.type != type) return false;
        if (account != null && !t.involves(account!.id)) return false;
        return q.isEmpty || matchesText(t, q);
      case TransferWithAccounts t:
        if (type != null) return false;
        if (account != null && !t.involves(account!.id)) return false;
        return q.isEmpty ||
            'trasferimento'.contains(q) ||
          'transfer'.contains(q) ||
            t.transfer.note.toLowerCase().contains(q) ||
            t.from.name.toLowerCase().contains(q) ||
            t.to.name.toLowerCase().contains(q);
    }
  }

  /// `true` se [q] (in minuscolo) compare in descrizione, categoria, conto,
  /// debito o etichette del movimento.
  static bool matchesText(TransactionWithCategory t, String q) =>
      t.tx.note.toLowerCase().contains(q) ||
      t.category.name.toLowerCase().contains(q) ||
      t.accountLabel.toLowerCase().contains(q) ||
      (t.debt?.name.toLowerCase().contains(q) ?? false) ||
      t.tags.any((tag) => tag.name.toLowerCase().contains(q));

  /// "Ristoranti e bar", "Spesa, Ristoranti e bar", "Tutte le uscite"…
  /// Con un'etichetta e nessuna categoria, il nome dell'etichetta.
  String get categoryLabel {
    if (categories.isEmpty && tag != null && type == null) return tag!.name;
    if (categories.isEmpty) {
      return switch (type) {
        TxType.expense => l10n.allExpenses,
        TxType.income => l10n.allIncome,
        null => l10n.allTransactions,
      };
    }
    final names = [for (final c in categories) c.name];
    if (names.length <= 3) return names.join(', ');
    return l10n.tagsAndOthers(names.take(2).join(', '), names.length - 2);
  }

  /// "Novembre 2026", "Anno 2026", "01/11/2026 – 15/11/2026"…
  String get periodLabel {
    final f = from;
    final t = to;
    if (f == null && t == null) return l10n.wholePeriod;
    if (f == null) return l10n.untilDate(formatDate(t!));
    if (t == null) return l10n.fromDate(formatDate(f));
    final lastOfMonth = DateTime(f.year, f.month + 1, 0);
    if (f.day == 1 && t == lastOfMonth) return formatMonthYear(f);
    if (f == DateTime(f.year) && t == DateTime(f.year, 12, 31)) {
      return l10n.yearLabel(f.year);
    }
    if (f == t) return formatDate(f);
    return '${formatDate(f)} – ${formatDate(t)}';
  }

  /// Descrizione completa, per il pulsante e l'intestazione.
  String get label => [
    categoryLabel,
    if (tag != null && (categories.isNotEmpty || type != null)) tag!.name,
    periodLabel,
    if (account != null) account!.name,
    if (query?.trim().isNotEmpty ?? false) '"${query!.trim()}"',
  ].join(' · ');
}
