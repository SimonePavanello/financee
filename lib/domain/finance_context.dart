import '../core/utils/formatters.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'budgets.dart';
import 'debts.dart';
import 'forecast.dart';
import 'movements_filter.dart';
import 'net_salary.dart';
import 'recurring_expenses.dart';
import 'salary.dart';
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
    this.categories = const [],
    this.balances = const {},
    this.goals = const [],
    this.debts = const [],
    this.budgets = const [],
    this.budgetWarningPercent = kDefaultBudgetWarningPercent,
    this.recurring = const [],
    this.salary = const [],
  }) : transactions = [...transactions]
         ..sort((a, b) => b.tx.date.compareTo(a.tx.date));

  final DateTime today;

  /// Tutti i movimenti, dal più recente.
  final List<TransactionWithCategory> transactions;
  final List<TransferWithAccounts> transfers;
  final List<AccountEntity> accounts;

  /// Tutte le categorie, anche quelle non ancora usate (servono per
  /// registrare movimenti nuovi).
  final List<CategoryEntity> categories;

  /// Saldo attuale di ogni conto (id -> centesimi).
  final Map<int, int> balances;
  final List<GoalSummary> goals;
  final List<DebtSummary> debts;

  /// Budget mensili per categoria.
  final List<BudgetEntity> budgets;

  /// Percentuale del budget oltre cui si avvisa.
  final int budgetWarningPercent;

  /// Spese ricorrenti impostate nell'app, per la previsione del saldo.
  final List<RecurringExpenseItem> recurring;

  /// Profili contrattuali, dal più recente.
  final List<SalarySummary> salary;

  /// Previsione del saldo nei prossimi mesi. [balances] contano anche i
  /// movimenti con data futura, che la previsione aggiunge nel loro giorno.
  late final BalanceForecast forecast = () {
    final day = DateTime(today.year, today.month, today.day);
    final current = {...balances};
    void undo(int accountId, DateTime date, int cents) {
      if (DateTime(date.year, date.month, date.day).isAfter(day)) {
        current[accountId] = (current[accountId] ?? 0) - cents;
      }
    }

    for (final t in transactions) {
      for (final id in [t.account.id, ?t.voucherAccount?.id]) {
        undo(id, t.tx.date, t.signedCentsFor(id));
      }
    }
    for (final t in transfers) {
      undo(t.from.id, t.date, -t.amountCents);
      undo(t.to.id, t.date, t.amountCents);
    }
    return BalanceForecast.compute(
      today: day,
      accounts: accounts,
      balances: current,
      transactions: transactions,
      transfers: transfers,
      recurring: recurring,
    );
  }();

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
        'personali. Rispondi sempre in ${l10n.aiLanguageName}, in modo chiaro e conciso, '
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
        '- Gli importi sono in ${displayCurrency.name} '
        '(${displayCurrency.code}). Scrivili ${l10n.aiNumberStyle}: '
        '${formatMoney(123456)}.',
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
      ..writeln(
        '- Consigli per risparmiare: guarda prima i dati (get_totals per '
        'categoria sugli ultimi 3-6 mesi e sul mese in corso, '
        'find_recurring_expenses per abbonamenti e spese fisse). Proponi 3-5 '
        'azioni concrete legate alle sue spese reali, ognuna con il '
        'risparmio stimato in ${displayCurrency.code} al mese; evita consigli generici.',
      )
      ..writeln(
        '- Domande come "posso permettermi…", "mi conviene comprare…", '
        '"ce la faccio a pagare…": usa check_affordability. Apri con un '
        'verdetto chiaro (Sì / Sì, ma con cautela / Meglio di no), poi i 2-3 '
        'numeri che lo giustificano (saldo dopo l\'acquisto, margine '
        'mensile medio, mesi di spese coperti) e, se non è sostenibile '
        'subito, come renderlo possibile (quanti mesi aspettare, quanto '
        'mettere da parte al mese, rate). Se manca l\'importo, chiedilo. '
        'Il risultato contiene anche la previsione dei prossimi mesi: se il '
        'saldo previsto dopo la spesa scende sotto zero, dillo e indica il '
        'mese.',
      )
      ..writeln(
        '- Domande sul futuro come "quanto avrò a giugno?", "arrivo a fine '
        'mese?", "andrò in rosso?": usa get_forecast. Dai il saldo previsto '
        'e ricorda in una riga che è una stima (spese ricorrenti nel loro '
        'giorno, il resto dalla media degli ultimi mesi). Se un conto va '
        'sotto zero, avvisa e indica quando.',
      )
      ..writeln(
        '- Domande su stipendio, RAL, RAT, netto in busta paga, aumenti o '
        'cambi di lavoro ("quanto prendo netto?", "con 35.000 di RAL quanto '
        'prenderei?"): usa get_salary (con ral per simulare una RAL '
        'diversa). Dai il netto per mensilità e all\'anno, spiega in breve '
        'dove va il resto (INPS, IRPEF, addizionali) e ricorda in una riga '
        'che è una stima con le regole fiscali $kTaxRulesYear, non un '
        'calcolo del consulente del lavoro. Se non c\'è un profilo, '
        'suggerisci di crearlo da Impostazioni → Stipendio.',
      )
      ..writeln(
        '- Puoi registrare una spesa o un\'entrata con add_transaction, ma '
        'solo quando l\'utente te lo chiede (es. "aggiungi una spesa di 12 '
        'euro per la pizza"). Scegli tu la categoria più adatta tra quelle '
        'disponibili e scrivi una descrizione breve (es. "Pizza"). Se manca '
        'l\'importo, chiedilo. Se l\'utente non dice il conto e ce n\'è più '
        'di uno, chiedi da quale conto prima di registrare (elencali), a '
        'meno che in questa conversazione non l\'abbia già indicato. Date '
        'come "ieri" o "sabato" sono relative a oggi. Dopo la registrazione '
        'conferma in una riga cosa hai aggiunto. Se lo strumento restituisce '
        'un errore, correggi o chiedi all\'utente: non dire che è registrato.',
      )
      ..writeln(
        '- Budget: sono limiti di spesa mensili per categoria. Per domande '
        'come "come sto messo coi budget?" usa get_budgets: per ogni budget '
        'dì quanto è speso e quanto resta, segnala prima quelli superati o '
        'oltre la soglia di avviso e cita la proiezione di fine mese se '
        'indica uno sforamento. Crea, modifica o elimina un budget con '
        'set_budget solo quando l\'utente lo chiede; se manca l\'importo '
        'chiedilo (puoi proporre la media di spesa degli ultimi mesi). Dopo '
        'add_transaction, se il risultato contiene "budget" con livello '
        'warning o over, avvisa l\'utente in una riga.',
      )
      ..writeln(
        '- Se l\'utente chiede di vedere, mostrare o aprire i movimenti (es. '
        '"mostrami i movimenti", "fammi vedere le spese"), usa '
        'show_transactions: sotto la tua risposta comparirà il pulsante '
        '"Vedi movimenti" che apre la pagina Movimenti già filtrata. Se non '
        'ripete categoria, periodo o conto, riusa quelli della domanda '
        'precedente in questa conversazione (es. dopo "quanto ho speso in '
        'ristoranti a novembre?" → categoria dei ristoranti, dal primo '
        'all\'ultimo giorno di novembre). Poi rispondi in una riga con il '
        'numero di movimenti e il totale, senza elencarli tutti.',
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

    if (categories.isNotEmpty) {
      String names(TxType type) => [
        for (final c in categories)
          if (c.type == type) c.name,
      ].join(', ');
      b
        ..writeln()
        ..writeln('Categorie di spesa disponibili: ${names(TxType.expense)}.')
        ..writeln('Categorie di entrata disponibili: ${names(TxType.income)}.');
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

    final tagNames = {
      for (final t in transactions)
        for (final tag in t.tags) tag.name,
    };
    if (tagNames.isNotEmpty) {
      b
        ..writeln()
        ..writeln(
          'Etichette usate sui movimenti (raggruppano spese di categorie '
          'diverse, es. una vacanza; filtra con il parametro "tag" o '
          'raggruppa con group_by "tag"): ${tagNames.join(', ')}.',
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

    final budgetStatuses = budgetStatusesFor(today);
    if (budgetStatuses.isNotEmpty) {
      b
        ..writeln()
        ..writeln(
          'Budget del mese in corso (speso / budget, avviso al '
          '$budgetWarningPercent%):',
        );
      for (final s in budgetStatuses) {
        final level = switch (s.level) {
          BudgetLevel.over => ' [superato]',
          BudgetLevel.warning => ' [oltre la soglia]',
          BudgetLevel.ok => '',
        };
        b.writeln(
          '- ${s.category.name}: ${formatMoney(s.spentCents)} / '
          '${formatMoney(s.limitCents)}$level',
        );
      }
    }

    return b.toString();
  }

  // ---------------------------------------------------------------------------
  // Strumenti
  // ---------------------------------------------------------------------------

  /// Definizioni degli strumenti nel formato di OpenAI (Chat Completions).
  /// Getter e non campo: le descrizioni citano la valuta scelta.
  static List<Map<String, Object?>> get toolDefinitions => [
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
              'enum': ['month', 'category', 'account', 'category_month', 'tag'],
              'description':
                  'tag = per etichetta (un movimento con più etichette '
                  'conta in ognuna; quelli senza etichetta sono esclusi).',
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
            'tag': {
              'type': 'string',
              'description':
                  'Facoltativo: limita ai movimenti con questa etichetta '
                  '(nome).',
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
                  'Testo da cercare nella descrizione, nella categoria, '
                  'nel conto o nelle etichette (senza distinzione di '
                  'maiuscole).',
            },
            'category': {'type': 'string', 'description': 'Nome categoria.'},
            'account': {'type': 'string', 'description': 'Nome conto.'},
            'tag': {'type': 'string', 'description': 'Nome etichetta.'},
            'type': {
              'type': 'string',
              'enum': ['expense', 'income', 'all'],
            },
            'min_amount': {
              'type': 'number',
              'description': 'Importo minimo in ${displayCurrency.code}.',
            },
            'max_amount': {
              'type': 'number',
              'description': 'Importo massimo in ${displayCurrency.code}.',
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
    {
      'type': 'function',
      'function': {
        'name': 'check_affordability',
        'description':
            'Valuta se l\'utente può permettersi una spesa: saldo '
            'disponibile prima e dopo, entrate, spese e margine medi degli '
            'ultimi mesi, spese ricorrenti, obiettivi e rate, fondo di '
            'emergenza, con un verdetto indicativo. Per spese una tantum, a '
            'rate o mensili (abbonamenti, affitto).',
        'parameters': {
          'type': 'object',
          'properties': {
            'amount': {
              'type': 'number',
              'description':
                  'Importo in ${displayCurrency.code}: il totale per una spesa una tantum o a '
                  'rate, la cifra mensile se monthly è true.',
            },
            'installments': {
              'type': 'integer',
              'description':
                  'Numero di rate mensili, se la spesa si paga a rate.',
            },
            'monthly': {
              'type': 'boolean',
              'description':
                  'true se è un costo che si ripete ogni mese (es. '
                  'abbonamento, affitto, rata dell\'auto).',
            },
            'account': {
              'type': 'string',
              'description': 'Facoltativo: conto da cui pagherebbe.',
            },
          },
          'required': ['amount'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'add_transaction',
        'description':
            'Registra una spesa o un\'entrata nell\'app. Usalo solo quando '
            'l\'utente chiede di aggiungere un movimento. Se manca il conto e '
            'l\'utente ne ha più di uno, prima chiedigli quale.',
        'parameters': {
          'type': 'object',
          'properties': {
            'type': {
              'type': 'string',
              'enum': ['expense', 'income'],
              'description': 'expense = spesa, income = entrata.',
            },
            'amount': {
              'type': 'number',
              'description': 'Importo in ${displayCurrency.code}, positivo (es. 12.5).',
            },
            'category': {
              'type': 'string',
              'description':
                  'Nome esatto di una delle categorie disponibili del tipo '
                  'giusto.',
            },
            'account': {
              'type': 'string',
              'description':
                  'Nome del conto. Ometti solo se l\'utente ha un conto '
                  'solo.',
            },
            'date': {
              'type': 'string',
              'description': 'Giorno, YYYY-MM-DD. Predefinito: oggi.',
            },
            'description': {
              'type': 'string',
              'description': 'Descrizione breve (es. "Pizza da Gino").',
            },
          },
          'required': ['type', 'amount', 'category'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_budgets',
        'description':
            'Stato dei budget mensili per categoria: speso, budget, '
            'residuo, percentuale, livello (ok, warning = oltre la soglia di '
            'avviso, over = superato) e, per il mese in corso, la spesa '
            'prevista a fine mese a questo ritmo.',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {
              'type': 'string',
              'description': 'Mese, YYYY-MM. Predefinito: il mese in corso.',
            },
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'set_budget',
        'description':
            'Crea o modifica il budget mensile di una categoria di spesa, '
            'oppure lo elimina. Usalo solo quando l\'utente lo chiede.',
        'parameters': {
          'type': 'object',
          'properties': {
            'category': {
              'type': 'string',
              'description': 'Nome di una categoria di spesa.',
            },
            'amount': {
              'type': 'number',
              'description': 'Limite mensile in ${displayCurrency.code} (es. 300).',
            },
            'remove': {
              'type': 'boolean',
              'description': 'true per eliminare il budget della categoria.',
            },
          },
          'required': ['category'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'show_transactions',
        'description':
            'Mostra all\'utente il pulsante "Vedi movimenti", che apre la '
            'pagina Movimenti dell\'app con questi filtri. Usalo quando '
            'l\'utente chiede di vedere i movimenti (anche riferiti alla '
            'domanda precedente). Restituisce numero e totale dei movimenti '
            'filtrati.',
        'parameters': {
          'type': 'object',
          'properties': {
            'categories': {
              'type': 'array',
              'items': {'type': 'string'},
              'description':
                  'Nomi delle categorie da mostrare. Vuoto o assente = tutte.',
            },
            'from': {
              'type': 'string',
              'description': 'Primo giorno incluso, YYYY-MM-DD.',
            },
            'to': {
              'type': 'string',
              'description': 'Ultimo giorno incluso, YYYY-MM-DD.',
            },
            'account': {
              'type': 'string',
              'description': 'Facoltativo: nome del conto.',
            },
            'tag': {
              'type': 'string',
              'description': 'Facoltativo: nome dell\'etichetta.',
            },
            'type': {
              'type': 'string',
              'enum': ['expense', 'income', 'all'],
              'description':
                  'Solo uscite, solo entrate o tutto. Predefinito: dal tipo '
                  'delle categorie, altrimenti all.',
            },
            'query': {
              'type': 'string',
              'description':
                  'Facoltativo: testo da cercare nella descrizione (es. '
                  '"Amazon").',
            },
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_salary',
        'description':
            'Profilo contrattuale in vigore: RAL, RAT, voci della '
            'retribuzione, stima del netto (regole fiscali '
            '$kTaxRulesYear: INPS, IRPEF con detrazioni, cuneo fiscale, '
            'addizionali), storico dei profili e stipendi ricevuti negli '
            'ultimi 12 mesi.',
        'parameters': {
          'type': 'object',
          'properties': {
            'ral': {
              'type': 'number',
              'description':
                  'Facoltativo: RAL in euro da simulare al posto di quella '
                  'attuale (stessi benefit e dati fiscali).',
            },
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_forecast',
        'description':
            'Previsione del saldo dei conti a fine mese, dal mese in corso a '
            '$kForecastMonths mesi avanti: spese ricorrenti e movimenti con '
            'data futura nel loro giorno, entrate, spese variabili e '
            'trasferimenti dalla media degli ultimi mesi interi. Indica '
            'anche i conti che andrebbero sotto zero.',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {
              'type': 'string',
              'description':
                  'Facoltativo: mese di cui dare il saldo a fine mese, '
                  'YYYY-MM (dal mese in corso a $kForecastMonths mesi '
                  'avanti).',
            },
            'account': {
              'type': 'string',
              'description': 'Facoltativo: nome del conto.',
            },
          },
        },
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
          'Strumenti per leggere e registrare i movimenti dell\'utente in '
          'Financee.',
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
      return switch (toolName(name)) {
        'get_totals' => _getTotals(args),
        'search_transactions' => _search(args),
        'find_recurring_expenses' => _recurring(),
        'check_affordability' => checkAffordability(args),
        'get_forecast' => getForecast(args),
        'get_salary' => getSalary(args),
        'show_transactions' => prepareMovementsFilter(args).result,
        'get_budgets' => _getBudgets(args),
        'set_budget' => prepareBudget(args).result,
        _ => {'error': 'Strumento sconosciuto: $name'},
      };
    } on FormatException catch (e) {
      return {'error': e.message};
    }
  }

  /// Mesi interi (escluso quello in corso) usati per le medie di
  /// [checkAffordability].
  static const affordabilityMonths = 6;

  /// Mesi di spese da tenere da parte come fondo di emergenza.
  static const emergencyMonths = 3;

  /// Indicatori per capire se una spesa è sostenibile. Tutti i conti sono
  /// fatti qui; il verdetto è un'indicazione che il modello spiega.
  Map<String, Object?> checkAffordability(Map<String, Object?> args) {
    final raw = args['amount'];
    final cents = raw is num && raw.isFinite
        ? (raw * 100).round()
        : raw is String
        ? parseAmountToCents(raw)
        : null;
    if (cents == null || cents <= 0) {
      return {'error': 'Importo mancante: chiedi all\'utente quanto costa.'};
    }
    final monthly = args['monthly'] == true;
    final rawInstallments = args['installments'];
    final installments = rawInstallments is num && rawInstallments >= 2
        ? rawInstallments.round()
        : null;

    // Liquidità: conti normali, senza i buoni pasto.
    final liquid = accounts
        .where((a) => a.kind != AccountKind.mealVoucher)
        .fold<int>(0, (s, a) => s + (balances[a.id] ?? 0));
    final accountName = _str(args['account'])?.toLowerCase();
    final account = accountName == null
        ? null
        : accounts
              .where((a) => a.name.toLowerCase() == accountName)
              .firstOrNull;

    // Medie degli ultimi mesi interi con almeno un movimento.
    final thisMonth = DateTime(today.year, today.month);
    final months = monthlyTotals(
      DateTime(today.year, today.month - affordabilityMonths),
      thisMonth,
    ).where((m) => m.count > 0).toList();
    int avg(int Function(MonthTotals) f) => months.isEmpty
        ? 0
        : (months.fold<int>(0, (s, m) => s + f(m)) / months.length).round();
    final avgIncome = avg((m) => m.incomeCents);
    final avgExpense = avg((m) => m.expenseCents);
    final avgMargin = avgIncome - avgExpense;
    final current = monthlyTotals(
      thisMonth,
      DateTime(today.year, today.month + 1),
    ).single;

    final recurring = (_recurring()['recurring']! as List)
        .cast<Map<String, Object?>>();
    final recurringCents = recurring.fold<int>(
      0,
      (s, r) => s + ((r['typical_amount']! as num) * 100).round(),
    );
    final goalsCents = goals.fold<int>(
      0,
      (s, g) => s + (g.monthlyNeededCents(today) ?? 0),
    );
    final installmentsCents = debts
        .where((d) => !d.isPaidOff && d.isInstallments)
        .fold<int>(0, (s, d) => s + d.installmentCents);

    // Quanto pesa sul mese e sul saldo.
    final monthlyCost = monthly
        ? cents
        : installments != null
        ? (cents / installments).ceil()
        : 0;
    final upfront = monthly || installments != null ? monthlyCost : cents;
    final balanceAfter = liquid - upfront;
    final marginAfter = avgMargin - monthlyCost;
    double? cover(int balance) => avgExpense <= 0
        ? null
        : double.parse((balance / avgExpense).toStringAsFixed(1));
    final emergencyTarget = avgExpense * emergencyMonths;

    // Previsione dei conti liquidi a fine mese, togliendo la spesa: una
    // tantum subito, a rate fino all'ultima, mensile ogni mese.
    final liquidIds = {
      for (final a in accounts)
        if (a.kind != AccountKind.mealVoucher) a.id,
    };
    final afterForecast = [
      for (var i = 0; i <= kForecastMonths; i++)
        forecast.accounts
                .where((a) => liquidIds.contains(a.account.id))
                .fold<int>(0, (s, a) => s + a.monthEnds[i]) -
            (monthly
                ? monthlyCost * (i + 1)
                : installments != null
                ? monthlyCost * (i + 1 < installments ? i + 1 : installments)
                : cents),
    ];
    var lowestMonth = 0;
    for (var i = 1; i < afterForecast.length; i++) {
      if (afterForecast[i] < afterForecast[lowestMonth]) lowestMonth = i;
    }

    final reasons = <String>[];
    var verdict = 'ok';
    void flag(String level, String reason) {
      reasons.add(reason);
      if (level == 'no' || verdict == 'ok') verdict = level;
    }

    if (months.isEmpty) {
      flag('caution', 'Pochi dati: nessun mese intero registrato.');
    }
    if (balanceAfter < 0) {
      flag('no', 'Il saldo disponibile non basta.');
    } else if (account != null && (balances[account.id] ?? 0) < upfront) {
      flag(
        'caution',
        'Sul conto ${account.name} non ci sono abbastanza '
            'soldi: servirebbe spostarne da un altro conto.',
      );
    }
    if (balanceAfter >= 0 && afterForecast[lowestMonth] < 0) {
      flag(
        'caution',
        'Secondo la previsione, a fine '
            '${_month(forecast.monthEnd(lowestMonth))} il saldo andrebbe '
            'sotto zero.',
      );
    }
    if (monthlyCost > 0) {
      if (marginAfter < 0) {
        flag(
          'no',
          'Con questo costo mensile spenderebbe più di quanto '
              'guadagna in media.',
        );
      } else if (marginAfter < goalsCents ||
          marginAfter < (avgIncome * 0.1).round()) {
        flag(
          'caution',
          'Il margine mensile resterebbe sottile '
              '(meno del 10% delle entrate o di quanto serve agli '
              'obiettivi).',
        );
      }
    } else if (balanceAfter >= 0) {
      if (balanceAfter < emergencyTarget) {
        flag(
          'caution',
          'Dopo la spesa resterebbero meno di '
              '$emergencyMonths mesi di spese come riserva.',
        );
      }
      if (avgMargin <= 0) {
        flag(
          'caution',
          'In media negli ultimi mesi non mette da parte '
              'niente.',
        );
      } else if (cents > avgMargin * 3) {
        flag('caution', 'Vale più di 3 mesi del suo risparmio medio.');
      }
    }

    return {
      'amount': cents / 100,
      'kind': monthly
          ? 'monthly'
          : installments != null
          ? 'installments'
          : 'one_off',
      'installments': ?installments,
      if (monthlyCost > 0) 'monthly_cost': monthlyCost / 100,
      'liquid_balance': liquid / 100,
      if (account != null) 'account_balance': (balances[account.id] ?? 0) / 100,
      'balance_after': balanceAfter / 100,
      'months_averaged': months.length,
      'avg_monthly_income': avgIncome / 100,
      'avg_monthly_expense': avgExpense / 100,
      'avg_monthly_margin': avgMargin / 100,
      if (monthlyCost > 0) 'monthly_margin_after': marginAfter / 100,
      'current_month': {
        'income': current.incomeCents / 100,
        'expense': current.expenseCents / 100,
        'day': today.day,
      },
      'recurring_monthly_estimate': recurringCents / 100,
      'goals_monthly_needed': goalsCents / 100,
      'debt_installments_monthly': installmentsCents / 100,
      'months_of_expenses_covered_now': cover(liquid),
      'months_of_expenses_covered_after': cover(balanceAfter),
      if (monthlyCost == 0 && avgMargin > 0)
        'months_of_saving_to_pay_it': double.parse(
          (cents / avgMargin).toStringAsFixed(1),
        ),
      'forecast_after_purchase': {
        'end_of_this_month': afterForecast[0] / 100,
        'in_3_months': afterForecast[3] / 100,
        'in_6_months': afterForecast[6] / 100,
        'in_12_months': afterForecast[kForecastMonths] / 100,
        'lowest': afterForecast[lowestMonth] / 100,
        'lowest_month': _month(forecast.monthEnd(lowestMonth)),
      },
      'verdict_hint': verdict,
      'reasons': reasons,
      'rule_of_thumb':
          'Riserva consigliata: $emergencyMonths mesi di spese '
          '(${formatMoney(emergencyTarget)}).',
    };
  }

  /// Saldo previsto a fine mese: totale e per conto, per un mese o per gli
  /// orizzonti standard, con le voci medie e i conti che vanno sotto zero.
  Map<String, Object?> getForecast(Map<String, Object?> args) {
    final f = forecast;
    if (f.isEmpty) return {'error': 'L\'utente non ha conti.'};
    final accountName = _str(args['account'])?.toLowerCase();
    final account = accountName == null
        ? null
        : f.accounts
              .where((a) => a.account.name.toLowerCase() == accountName)
              .firstOrNull;
    if (accountName != null && account == null) {
      return {
        'error': 'Conto "${args['account']}" inesistente.',
        'accounts': [for (final a in f.accounts) a.account.name],
      };
    }
    List<int> ends(AccountForecast? a) => a?.monthEnds ?? f.totalMonthEnds;

    List<int> offsets = kForecastHorizons;
    final month = _str(args['month']);
    if (month != null) {
      final m = RegExp(r'^(\d{4})-(\d{1,2})$').firstMatch(month);
      if (m == null) {
        return {'error': 'Parametro "month" non valido: usa YYYY-MM.'};
      }
      final offset =
          (int.parse(m[1]!) - f.today.year) * 12 +
          int.parse(m[2]!) -
          f.today.month;
      if (offset < 0 || offset > kForecastMonths) {
        return {
          'error':
              'La previsione copre da ${_month(f.monthEnd(0))} a '
              '${_month(f.monthEnd(kForecastMonths))}.',
        };
      }
      offsets = [offset];
    }

    Map<String, Object?> balancesFor(AccountForecast? a) => {
      'today': (a?.currentCents ?? f.currentCents) / 100,
      for (final o in offsets)
        'end_of_${_month(f.monthEnd(o))}': ends(a)[o] / 100,
    };

    return {
      'months_averaged': f.monthsAveraged,
      if (account != null)
        'account': {'name': account.account.name, ...balancesFor(account)}
      else ...{
        'total': balancesFor(null),
        if (f.accounts.length > 1)
          'accounts': [
            for (final a in f.accounts)
              {'name': a.account.name, ...balancesFor(a)},
          ],
      },
      'monthly_average': {
        'income': f.monthlyIncomeCents / 100,
        'variable_expenses': f.monthlyVariableExpenseCents / 100,
        'recurring_expenses': f.recurringMonthlyCents / 100,
        'net': f.monthlyNetCents / 100,
      },
      'top_variable_expenses': [
        for (final x in f.expenseFlows.take(5))
          {'category': x.category.name, 'monthly': x.monthlyCents / 100},
      ],
      'going_below_zero': [
        for (final a in f.goingNegative)
          if (account == null || a == account)
            {
              'account': a.account.name,
              'month': _month(f.monthEnd(a.firstNegativeMonth!)),
              'balance': a.monthEnds[a.firstNegativeMonth!] / 100,
            },
      ],
      'note':
          'Stima: spese ricorrenti e movimenti con data futura nel loro '
          'giorno; entrate, spese variabili e trasferimenti dalla media '
          'degli ultimi mesi interi.',
    };
  }

  /// Stipendio: profilo in vigore, stima del netto, storico e stipendi
  /// ricevuti. Con `ral` simula una RAL diversa.
  Map<String, Object?> getSalary(Map<String, Object?> args) {
    final current = currentSalary(salary, today);
    if (current == null) {
      return {
        'error':
            'Nessun profilo contrattuale: si crea da Impostazioni → '
            'Stipendio.',
      };
    }
    final raw = args['ral'];
    final ral = raw is num && raw.isFinite && raw > 0
        ? (raw * 100).round()
        : raw is String
        ? parseAmountToCents(raw)
        : null;
    var summary = current;
    if (ral != null) {
      // La RAL simulata sostituisce le voci fisse; il resto non cambia.
      summary = SalarySummary(
        profile: current.profile,
        items: [
          SalaryItemEntity(
            id: 0,
            profileId: current.id,
            kind: SalaryItemKind.basePay,
            label: '',
            amountCents: ral,
            frequency: SalaryItemFrequency.yearly,
            sortOrder: 0,
          ),
          for (final i in current.items)
            if (!i.kind.isFixed) i,
        ],
      );
    }
    final tax = TaxSituation.fromProfile(current.profile);
    NetSalaryEstimate net(SalarySummary s) => NetSalaryEstimate.compute(s, tax);
    final e = net(summary);
    final p = current.profile;
    final received = receivedSalaryByMonth(transactions, today)
        .where((m) => m.cents > 0)
        .toList();
    return {
      if (ral != null) 'simulation': 'RAL simulata di ${formatMoney(ral)}',
      'profile': {
        'title': current.title,
        if (p.ccnl.trim().isNotEmpty) 'ccnl': p.ccnl.trim(),
        if (p.level.trim().isNotEmpty) 'level': p.level.trim(),
        'contract': p.contractType.label,
        'monthly_payments': p.monthlyPayments,
        if (current.isPartTime) 'part_time_percent': p.partTimePercent,
        'valid_from': _iso(p.validFrom),
        'seniority_years': ?current.seniorityYears(today),
      },
      'ral': summary.ralCents / 100,
      'rat': summary.ratCents / 100,
      'monthly_gross': ral == null
          ? current.monthlyGrossCents / 100
          : ral / p.monthlyPayments / 100,
      'items': [
        for (final t in [...summary.fixedItems, ...summary.extraItems])
          {
            'name': t.title,
            'type': t.kind.isFixed ? 'fissa (RAL)' : 'variabile o benefit',
            'yearly': t.annualCents / 100,
          },
      ],
      'net_estimate': {
        'net_per_payment': e.netPerPaymentCents / 100,
        'net_yearly': e.netCents / 100,
        'net_monthly_average': e.netMonthlyCents / 100,
        'gross_cash_yearly': e.grossCashCents / 100,
        'inps': e.inpsCents / 100,
        'irpef': e.irpefCents / 100,
        'regional_surtax': e.regionalCents / 100,
        'municipal_surtax': e.municipalCents / 100,
        if (e.substituteTaxCents > 0)
          'performance_bonus_tax': e.substituteTaxCents / 100,
        if (e.cuneoBonusCents > 0) 'cuneo_bonus': e.cuneoBonusCents / 100,
        if (e.integrativoCents > 0)
          'trattamento_integrativo': e.integrativoCents / 100,
        'employment_deduction': e.employmentDeductionCents / 100,
        if (e.familyDeductionCents > 0)
          'family_deductions': e.familyDeductionCents / 100,
        if (e.cuneoDeductionCents > 0)
          'cuneo_deduction': e.cuneoDeductionCents / 100,
        if (e.exemptBenefitsCents > 0)
          'exempt_benefits': e.exemptBenefitsCents / 100,
        'marginal_irpef_rate': e.marginalRate,
        'region': p.taxRegion?.label ?? 'non indicata (aliquota base)',
        'tax_year_rules': kTaxRulesYear,
      },
      if (salary.length > 1)
        'history': [
          for (final s in salary)
            {
              'title': s.title,
              'valid_from': _iso(s.validFrom),
              'ral': s.ralCents / 100,
              'rat': s.ratCents / 100,
              if (s.ralCents > 0)
                'net_per_payment':
                    NetSalaryEstimate.compute(
                      s,
                      TaxSituation.fromProfile(s.profile),
                    ).netPerPaymentCents /
                    100,
            },
        ],
      'received_last_12_months': [
        for (final m in received) {'month': _month(m.month), 'amount': m.cents / 100},
      ],
      'note':
          'Stima del netto a regime su un anno intero; non considera altri '
          'redditi né oneri detraibili.',
    };
  }

  /// Nome dello strumento senza namespace: con la Responses API può arrivare
  /// come "financee.get_totals".
  static String toolName(String name) => name.split(RegExp(r'[.:/]|__')).last;

  /// Controlla gli argomenti di add_transaction e li traduce in un movimento
  /// da salvare. Se qualcosa manca o non torna, restituisce un errore che
  /// il modello legge per correggersi o chiedere all'utente.
  ({NewTransaction? tx, Map<String, Object?>? error}) prepareTransaction(
    Map<String, Object?> args,
  ) {
    ({NewTransaction? tx, Map<String, Object?>? error}) fail(
      String message, [
      Map<String, Object?> extra = const {},
    ]) => (tx: null, error: {'error': message, ...extra});

    final type = switch (_str(args['type'])?.toLowerCase()) {
      null || 'expense' || 'spesa' => TxType.expense,
      'income' || 'entrata' => TxType.income,
      _ => null,
    };
    if (type == null) {
      return fail('Parametro "type" non valido: usa expense o income.');
    }

    final raw = args['amount'];
    final cents = raw is num && raw.isFinite
        ? (raw * 100).round()
        : raw is String
        ? parseAmountToCents(raw)
        : null;
    if (cents == null || cents <= 0) {
      return fail(
        'Importo mancante o non valido: chiedi all\'utente quanto ha '
        '${type == TxType.expense ? 'speso' : 'ricevuto'}.',
      );
    }
    if (cents > 100000000) {
      return fail('Importo troppo alto: conferma la cifra con l\'utente.');
    }

    final options = [
      for (final c in categories)
        if (c.type == type) c,
    ];
    final categoryName = _str(args['category'])?.toLowerCase();
    final category = categoryName == null
        ? null
        : options
              .where((c) => c.name.toLowerCase() == categoryName)
              .firstOrNull;
    if (category == null) {
      return fail(
        categoryName == null
            ? 'Manca la categoria.'
            : 'Categoria "${args['category']}" inesistente.',
        {
          'categories': [for (final c in options) c.name],
          'hint': 'Scegli la più adatta tra queste.',
        },
      );
    }

    final accountName = _str(args['account'])?.toLowerCase();
    AccountEntity? account;
    if (accountName == null) {
      if (accounts.length == 1) account = accounts.single;
    } else {
      account =
          accounts
              .where((a) => a.name.toLowerCase() == accountName)
              .firstOrNull ??
          _single(
            accounts.where((a) => a.name.toLowerCase().contains(accountName)),
          );
    }
    if (account == null) {
      return fail(
        accountName == null
            ? 'Manca il conto: chiedi all\'utente da quale conto.'
            : 'Conto "${args['account']}" inesistente o ambiguo: chiedi '
                  'all\'utente quale.',
        {
          'ask_user': true,
          'accounts': [for (final a in accounts) a.name],
        },
      );
    }

    final day = DateTime(today.year, today.month, today.day);
    DateTime date = day;
    if (_str(args['date']) != null) {
      final DateTime parsed;
      try {
        parsed = _parseDay(args['date'], 'date');
      } on FormatException catch (e) {
        return fail(e.message);
      }
      if (parsed.isAfter(day)) {
        return fail('La data è nel futuro: chiedi conferma all\'utente.');
      }
      if (parsed.isBefore(DateTime(day.year - 5, day.month, day.day))) {
        return fail('La data è troppo vecchia: chiedi conferma all\'utente.');
      }
      date = parsed;
    }

    var note = _str(args['description']) ?? '';
    if (note.length > 80) note = note.substring(0, 80).trim();

    return (
      tx: NewTransaction(
        type: type,
        amountCents: cents,
        category: category,
        account: account,
        date: date,
        note: note,
      ),
      error: null,
    );
  }

  /// Controlla gli argomenti di show_transactions e li traduce in un filtro
  /// per la pagina Movimenti. [result] è quello che legge il modello: numero e
  /// totale dei movimenti filtrati, oppure un errore da correggere.
  ({MovementsFilter? filter, Map<String, Object?> result})
  prepareMovementsFilter(Map<String, Object?> args) {
    ({MovementsFilter? filter, Map<String, Object?> result}) fail(
      String message, [
      Map<String, Object?> extra = const {},
    ]) => (filter: null, result: {'error': message, ...extra});

    // Categorie: accetta sia "categories" (lista) sia "category" (testo).
    final rawCategories = args['categories'];
    final names = <String>[
      if (rawCategories is List)
        for (final c in rawCategories)
          if (_str(c) != null) _str(c)!,
      if (rawCategories is String && _str(rawCategories) != null)
        _str(rawCategories)!,
      if (_str(args['category']) != null) _str(args['category'])!,
    ];
    final picked = <CategoryEntity>[];
    for (final name in names) {
      final n = name.toLowerCase();
      final category =
          categories.where((c) => c.name.toLowerCase() == n).firstOrNull ??
          _single(categories.where((c) => c.name.toLowerCase().contains(n)));
      if (category == null) {
        return fail('Categoria "$name" inesistente o ambigua.', {
          'categories': [for (final c in categories) c.name],
          'hint': 'Usa i nomi esatti di queste categorie.',
        });
      }
      if (!picked.any((c) => c.id == category.id)) picked.add(category);
    }

    final hasType = _str(args['type']) != null;
    var type = _parseType(args['type']);
    if (!hasType && picked.isNotEmpty) {
      final types = {for (final c in picked) c.type};
      if (types.length == 1) type = types.single;
    }

    final accountName = _str(args['account'])?.toLowerCase();
    AccountEntity? account;
    if (accountName != null) {
      account =
          accounts.where((a) => a.name.toLowerCase() == accountName).firstOrNull ??
          _single(
            accounts.where((a) => a.name.toLowerCase().contains(accountName)),
          );
      if (account == null) {
        return fail('Conto "${args['account']}" inesistente o ambiguo.', {
          'accounts': [for (final a in accounts) a.name],
        });
      }
    }

    TagEntity? tag;
    if (_str(args['tag']) != null) {
      tag = _findTag(_str(args['tag'])!);
      if (tag == null) {
        return fail('Etichetta "${args['tag']}" inesistente o ambigua.', {
          'tags': _tagNames,
        });
      }
    }

    final DateTime? from;
    final DateTime? to;
    try {
      from = _str(args['from']) == null ? null : _parseDay(args['from'], 'from');
      to = _str(args['to']) == null ? null : _parseDay(args['to'], 'to');
    } on FormatException catch (e) {
      return fail(e.message);
    }
    if (from != null && to != null && to.isBefore(from)) {
      return fail('"to" è prima di "from".');
    }

    final filter = MovementsFilter(
      categories: picked,
      from: from,
      to: to,
      account: account,
      type: type,
      query: _str(args['query']),
      tag: tag,
    );

    final rows = transactions.where(filter.matches).toList();
    final total = rows.fold(_Acc(), (acc, t) => acc..add(t));
    final transferCount = transfers.where(filter.matches).length;
    return (
      filter: filter,
      result: {
        'ok': true,
        'shown_to_user':
            'Sotto la tua risposta c\'è il pulsante "Vedi movimenti" '
            '(${filter.label}).',
        if (from != null) 'from': _iso(from),
        if (to != null) 'to': _iso(to),
        'categories': [for (final c in picked) c.name],
        'account': ?account?.name,
        'tag': ?tag?.name,
        'type': type?.name ?? 'all',
        'count': rows.length,
        if (transferCount > 0) 'transfers': transferCount,
        'total': total.toJson(type),
      },
    );
  }

  /// Stato dei budget nel mese di [month].
  List<BudgetStatus> budgetStatusesFor(
    DateTime month, {
    TransactionWithCategory? extra,
  }) => BudgetStatus.compute(
    budgets: budgets,
    categories: categories,
    transactions: [...transactions, ?extra],
    month: month,
    today: today,
    warningPercent: budgetWarningPercent,
    recurring: recurring,
  );

  static Map<String, Object?> budgetJson(BudgetStatus s) => {
    'category': s.category.name,
    'month': _month(s.month),
    'budget': s.limitCents / 100,
    'spent': s.spentCents / 100,
    'remaining': s.remainingCents / 100,
    'percent': (s.ratio * 100).round(),
    'level': s.level.name,
    if (s.projectedCents != null) 'projected_end_of_month': s.projectedCents! / 100,
    if (s.fixedDueCents > 0) 'recurring_still_due': s.fixedDueCents / 100,
  };

  Map<String, Object?> _getBudgets(Map<String, Object?> args) {
    var month = DateTime(today.year, today.month);
    final raw = _str(args['month']);
    if (raw != null) {
      final m = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(raw);
      if (m == null) {
        throw const FormatException('Parametro "month" non valido: usa YYYY-MM.');
      }
      month = DateTime(int.parse(m.group(1)!), int.parse(m.group(2)!));
    }
    final statuses = budgetStatusesFor(month);
    return {
      'month': _month(month),
      'warning_percent': budgetWarningPercent,
      'budgets': [for (final s in statuses) budgetJson(s)],
      if (statuses.isEmpty)
        'hint': 'Nessun budget impostato: l\'utente può crearne uno.',
    };
  }

  /// Stato del budget della categoria di [tx] dopo averlo registrato, se
  /// la categoria ha un budget (per la risposta di add_transaction).
  Map<String, Object?>? budgetAfter(NewTransaction tx, int id) {
    if (tx.isIncome || !budgets.any((b) => b.categoryId == tx.category.id)) {
      return null;
    }
    final extra = TransactionWithCategory(
      TransactionEntity(
        id: id,
        type: tx.type,
        amountCents: tx.amountCents,
        categoryId: tx.category.id,
        accountId: tx.account.id,
        voucherCents: 0,
        date: tx.date,
        note: tx.note,
        createdAt: today,
      ),
      tx.category,
      tx.account,
    );
    final status = budgetStatusesFor(
      tx.date,
      extra: extra,
    ).where((s) => s.category.id == tx.category.id).firstOrNull;
    return status == null ? null : budgetJson(status);
  }

  /// Controlla gli argomenti di set_budget. [cents] è `null` per eliminare
  /// il budget.
  ({CategoryEntity? category, int? cents, Map<String, Object?> result})
  prepareBudget(Map<String, Object?> args) {
    ({CategoryEntity? category, int? cents, Map<String, Object?> result}) fail(
      String message, [
      Map<String, Object?> extra = const {},
    ]) => (category: null, cents: null, result: {'error': message, ...extra});

    final expense = [
      for (final c in categories)
        if (c.type == TxType.expense) c,
    ];
    final name = _str(args['category'])?.toLowerCase();
    final category = name == null
        ? null
        : expense.where((c) => c.name.toLowerCase() == name).firstOrNull ??
              _single(expense.where((c) => c.name.toLowerCase().contains(name)));
    if (category == null) {
      return fail(
        name == null
            ? 'Manca la categoria.'
            : 'Categoria di spesa "${args['category']}" inesistente o ambigua.',
        {
          'categories': [for (final c in expense) c.name],
        },
      );
    }

    final existing = budgets
        .where((b) => b.categoryId == category.id)
        .firstOrNull;
    if (args['remove'] == true) {
      if (existing == null) {
        return fail('${category.name} non ha un budget da eliminare.');
      }
      return (
        category: category,
        cents: null,
        result: {'ok': true, 'removed': true, 'category': category.name},
      );
    }

    final raw = args['amount'];
    final cents = raw is num && raw.isFinite
        ? (raw * 100).round()
        : raw is String
        ? parseAmountToCents(raw)
        : null;
    if (cents == null || cents <= 0) {
      return fail('Importo mancante o non valido: chiedi all\'utente il limite '
          'mensile.');
    }
    if (cents > 100000000) {
      return fail('Importo troppo alto: conferma la cifra con l\'utente.');
    }
    final month = DateTime(today.year, today.month);
    final spent = budgetStatusesFor(month)
        .where((s) => s.category.id == category.id)
        .firstOrNull
        ?.spentCents;
    final spentNow = spent ?? transactions
        .where(
          (t) =>
              t.category.id == category.id &&
              !t.isIncome &&
              !t.tx.date.isBefore(month) &&
              t.tx.date.isBefore(DateTime(month.year, month.month + 1)),
        )
        .fold<int>(0, (s, t) => s + t.tx.amountCents);
    return (
      category: category,
      cents: cents,
      result: {
        'ok': true,
        'category': category.name,
        'budget': cents / 100,
        if (existing != null) 'previous_budget': existing.amountCents / 100,
        'spent_this_month': spentNow / 100,
      },
    );
  }

  static T? _single<T>(Iterable<T> items) =>
      items.length == 1 ? items.single : null;

  Map<String, Object?> _getTotals(Map<String, Object?> args) {
    final from = _parseDay(args['from'], 'from');
    final to = _parseDay(args['to'], 'to');
    final type = _parseType(args['type'], fallback: TxType.expense);
    final category = _str(args['category']);
    final groupBy = _str(args['group_by']) ?? 'category';

    final rows = _filter(
      from: from,
      to: to,
      type: type,
      category: category,
      tag: _str(args['tag']),
    );

    Iterable<String> keysOf(TransactionWithCategory t) => switch (groupBy) {
      'month' => [_month(t.tx.date)],
      'account' => [t.account.name],
      'category_month' => ['${t.category.name} · ${_month(t.tx.date)}'],
      'tag' => [for (final tag in t.tags) tag.name],
      _ => [t.category.name],
    };

    final groups = <String, _Acc>{};
    for (final t in rows) {
      for (final key in keysOf(t)) {
        groups.putIfAbsent(key, _Acc.new).add(t);
      }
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
          tag: _str(args['tag']),
        ).where((t) {
          if (minCents != null && t.tx.amountCents < minCents) return false;
          if (maxCents != null && t.tx.amountCents > maxCents) return false;
          if (query == null) return true;
          return MovementsFilter.matchesText(t, query);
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
    String? tag,
  }) {
    final cat = category?.toLowerCase();
    final acc = account?.toLowerCase();
    final tagId = tag == null ? null : _findTag(tag)?.id;
    if (tag != null && tagId == null) {
      throw FormatException(
        'Etichetta "$tag" inesistente. Etichette: ${_tagNames.join(', ')}.',
      );
    }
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
      if (tagId != null && !t.hasTag(tagId)) return false;
      return true;
    }).toList();
  }

  /// Etichette usate sui movimenti, per nome.
  List<String> get _tagNames => {
    for (final t in transactions)
      for (final tag in t.tags) tag.name,
  }.toList();

  /// Etichetta con questo nome: prima il nome esatto, poi l'unica che lo
  /// contiene (senza distinzione di maiuscole).
  TagEntity? _findTag(String name) {
    final n = name.trim().toLowerCase();
    final all = {
      for (final t in transactions)
        for (final tag in t.tags) tag.id: tag,
    }.values;
    return all.where((t) => t.name.toLowerCase() == n).firstOrNull ??
        _single(all.where((t) => t.name.toLowerCase().contains(n)));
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
    if (t.tags.isNotEmpty) 'tags': [for (final tag in t.tags) tag.name],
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
/// Movimento da registrare, già controllato da
/// [FinanceSnapshot.prepareTransaction].
class NewTransaction {
  const NewTransaction({
    required this.type,
    required this.amountCents,
    required this.category,
    required this.account,
    required this.date,
    this.note = '',
  });

  final TxType type;
  final int amountCents;
  final CategoryEntity category;
  final AccountEntity account;
  final DateTime date;
  final String note;

  bool get isIncome => type == TxType.income;

  /// Riassunto per il modello dopo la registrazione.
  Map<String, Object?> toJson(int id) => {
    'ok': true,
    'id': id,
    'type': type.name,
    'amount': amountCents / 100,
    'category': category.name,
    'account': account.name,
    'date': _iso(date),
    if (note.isNotEmpty) 'description': note,
  };
}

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
