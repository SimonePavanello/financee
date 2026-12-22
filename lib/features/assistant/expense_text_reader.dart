import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/l10n.dart';
import 'assistant_providers.dart';
import 'openai_client.dart';
import 'receipt_scanner.dart';

/// Interpreta con l'AI collegata una spesa detta a voce ("12 euro di pizza
/// al ristorante ieri"): importo, data, categoria e descrizione. Restituisce
/// gli stessi dati della lettura di uno scontrino.
class ExpenseTextReader {
  ExpenseTextReader(this._ref);

  final Ref _ref;

  static String instructions(List<String> categories, DateTime today) =>
      'L\'utente ha detto a voce una spesa da registrare. Rispondi SOLO con '
      'un oggetto JSON, senza altro testo, con queste chiavi:\n'
      '- "amount": importo in ${displayCurrency.code} come numero (es. 12.5), null se non '
      'detto\n'
      '- "date": giorno della spesa nel formato YYYY-MM-DD (oggi è '
      '${today.year}-${today.month.toString().padLeft(2, '0')}-'
      '${today.day.toString().padLeft(2, '0')}; "ieri", "sabato" ecc. sono '
      'relativi a oggi), null se non detto\n'
      '- "category": la categoria più adatta scelta ESATTAMENTE tra: '
      '${categories.join(', ')}; null se nessuna va bene\n'
      '- "description": descrizione breve in ${l10n.aiLanguageName} (max 5 parole, es. '
      '"Pizza" o "Benzina"), senza importo né data\n'
      '- "merchant": null';

  /// Lancia [OpenAiException] se l'AI non è collegata o non risponde.
  Future<ReceiptData> read(
    String text, {
    required List<String> categories,
    DateTime? now,
  }) async {
    final connection = await _ref.read(assistantConnectionProvider.future);
    if (connection == null) {
      throw OpenAiException(l10n.assistantNotConnected);
    }
    final today = now ?? DateTime.now();
    final prompt = instructions(categories, today);

    final String reply;
    switch (connection) {
      case ApiKeyConnection(:final apiKey):
        final client = _ref.read(openAiClientFactoryProvider)(apiKey);
        try {
          final r = await client.chat(
            model: _ref.read(openAiModelProvider),
            jsonOutput: true,
            messages: [
              {'role': 'system', 'content': prompt},
              {'role': 'user', 'content': text},
            ],
          );
          reply = r['content'] as String? ?? '';
        } finally {
          client.close();
        }
      case ChatGptConnection():
        final token = await _ref
            .read(assistantConnectionProvider.notifier)
            .chatGptAccessToken();
        final model = await _ref
            .read(chatGptModelProvider.notifier)
            .ensureValid();
        final client = _ref.read(responsesClientFactoryProvider)(token);
        try {
          final turn = await client.create(
            model: model,
            instructions: prompt,
            input: [
              {'role': 'user', 'content': text},
            ],
          );
          reply = turn.text;
        } finally {
          client.close();
        }
    }
    return ReceiptData.parse(reply, categories: categories, today: today);
  }
}

final expenseTextReaderProvider = Provider<ExpenseTextReader>(
  ExpenseTextReader.new,
);
