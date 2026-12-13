import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import 'assistant_providers.dart';
import 'openai_client.dart';

/// Dati letti da uno scontrino. Tutto è facoltativo: l'utente controlla e
/// completa il modulo prima di salvare.
class ReceiptData {
  const ReceiptData({
    this.amountCents,
    this.date,
    this.merchant,
    this.category,
    this.description,
  });

  /// Totale pagato, in centesimi.
  final int? amountCents;

  /// Giorno dello scontrino.
  final DateTime? date;

  /// Nome del negozio.
  final String? merchant;

  /// Una delle categorie proposte, se il modello l'ha riconosciuta.
  final String? category;

  /// Descrizione breve da usare come nota (es. "Spesa Esselunga").
  final String? description;

  bool get isEmpty =>
      amountCents == null &&
      date == null &&
      merchant == null &&
      category == null &&
      description == null;

  /// Interpreta il JSON restituito dal modello. Accetta anche testo attorno
  /// al JSON e importi scritti come stringhe ("12,50").
  static ReceiptData parse(
    String text, {
    required List<String> categories,
    required DateTime today,
  }) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw const OpenAiException('Non sono riuscito a leggere lo scontrino.');
    }
    final Map<Object?, Object?> json;
    try {
      json = jsonDecode(text.substring(start, end + 1)) as Map;
    } catch (_) {
      throw const OpenAiException('Non sono riuscito a leggere lo scontrino.');
    }

    String? str(Object? v) {
      if (v is! String) return null;
      final s = v.trim();
      return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
    }

    int? amount;
    final rawAmount = json['total'] ?? json['amount'];
    if (rawAmount is num && rawAmount > 0) {
      amount = (rawAmount * 100).round();
    } else if (str(rawAmount) case final s?) {
      final c = parseAmountToCents(s);
      if (c != null && c > 0) amount = c;
    }

    DateTime? date;
    if (str(json['date']) case final s?) {
      final d = DateTime.tryParse(s);
      final day = d == null ? null : DateTime(d.year, d.month, d.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      // Niente date future o assurde (lettura sbagliata dell'anno).
      if (day != null &&
          !day.isAfter(todayDay) &&
          day.isAfter(DateTime(today.year - 5))) {
        date = day;
      }
    }

    // La categoria deve essere una di quelle esistenti.
    String? category;
    if (str(json['category']) case final c?) {
      category = categories
          .where((name) => name.toLowerCase() == c.toLowerCase())
          .firstOrNull;
    }

    String? cut(String? s, int max) =>
        s == null || s.length <= max ? s : s.substring(0, max).trim();

    return ReceiptData(
      amountCents: amount,
      date: date,
      merchant: cut(str(json['merchant']), 60),
      category: category,
      description: cut(str(json['description']), 80),
    );
  }
}

/// Legge uno scontrino da una foto con l'AI collegata (piano ChatGPT o
/// chiave API). La foto viene inviata a OpenAI solo per questa lettura.
class ReceiptScanner {
  ReceiptScanner(this._ref);

  final Ref _ref;

  static String instructions(List<String> categories, DateTime today) =>
      'Leggi la foto di uno scontrino o di una ricevuta e rispondi SOLO con '
      'un oggetto JSON, senza altro testo, con queste chiavi:\n'
      '- "total": totale pagato in ${displayCurrency.code} come numero (es. 23.45), null se '
      'non leggibile\n'
      '- "date": data dello scontrino nel formato YYYY-MM-DD, null se non '
      'leggibile (oggi è ${today.year}-${today.month.toString().padLeft(2, '0')}'
      '-${today.day.toString().padLeft(2, '0')})\n'
      '- "merchant": nome del negozio, null se non leggibile\n'
      '- "category": la categoria più adatta scelta ESATTAMENTE tra: '
      '${categories.join(', ')}; null se nessuna va bene\n'
      '- "description": descrizione breve in italiano (max 6 parole), per '
      'esempio "Spesa Esselunga" o "Cena Pizzeria Da Mario"\n'
      'Se la foto non è uno scontrino, restituisci tutti i valori null.';

  Future<ReceiptData> scan(
    Uint8List image, {
    required String mimeType,
    required List<String> categories,
  }) async {
    final connection = await _ref.read(assistantConnectionProvider.future);
    if (connection == null) {
      throw const OpenAiException(
        'Collega prima l\'assistente AI nelle impostazioni.',
      );
    }
    final today = DateTime.now();
    final prompt = instructions(categories, today);
    final dataUrl = 'data:$mimeType;base64,${base64Encode(image)}';

    final String text;
    switch (connection) {
      case ApiKeyConnection(:final apiKey):
        final client = _ref.read(openAiClientFactoryProvider)(apiKey);
        try {
          final reply = await client.chat(
            model: _ref.read(openAiModelProvider),
            jsonOutput: true,
            messages: [
              {'role': 'system', 'content': prompt},
              {
                'role': 'user',
                'content': [
                  {'type': 'text', 'text': 'Ecco lo scontrino.'},
                  {
                    'type': 'image_url',
                    'image_url': {'url': dataUrl},
                  },
                ],
              },
            ],
          );
          text = reply['content'] as String? ?? '';
        } finally {
          client.close();
        }
      case ChatGptConnection():
        final notifier = _ref.read(assistantConnectionProvider.notifier);
        final token = await notifier.chatGptAccessToken();
        final model = await _ref
            .read(chatGptModelProvider.notifier)
            .ensureValid();
        final client = _ref.read(responsesClientFactoryProvider)(token);
        try {
          final turn = await client.create(
            model: model,
            instructions: prompt,
            input: [
              {
                'role': 'user',
                'content': [
                  {'type': 'input_text', 'text': 'Ecco lo scontrino.'},
                  {'type': 'input_image', 'image_url': dataUrl},
                ],
              },
            ],
          );
          text = turn.text;
        } finally {
          client.close();
        }
    }

    final data = ReceiptData.parse(text, categories: categories, today: today);
    if (data.isEmpty) {
      throw const OpenAiException(
        'Non ho trovato uno scontrino leggibile nella foto. Riprova con '
        'una foto più nitida e dritta.',
      );
    }
    return data;
  }
}

final receiptScannerProvider = Provider<ReceiptScanner>(ReceiptScanner.new);
