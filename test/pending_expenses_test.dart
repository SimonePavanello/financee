import 'package:financee/domain/pending_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const categories = [
    'Spesa',
    'Ristoranti e bar',
    'Trasporti',
    'Casa',
    'Salute',
    'Altre spese',
  ];
  // Martedì 8 dicembre 2026.
  final today = DateTime(2026, 12, 8, 13);

  ParsedExpense parse(String text) =>
      QuickExpenseParser.parse(text, categories: categories, today: today);

  group('QuickExpenseParser', () {
    test('importo, descrizione, categoria e "ieri"', () {
      final p = parse('12 euro di pizza al ristorante ieri');
      expect(p.amountCents, 1200);
      expect(p.description, 'Pizza ristorante');
      expect(p.category, 'Ristoranti e bar');
      expect(p.date, DateTime(2026, 12, 7));
    });

    test('decimali con virgola, simbolo € e giorno della settimana', () {
      final p = parse('Benzina 45,30 € sabato');
      expect(p.amountCents, 4530);
      expect(p.description, 'Benzina');
      expect(p.category, 'Trasporti');
      expect(p.date, DateTime(2026, 12, 5));
    });

    test('"12 euro e 50" e categoria dal nome', () {
      final p = parse('ho speso 12 euro e 50 in farmacia per la salute');
      expect(p.amountCents, 1250);
      expect(p.category, 'Salute');
      expect(p.date, isNull);
    });

    test('senza importo: solo descrizione', () {
      final p = parse('spesa al supermercato');
      expect(p.amountCents, isNull);
      expect(p.category, 'Spesa');
      expect(p.description, 'Spesa supermercato');
    });

    test('lo stesso giorno della settimana è quello scorso', () {
      expect(parse('5 euro martedì').date, DateTime(2026, 12, 1));
    });

    test('altre valute dette a voce o col simbolo', () {
      final dollari = parse('12 dollari di pizza');
      expect(dollari.amountCents, 1200);
      expect(dollari.description, 'Pizza');

      expect(parse('benzina 45,30 sterline').amountCents, 4530);
      expect(parse('20 franchi al ristorante').description, 'Ristorante');
      expect(parse(r'$12.50 taxi').amountCents, 1250);
      expect(parse('£ 8 caffè').amountCents, 800);
      expect(parse('150 corone svedesi di spesa').description, 'Spesa');
      expect(parse('30 CHF treno').description, 'Treno');
      expect(parse('5 dollari e 20 di pane').amountCents, 520);
    });

    test('preferisce il numero con la valuta', () {
      final p = parse('2 pizze per 18 dollari');
      expect(p.amountCents, 1800);
    });

    test('la valuta non si cerca dentro le parole', () {
      final p = parse('12 eurospin');
      expect(p.amountCents, 1200);
      expect(p.description, 'Eurospin');
    });
  });

  group('PendingExpense', () {
    test('legge il file della coda e salta le voci vuote', () {
      final items = PendingExpense.listFromJson({
        'version': 1,
        'items': [
          {
            'id': 'a',
            'amount': 12.5,
            'description': 'Pizza',
            'date': '2026-12-07',
            'source': 'siri',
          },
          {'text': '3 euro di caffè', 'source': 'google'},
          {'amount': '7,20'},
          {'source': 'siri'},
          'rotto',
        ],
      });
      expect(items, hasLength(3));
      expect(items[0].amountCents, 1250);
      expect(items[0].date, DateTime(2026, 12, 7));
      expect(items[0].source, ExpenseSource.siri);
      expect(items[1].text, '3 euro di caffè');
      expect(items[1].source, ExpenseSource.google);
      expect(items[2].amountCents, 720);
      expect(items[2].source, ExpenseSource.link);

      final back = PendingExpense.fromJson(items[0].toJson());
      expect(back.toJson(), items[0].toJson());
    });
  });
}
