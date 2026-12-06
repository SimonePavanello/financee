import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import 'debts.dart';
import 'savings_goals.dart';

/// Fotografia dei dati dell'utente da dare all'assistente: un riepilogo
/// compatto per il prompt di sistema e gli strumenti (function calling) con
/// cui il modello interroga i movimenti invece di fare i conti a mano.
///
/// Tutto è calcolato qui, in Dart: il modello riceve totali già sommati,
/// così non sbaglia le addizioni.
class FinanceSnapshot {
  FinanceSnapshot({
    required this.today,
    required List<TransactionWithCategory> transactions,
    this.transfers = const [],
    this.accounts = const [],
    this.balances = const {},
    this.goals = const [],
    this.debts = const [],
  }) : transactions = [...transactions]
         ..sort((a, b) => b.tx.date.compareTo(a.tx.date));

  final DateTime today;

  /// Tutti i movimenti, dal più recente.
  final List<TransactionWithCategory> transactions;
  final List<TransferWithAccounts> transfers;
  final List<AccountEntity> accounts;

  /// Saldo attuale di ogni conto (id -> centesimi).
  final Map<int, int> balances;
  final List<GoalSummary> goals;
  final List<DebtSummary> debts;

  /// Mesi di storico riassunti nel prompt di sistema.
  static const summaryMonths = 12;

  /// Massimo di righe restituite da [searchTransactions].
  static const maxSearchResults = 200;

  // ---------------------------------------------------------------------------
  // Prompt di sistema
  // ---------------------------------------------------------------------------

  String systemPrompt() {
    final b = StringBuffer()
      ..writeln(
        'Sei l\'assistente finanziario di Financee, un\'app di finanze '
        'personali. Rispondi sempre in italiano, in modo chiaro e conciso, '
        'usando il Markdown leggero (elenchi, grassetto) quando aiuta.',
      )
      ..writeln()
      ..writeln('Regole:')
      ..writeln(
        '- Basati solo sui dati dell\'utente qui sotto e su quelli che '
        'ottieni con gli strumenti. Non inventare movimenti o importi.',
      )
      ..writeln(
        '- Per totali, confronti e classifiche usa gli strumenti '
        '(get_totals, search_transactions): restituiscono somme già '
        'calcolate. Non sommare a mano lunghe liste.',
      )
      ..writeln(
        '- Gli importi sono in euro. Scrivili all\'italiana: 1.234,56 €.',
      )
      ..writeln('- I trasferimenti tra conti non sono né entrate né spese.')
      ..writeln(
        '- Puoi dare consigli pratici di budget e risparmio basati sui dati, '
        'ma non consulenza su investimenti specifici: non sei un consulente '
        'finanziario abilitato e, se serve, ricordalo in una riga.',
      )
      ..writeln(
        '- Se i dati non bastano per rispondere, dillo e suggerisci cosa '
        'registrare.',
      )
      ..writeln()
      ..writeln('Oggi è ${_iso(today)} (${formatWeekday(today)}).');

    if (transactions.isEmpty) {
      b.writeln('L\'utente non ha ancora registrato movimenti.');
    } else {
      b.writeln(
        'Movimenti registrati: ${transactions.length}, dal '
        '${_iso(transactions.last.tx.date)} al '
        '${_iso(transactions.first.tx.date)}.',
      );
    }

    if (accounts.isNotEmpty) {
      b
        ..writeln()
        ..writeln('Conti (saldo attuale):');
      for (final a in accounts) {
        final kind = a.kind == AccountKind.mealVoucher ? ' [buoni pasto]' : '';
        b.writeln('- ${a.name}$kind: ${formatMoney(balances[a.id] ?? 0)}');
      }
      final total = accounts.fold<int>(0, (s, a) => s + (balances[a.id] ?? 0));
      b.writeln('Patrimonio totale: ${formatMoney(total)}');
    }

    final categoryNames = {
      for (final t in transactions)
        t.category.name: t.isIncome ? 'entrata' : 'spesa',
    };
    if (categoryNames.isNotEmpty) {
      b
        ..writeln()
        ..writeln(
          'Categorie usate: '
          '${categoryNames.entries.map((e) => '${e.key} (${e.value})').join(', ')}.',
        );
    }

    final from = DateTime(today.year, today.month - (summaryMonths - 1));
    final months = monthlyTotals(from, DateTime(today.year, today.month + 1));
    if (months.any((m) => m.count > 0)) {
      b
        ..writeln()
        ..writeln('Ultimi $summaryMonths mesi (entrate / spese / saldo):');
      for (final m in months) {
        b.writeln(
          '- ${_month(m.month)}: ${formatMoney(m.incomeCents)} / '
          '${formatMoney(m.expenseCents)} / '
          '${formatMoney(m.incomeCents - m.expenseCents)}'
          '${m.month.year == today.year && m.month.month == today.month ? ' (mese in corso)' : ''}',
        );
      }
    }

    if (goals.isNotEmpty) {
      b
        ..writeln()
        ..writeln('Obiettivi di risparmio:');
      for (final g in goals) {
        final deadline = g.deadline == null
            ? ''
            : ', entro ${_iso(g.deadline!)}';
        final pace = g.monthlySavingCents == null
            ? ''
            : ', ritmo attuale ${formatMoney(g.monthlySavingCents!)}/mese';
        b.writeln(
          '- ${g.goal.name} (conto ${g.account.name}): '
          '${formatMoney(g.balanceCents)} di ${formatMoney(g.targetCents)}'
          '$deadline$pace',
        );
      }
    }

    final openDebts = debts.where((d) => !d.isPaidOff).toList();
    if (openDebts.isNotEmpty) {
      b
        ..writeln()
        ..writeln('Debiti da restituire:');
      for (final d in openDebts) {
        final rate = d.isInstallments
            ? ', rata ${formatMoney(d.installmentCents)}, '
                  '${d.remainingInstallments} rate rimaste'
            : '';
        b.writeln(
          '- ${d.debt.name}: restano ${formatMoney(d.remainingCents)} '
          'di ${formatMoney(d.amountCents)}$rate',
        );
      }
    }

    return b.toString();
  }

  // ---------------------------------------------------------------------------
  // Strumenti
  // ---------------------------------------------------------------------------

  /// Definizioni degli strumenti nel formato di OpenAI (Chat Completions).
  static final List<Map<String, Object?>> toolDefinitions = [
    {
      'type': 'function',
      'function': {
        'name': 'get_totals',
        'description':
            'Somme di entrate e/o spese in un intervallo di date, '
            'raggruppate per mese, per categoria, per conto o per '
            'categoria e mese. Usalo per domande come "in cosa ho speso di '
            'più", "quale mese ho speso di più", "quanto ho speso in '
            'ristoranti quest\'anno".',
        'parameters': {
          'type': 'object',
          'properties': {
            'from': {
              'type': 'string',
              'description': 'Primo giorno incluso, formato YYYY-MM-DD.',
            },
            'to': {
              'type': 'string',
              'description': 'Ultimo giorno incluso, formato YYYY-MM-DD.',
            },
            'group_by': {
              'type': 'string',
              'enum': ['month', 'category', 'account', 'category_month'],
            },
            'type': {
              'type': 'string',
              'enum': ['expense', 'income', 'all'],
              'description': 'Quali movimenti sommare. Predefinito: expense.',
            },
            'category': {
              'type': 'string',
              'description': 'Facoltativo: limita a una categoria (nome).',
            },
          },
          'required': ['from', 'to', 'group_by'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'search_transactions',
        'description':
            'Elenca i singoli movimenti che rispettano i filtri, con totale '
            'e numero dei risultati. Usalo per trovare spese specifiche '
            '(es. "abbonamenti", "Amazon"), le spese più grandi o i '
            'movimenti di un giorno.',
        'parameters': {
          'type': 'object',
          'properties': {
            'from': {'type': 'string', 'description': 'YYYY-MM-DD, incluso.'},
            'to': {'type': 'string', 'description': 'YYYY-MM-DD, incluso.'},
            'query': {
              'type': 'string',
              'description':
                  'Testo da cercare nella descrizione, nella categoria o '
                  'nel conto (senza distinzione di maiuscole).',
            },
            'category': {'type': 'string', 'description': 'Nome categoria.'},
            'account': {'type': 'string', 'description': 'Nome conto.'},
            'type': {
              'type': 'string',
              'enum': ['expense', 'income', 'all'],
            },
            'min_amount': {
              'type': 'number',
              'description': 'Importo minimo in euro.',
            },
            'max_amount': {
              'type': 'number',
              'description': 'Importo massimo in euro.',
            },
            'sort': {
              'type': 'string',
              'enum': ['date', 'amount'],
              'description':
                  'date = più recenti prima, amount = più grandi '
                  'prima. Predefinito: date.',
            },
            'limit': {
              'type': 'integer',
              'description':
                  'Quanti movimenti restituire (max 200). '
                  'Predefinito 30.',
            },
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'find_recurring_expenses',
        'description':
            'Trova le spese che si ripetono (abbonamenti, bollette, rate): '
            'stessa descrizione e importo simile in almeno 3 mesi diversi '
            'negli ultimi 12 mesi.',
        'parameters': {'type': 'object', 'properties': {}},
      },
    },
  ];

  /// Gli stessi strumenti nel formato della Responses API, raccolti in un
  /// namespace come richiesto dal flusso con il piano ChatGPT.
  static List<Map<String, Object?>> get responsesTools => [
    {
      'type': 'namespace',
      'name': 'financee',
      'description':
          'Strumenti per leggere i movimenti dell\'utente in Financee.',
      'tools': [
        for (final t in toolDefinitions)
          {'type': 'function', ...(t['function']! as Map<String, Object?>)},
      ],
    },
  ];

  /// Esegue uno strumento chiesto dal modello. Gli errori diventano un
  /// oggetto `{error: ...}` che il modello può leggere e correggere.
  Map<String, Object?> runTool(String name, Map<String, Object?> args) {
    try {
      // Con i namespace il nome può arrivare come "financee.get_totals".
      final tool = name.split(RegExp(r'[.:/]|__')).last;
      return switch (tool) {
        'get_totals' => _getTotals(args),
        'search_transactions' => _search(args),
        'find_recurring_expenses' => _recurring(),
        _ => {'error': 'Strumento sconosciuto: $name'},
      };
    } on FormatException catch (e) {
      return {'error': e.message};
    }
  }

  Map<String, Object?> _getTotals(Map<String, Object?> args) {
    final from = _parseDay(args['from'], 'from');
    final to = _parseDay(args['to'], 'to');
    final type = _parseType(args['type'], fallback: TxType.expense);
    final category = _str(args['category']);
    final groupBy = _str(args['group_by']) ?? 'category';

    final rows = _filter(from: from, to: to, type: type, category: category);

    String keyOf(TransactionWithCategory t) => switch (groupBy) {
      'month' => _month(t.tx.date),
      'account' => t.account.name,
      'category_month' => '${t.category.name} · ${_month(t.tx.date)}',
      _ => t.category.name,
    };

    final groups = <String, _Acc>{};
    for (final t in rows) {
      groups.putIfAbsent(keyOf(t), _Acc.new).add(t);
    }
    final entries = groups.entries.toList();
    if (groupBy == 'month') {
      entries.sort((a, b) => a.key.compareTo(b.key));
    } else {
      entries.sort((a, b) => b.value.net.abs().compareTo(a.value.net.abs()));
    }

    final total = rows.fold(_Acc(), (acc, t) => acc..add(t));
    return {
      'from': _iso(from),
      'to': _iso(to),
      'type': type?.name ?? 'all',
      'group_by': groupBy,
      'groups': [
        for (final e in entries) {'key': e.key, ...e.value.toJson(type)},
      ],
      'total': total.toJson(type),
    };
  }

  Map<String, Object?> _search(Map<String, Object?> args) {
    final from = args['from'] == null ? null : _parseDay(args['from'], 'from');
    final to = args['to'] == null ? null : _parseDay(args['to'], 'to');
    final query = _str(args['query'])?.toLowerCase();
    final minCents = _euroToCents(args['min_amount']);
    final maxCents = _euroToCents(args['max_amount']);
    final limit = ((args['limit'] as num?)?.toInt() ?? 30).clamp(
      1,
      maxSearchResults,
    );

    final rows =
        _filter(
          from: from,
          to: to,
          type: _parseType(args['type']),
          category: _str(args['category']),
          account: _str(args['account']),
        ).where((t) {
          if (minCents != null && t.tx.amountCents < minCents) return false;
          if (maxCents != null && t.tx.amountCents > maxCents) return false;
          if (query == null) return true;
          return t.tx.note.toLowerCase().contains(query) ||
              t.category.name.toLowerCase().contains(query) ||
              t.account.name.toLowerCase().contains(query) ||
              (t.debt?.name.toLowerCase().contains(query) ?? false);
        }).toList();

    if (_str(args['sort']) == 'amount') {
      rows.sort((a, b) => b.tx.amountCents.compareTo(a.tx.amountCents));
    }

    final total = rows.fold(_Acc(), (acc, t) => acc..add(t));
    return {
      'count': rows.length,
      'total': total.toJson(null),
      'returned': rows.length < limit ? rows.length : limit,
      'transactions': [for (final t in rows.take(limit)) _txJson(t)],
    };
  }

  Map<String, Object?> _recurring() {
    final since = DateTime(today.year, today.month - 11);
    final byNote = <String, List<TransactionWithCategory>>{};
    for (final t in transactions) {
      if (t.isIncome || t.tx.date.isBefore(since)) continue;
      final note = t.tx.note.trim().toLowerCase();
      if (note.isEmpty) continue;
      byNote.putIfAbsent(note, () => []).add(t);
    }

    final result = <Map<String, Object?>>[];
    for (final list in byNote.values) {
      final months = {for (final t in list) _month(t.tx.date)};
      if (months.length < 3) continue;
      final amounts = list.map((t) => t.tx.amountCents).toList()..sort();
      final median = amounts[amounts.length ~/ 2];
      // Importo "simile": entro il 20% dalla mediana.
      final similar = amounts
          .where((a) => (a - median).abs() <= median / 5)
          .length;
      if (similar < list.length * 0.6) continue;
      final last = list.first;
      result.add({
        'description': last.tx.note.trim(),
        'category': last.category.name,
        'typical_amount': median / 100,
        'months': months.length,
        'last_date': _iso(last.tx.date),
        'yearly_estimate': median * 12 / 100,
      });
    }
    result.sort(
      (a, b) =>
          (b['typical_amount']! as num).compareTo(a['typical_amount']! as num),
    );
    return {'recurring': result};
  }

  // ---------------------------------------------------------------------------
  // Aggregazioni
  // ---------------------------------------------------------------------------

  /// Entrate e spese per ogni mese in [from, to).
  List<MonthTotals> monthlyTotals(DateTime from, DateTime to) {
    final result = <MonthTotals>[];
    for (
      var m = DateTime(from.year, from.month);
      m.isBefore(to);
      m = DateTime(m.year, m.month + 1)
    ) {
      result.add(MonthTotals(m));
    }
    for (final t in transactions) {
      final d = t.tx.date;
      if (d.isBefore(from) || !d.isBefore(to)) continue;
      final i = (d.year - from.year) * 12 + d.month - from.month;
      if (i < 0 || i >= result.length) continue;
      result[i].add(t);
    }
    return result;
  }

  List<TransactionWithCategory> _filter({
    DateTime? from,
    DateTime? to,
    TxType? type,
    String? category,
    String? account,
  }) {
    final cat = category?.toLowerCase();
    final acc = account?.toLowerCase();
    // [to] è l'ultimo giorno incluso.
    final end = to == null ? null : DateTime(to.year, to.month, to.day + 1);
    return transactions.where((t) {
      final d = t.tx.date;
      if (from != null && d.isBefore(from)) return false;
      if (end != null && !d.isBefore(end)) return false;
      if (type != null && t.tx.type != type) return false;
      if (cat != null && t.category.name.toLowerCase() != cat) return false;
      if (acc != null &&
          t.account.name.toLowerCase() != acc &&
          t.voucherAccount?.name.toLowerCase() != acc) {
        return false;
      }
      return true;
    }).toList();
  }

  Map<String, Object?> _txJson(TransactionWithCategory t) => {
    'date': _iso(t.tx.date),
    'type': t.tx.type.name,
    'amount': t.tx.amountCents / 100,
    'category': t.category.name,
    'account': t.accountLabel,
    if (t.tx.note.trim().isNotEmpty) 'description': t.tx.note.trim(),
    if (t.usesVouchers) 'paid_with_meal_vouchers': t.voucherCents / 100,
    if (t.debt != null) 'debt': t.debt!.name,
  };

  // ---------------------------------------------------------------------------
  // Parsing degli argomenti
  // ---------------------------------------------------------------------------

  static String? _str(Object? v) {
    if (v is! String) return null;
    final s = v.trim();
    return s.isEmpty ? null : s;
  }

  static DateTime _parseDay(Object? v, String name) {
    final s = _str(v);
    final d = s == null ? null : DateTime.tryParse(s);
    if (d == null) {
      throw FormatException('Parametro "$name" non valido: usa YYYY-MM-DD.');
    }
    return DateTime(d.year, d.month, d.day);
  }

  static TxType? _parseType(Object? v, {TxType? fallback}) => switch (_str(v)) {
    'expense' => TxType.expense,
    'income' => TxType.income,
    'all' => null,
    _ => fallback,
  };

  static int? _euroToCents(Object? v) => v is num ? (v * 100).round() : null;
}

/// Entrate e spese di un mese.
class MonthTotals {
  MonthTotals(this.month);

  final DateTime month;
  int incomeCents = 0;
  int expenseCents = 0;
  int count = 0;

  void add(TransactionWithCategory t) {
    count++;
    if (t.isIncome) {
      incomeCents += t.tx.amountCents;
    } else {
      expenseCents += t.tx.amountCents;
    }
  }
}

class _Acc {
  int income = 0;
  int expense = 0;
  int count = 0;

  int get net => income - expense;

  void add(TransactionWithCategory t) {
    count++;
    if (t.isIncome) {
      income += t.tx.amountCents;
    } else {
      expense += t.tx.amountCents;
    }
  }

  Map<String, Object?> toJson(TxType? type) => switch (type) {
    TxType.expense => {'amount': expense / 100, 'count': count},
    TxType.income => {'amount': income / 100, 'count': count},
    null => {
      'income': income / 100,
      'expense': expense / 100,
      'net': net / 100,
      'count': count,
    },
  };
}

String _two(int n) => n.toString().padLeft(2, '0');
String _iso(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
String _month(DateTime d) => '${d.year}-${_two(d.month)}';
