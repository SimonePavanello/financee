import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pending_expenses.dart';

/// Collegamenti con cui viene aperta l'app (anche quello iniziale, da app
/// chiusa). Sostituibile nei test.
final appLinksProvider = Provider<Stream<Uri>>(
  (ref) => AppLinks().uriLinkStream,
);

/// Un collegamento `financee://` gestito dall'app.
sealed class FinanceeLink {
  const FinanceeLink();
}

/// `financee://spesa/nuova?importo=12,50&descrizione=Pizza`: apre il modulo
/// già compilato. Con `salva=1` la spesa si registra subito (e si può
/// rivedere dall'avviso). Parametri facoltativi: `categoria`, `conto`,
/// `data` (YYYY-MM-DD), `testo` (frase libera da interpretare), `fonte`
/// (siri, google).
final class NewExpenseLink extends FinanceeLink {
  const NewExpenseLink(this.expense, {this.save = false});

  final PendingExpense expense;
  final bool save;
}

/// `financee://assistente`: apre l'assistente vocale.
final class AssistantLink extends FinanceeLink {
  const AssistantLink();
}

/// Interpreta un collegamento; `null` se non è uno di quelli dell'app (per
/// esempio il ritorno del login, `financee://auth-done`).
FinanceeLink? parseFinanceeLink(Uri uri, {DateTime? now}) {
  if (uri.scheme.toLowerCase() != 'financee') return null;
  final host = uri.host.toLowerCase();
  final path = uri.pathSegments.map((s) => s.toLowerCase()).toList();
  if (host == 'assistente') return const AssistantLink();
  if (host != 'spesa' || (path.isNotEmpty && path.first != 'nuova')) {
    return null;
  }

  final q = uri.queryParameters;
  String? param(List<String> names) {
    for (final n in names) {
      final v = q[n]?.trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return null;
  }

  final expense = PendingExpense.fromJson({
    'amount': param(['importo', 'amount']),
    'description': param(['descrizione', 'description', 'nota']),
    'category': param(['categoria', 'category']),
    'account': param(['conto', 'account']),
    'date': param(['data', 'date']),
    'text': param(['testo', 'text']),
    'source': param(['fonte', 'source']),
    'created_at': (now ?? DateTime.now()).toUtc().toIso8601String(),
  });
  final save = const {
    '1',
    'true',
    'si',
    'sì',
  }.contains(param(['salva', 'save'])?.toLowerCase());
  return NewExpenseLink(expense, save: save);
}
