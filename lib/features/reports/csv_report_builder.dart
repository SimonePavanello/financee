import 'package:intl/intl.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/period.dart';
import '../../data/models.dart';
import '../../domain/analytics.dart';
import '../../l10n/l10n.dart';

/// Costruisce CSV "parlanti", pensati per essere aperti in Excel/Numbers/
/// Google Sheets con le impostazioni della lingua dell'app:
/// - in italiano separatore `;` (la virgola è il separatore decimale), in
///   inglese `,` con il punto decimale;
/// - importi senza separatore delle migliaia (`1240,50`), così restano numeri;
/// - date `gg/mm/aaaa`;
/// - righe CRLF. Il BOM UTF-8 viene aggiunto al salvataggio del file.
class CsvReportBuilder {
  CsvReportBuilder({DateTime? generatedAt})
      : generatedAt = generatedAt ?? DateTime.now();

  final DateTime generatedAt;

  static String get separator => appLanguage == AppLanguage.it ? ';' : ',';
  static const _eol = '\r\n';

  final _amount = NumberFormat('0.00', appLanguage.intlLocale);

  /// Report completo: intestazione, riepilogo, conti, categorie, andamento
  /// mensile, trasferimenti e dettaglio dei movimenti con saldo progressivo.
  String buildFullReport(ReportData data) {
    final s = data.summary;
    final rows = <List<Object?>>[];
    final ascending = data.transactions.reversed.toList();
    final transfersAsc = data.transfers.reversed.toList();
    final transfersTotal =
        data.transfers.fold<int>(0, (sum, t) => sum + t.amountCents);

    // Intestazione
    rows
      ..add([l10n.csvTitle])
      ..add([l10n.csvPeriod, data.period.label])
      ..add([l10n.csvFrom, formatDate(data.period.start), l10n.csvTo, formatDate(data.period.lastDay)])
      ..add([l10n.csvGeneratedOn, DateFormat('dd/MM/yyyy HH:mm').format(generatedAt)])
      ..add([]);

    // Riepilogo
    rows
      ..add([l10n.csvSummary])
      ..add([l10n.csvItem, l10n.csvValue, l10n.csvExplanation])
      ..add([
        l10n.csvTotalIncome(currencySymbol),
        _money(s.incomeCents),
        plural(s.incomeCount, l10n.incomeOne, l10n.incomeMany),
      ])
      ..add([
        l10n.csvTotalExpenses(currencySymbol),
        _money(s.expenseCents),
        plural(s.expenseCount, l10n.expenseOne, l10n.expenseMany),
      ])
      ..add([
        l10n.csvPeriodBalance(currencySymbol),
        _money(s.balanceCents),
        s.balanceCents >= 0
            ? l10n.csvYouSaved(formatMoney(s.balanceCents))
            : l10n.csvYouOverspent(formatMoney(-s.balanceCents)),
      ])
      ..add([
        l10n.savingsRateLabel,
        s.savingsRate == null ? l10n.notAvailable : formatPercent(s.savingsRate!),
        s.savingsRate == null
            ? l10n.csvNoIncomeInPeriod
            : l10n.csvShareNotSpent,
      ])
      ..add([
        l10n.csvDailyAverage(currencySymbol),
        _money(data.dailyAverageExpense),
        l10n.csvExpensesDividedBy(plural(data.averageDays, l10n.dayOne, l10n.dayMany)),
      ]);
    final biggest = s.biggestExpense;
    if (biggest != null) {
      rows.add([
        l10n.csvBiggestExpense(currencySymbol),
        _money(biggest.tx.amountCents),
        l10n.csvBiggestDetail(biggest.title, biggest.category.name, biggest.accountLabel, formatDate(biggest.tx.date)),
      ]);
    }
    final top = s.expenseByCategory.firstOrNull;
    if (top != null) {
      rows.add([
        l10n.csvTopCategory,
        top.category.name,
        l10n.csvTopShare(formatPercent(top.share), formatMoney(top.totalCents)),
      ]);
    }
    if (data.transfers.isNotEmpty) {
      rows.add([
        l10n.csvTransfersBetween(currencySymbol),
        _money(transfersTotal),
        l10n.csvTransfersExplanation(plural(data.transfers.length, l10n.transferOne, l10n.transferMany)),
      ]);
    }
    rows.add([]);

    // Conti
    if (data.accounts.isNotEmpty) {
      rows
        ..add([l10n.csvAccounts])
        ..add([
          l10n.account,
          l10n.csvStartBalance(currencySymbol),
          l10n.csvIncome(currencySymbol),
          l10n.csvExpenses(currencySymbol),
          l10n.csvNetTransfers(currencySymbol),
          l10n.csvEndBalance(currencySymbol),
          l10n.csvChange(currencySymbol),
        ]);
      for (final a in data.accounts) {
        rows.add([
          _text(a.account.name),
          _money(a.startCents),
          _money(a.incomeCents),
          _money(a.expenseCents),
          _money(a.transferNetCents),
          _money(a.endCents),
          _money(a.changeCents),
        ]);
      }
      int sum(int Function(AccountPeriodSummary a) f) =>
          data.accounts.fold(0, (s, a) => s + f(a));
      rows
        ..add([
          l10n.csvTotalNetWorth,
          _money(sum((a) => a.startCents)),
          _money(sum((a) => a.incomeCents)),
          _money(sum((a) => a.expenseCents)),
          _money(sum((a) => a.transferNetCents)),
          _money(sum((a) => a.endCents)),
          _money(sum((a) => a.changeCents)),
        ])
        ..add([]);
    }

    // Categorie
    _addCategorySection(rows, l10n.csvExpensesByCategory, s.expenseByCategory,
        s.expenseCents, l10n.expensesWordCsv);
    _addCategorySection(rows, l10n.csvIncomeByCategory, s.incomeByCategory,
        s.incomeCents, l10n.incomeWord);

    // Etichette
    if (data.tags.isNotEmpty) {
      rows
        ..add([l10n.csvByTag])
        ..add([
          l10n.csvTag,
          l10n.csvExpenses(currencySymbol),
          l10n.csvIncome(currencySymbol),
          l10n.csvTransactionCount,
          l10n.csvMainCategories,
        ]);
      for (final t in data.tags) {
        rows.add([
          _text(t.tag.name),
          _money(t.expenseCents),
          _money(t.incomeCents),
          t.count,
          _text(
            t.expenseByCategory
                .take(3)
                .map((c) => '${c.category.name} ${formatPercent(c.share)}')
                .join(', '),
          ),
        ]);
      }
      rows
        ..add([l10n.multiTagCountsInEach])
        ..add([]);
    }

    // Andamento mensile
    if (data.months.length > 1) {
      rows
        ..add([l10n.csvMonthlyTrend])
        ..add([
          l10n.month,
          l10n.csvIncome(currencySymbol),
          l10n.csvExpenses(currencySymbol),
          l10n.csvMonthBalance(currencySymbol),
          l10n.csvCumulativeBalance(currencySymbol),
        ]);
      var cumulative = 0;
      for (final m in data.months) {
        cumulative += m.balanceCents;
        rows.add([
          formatMonthYear(m.month),
          _money(m.incomeCents),
          _money(m.expenseCents),
          _money(m.balanceCents),
          _money(cumulative),
        ]);
      }
      rows.add([]);
    }

    // Trasferimenti
    if (transfersAsc.isNotEmpty) {
      rows
        ..add([l10n.csvTransfersSection])
        ..add([l10n.date, l10n.csvDay, l10n.from, l10n.csvToAccount, l10n.description, l10n.csvAmount(currencySymbol)]);
      for (final t in transfersAsc) {
        rows.add([
          formatDate(t.date),
          formatWeekday(t.date),
          _text(t.from.name),
          _text(t.to.name),
          _text(t.transfer.note),
          _money(t.amountCents),
        ]);
      }
      rows
        ..add([l10n.csvTotal, '', '', '', '', _money(transfersTotal)])
        ..add([]);
    }

    // Dettaglio movimenti
    rows
      ..add([l10n.csvTransactionDetail])
      ..add([
        l10n.date,
        l10n.csvDay,
        l10n.csvType,
        l10n.category,
        l10n.account,
        l10n.description,
        l10n.csvIncomeOne(currencySymbol),
        l10n.csvExpenseOne(currencySymbol),
        l10n.csvRunningBalance(currencySymbol),
        l10n.tags,
      ]);
    if (ascending.isEmpty) {
      rows.add([l10n.csvNoTransactionsInPeriod]);
    }
    var running = 0;
    for (final t in ascending) {
      running += t.signedCents;
      rows.add([
        formatDate(t.tx.date),
        formatWeekday(t.tx.date),
        t.isIncome ? l10n.income : l10n.expense,
        _text(t.category.name),
        _text(_accountWithShares(t)),
        _text(t.tx.note),
        t.isIncome ? _money(t.tx.amountCents) : '',
        t.isIncome ? '' : _money(t.tx.amountCents),
        _money(running),
        _tags(t),
      ]);
    }
    if (ascending.isNotEmpty) {
      rows.add([
        l10n.csvTotal,
        '',
        '',
        '',
        '',
        '',
        _money(s.incomeCents),
        _money(s.expenseCents),
        _money(s.balanceCents),
      ]);
    }

    return _encode(rows);
  }

  /// Tabella semplice, una riga per movimento: ideale per filtri e tabelle
  /// pivot. L'importo ha il segno (negativo = uscita). Ogni trasferimento
  /// diventa due righe (uscita dal conto di origine, entrata in quello di
  /// destinazione) e così una spesa pagata in parte con i buoni pasto (una
  /// riga per conto con la sua parte): i totali per conto e per categoria
  /// tornano.
  String buildTransactionsTable(ReportData data) {
    final rows = <List<Object?>>[
      [
        l10n.date,
        l10n.csvType,
        l10n.category,
        l10n.account,
        l10n.description,
        l10n.csvAmount(currencySymbol),
        l10n.tags,
      ],
    ];
    final movements = mergeMovements(data.transactions, data.transfers).reversed;
    for (final m in movements) {
      switch (m) {
        case TransactionWithCategory t:
          for (final account in [t.account, ?t.voucherAccount]) {
            final cents = t.signedCentsFor(account.id);
            if (cents == 0 && account != t.account) continue;
            rows.add([
              formatDate(t.tx.date),
              t.isIncome ? l10n.income : l10n.expense,
              _text(t.category.name),
              _text(account.name),
              _text(t.tx.note),
              _money(cents),
              _tags(t),
            ]);
          }
        case TransferWithAccounts t:
          final note = t.transfer.note.trim().isEmpty
              ? '${t.from.name} → ${t.to.name}'
              : t.transfer.note;
          rows
            ..add([
              formatDate(t.date),
              l10n.csvTransferOut,
              l10n.transfer,
              _text(t.from.name),
              _text(note),
              _money(-t.amountCents),
            ])
            ..add([
              formatDate(t.date),
              l10n.csvTransferIn,
              l10n.transfer,
              _text(t.to.name),
              _text(note),
              _money(t.amountCents),
            ]);
      }
    }
    return _encode(rows);
  }

  void _addCategorySection(
    List<List<Object?>> rows,
    String title,
    List<CategoryTotal> totals,
    int total,
    String noun,
  ) {
    rows
      ..add([title])
      ..add([
        l10n.category,
        l10n.csvTotalSymbol(currencySymbol),
        l10n.csvShareOf(noun),
        l10n.csvTransactionCount,
        l10n.csvAverageAmount(currencySymbol),
      ]);
    if (totals.isEmpty) {
      rows.add([l10n.noTransactions]);
    }
    for (final t in totals) {
      rows.add([
        _text(t.category.name),
        _money(t.totalCents),
        formatPercent(t.share),
        t.count,
        _money(t.averageCents),
      ]);
    }
    if (totals.isNotEmpty) {
      rows.add([
        l10n.csvTotal,
        _money(total),
        '100%',
        totals.fold<int>(0, (s, t) => s + t.count),
        '',
      ]);
    }
    rows.add([]);
  }

  String _money(int cents) => _amount.format(cents / 100);

  /// Etichette del movimento in una cella: "Vacanza, Lavoro".
  String _tags(TransactionWithCategory t) =>
      _text(t.tags.map((tag) => tag.name).join(', '));

  /// "Conto principale" oppure, per una spesa pagata in parte con i buoni,
  /// "Conto principale 40,00 € + Buoni pasto 140,00 €".
  String _accountWithShares(TransactionWithCategory t) => t.usesVouchers
      ? '${t.account.name} ${_money(t.accountCents)} $currencySymbol + '
          '${t.voucherAccount!.name} ${_money(t.voucherCents)} $currencySymbol'
      : t.account.name;

  /// Evita che testi liberi vengano interpretati come formule dal foglio
  /// di calcolo (CSV injection).
  String _text(String value) {
    final v = value.trim();
    if (v.isNotEmpty && '=+-@\t\r'.contains(v[0])) return "'$v";
    return v;
  }

  String _encode(List<List<Object?>> rows) {
    final buffer = StringBuffer();
    for (final row in rows) {
      buffer
        ..write(row.map(_escape).join(separator))
        ..write(_eol);
    }
    return buffer.toString();
  }

  static String _escape(Object? value) {
    final s = value?.toString() ?? '';
    final needsQuotes = s.contains(separator) ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r');
    return needsQuotes ? '"${s.replaceAll('"', '""')}"' : s;
  }
}

/// Nome file suggerito, es. `report_finanze_2026-11.csv`.
String reportFileName(Period period, {required bool full}) =>
    '${full ? l10n.reportFileName : l10n.transactionsFileName}_${period.fileSlug}.csv';
