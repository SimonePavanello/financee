import 'package:financee/features/assistant/assistant_providers.dart';
import 'package:financee/features/assistant/voice_assistant_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Riconoscimento vocale finto: i test decidono cosa "sente".
class _FakeVoice implements VoiceRecognizer {
  _FakeVoice({this.available = true});

  final bool available;
  int starts = 0;
  void Function(String words, bool isFinal)? onResult;
  void Function(bool listening)? onListening;
  void Function()? onDone;
  void Function(String message)? onError;

  @override
  Future<bool> start({
    required void Function(String words, bool isFinal) onResult,
    required void Function(bool listening) onListening,
    required void Function() onDone,
    required void Function(String message) onError,
  }) async {
    starts++;
    this.onResult = onResult;
    this.onListening = onListening;
    this.onDone = onDone;
    this.onError = onError;
    return available;
  }

  @override
  Future<void> stop() async => onDone?.call();

  @override
  Future<void> cancel() async {}
}

/// Chat finta: risponde subito con un testo fisso.
class _FakeChat extends AssistantChatNotifier {
  final asked = <String>[];
  String reply = 'Hai speso **120 €** al bar.';

  @override
  Future<void> send(String text) async {
    asked.add(text);
    state = AssistantChatState(messages: state.messages, busy: true);
    await Future<void>.delayed(Duration.zero);
    state = AssistantChatState(
      messages: [
        ...state.messages,
        ChatMessage(ChatRole.user, text),
        ChatMessage(ChatRole.assistant, reply),
      ],
    );
  }
}

void main() {
  late _FakeVoice voice;
  late _FakeChat chat;

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          voiceRecognizerProvider.overrideWithValue(voice),
          assistantChatProvider.overrideWith(() => chat = _FakeChat()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: Center(child: Text('Dashboard'))),
        ),
      ),
    );
    final context = tester.element(find.text('Dashboard'));
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const VoiceAssistantSheet(),
    );
    // Il microfono pulsa finché ascolta: niente pumpAndSettle qui.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('ascolta, manda la domanda e mostra la risposta sopra la '
      'schermata corrente', (tester) async {
    voice = _FakeVoice();
    await pump(tester);
    expect(voice.starts, 1);

    voice.onListening!(true);
    await tester.pump();
    expect(find.text('Ti ascolto…'), findsOneWidget);

    voice.onResult!('quanto ho speso al bar', false);
    await tester.pump();
    expect(find.text('quanto ho speso al bar'), findsOneWidget);
    expect(chat.asked, isEmpty);

    voice.onResult!('quanto ho speso al bar questo mese', true);
    await tester.pumpAndSettle();
    expect(chat.asked, ['quanto ho speso al bar questo mese']);
    expect(find.textContaining('120 €', findRichText: true), findsOneWidget);
    // La schermata sotto resta quella di prima.
    expect(find.text('Dashboard', skipOffstage: false), findsOneWidget);
  });

  testWidgets('se l\'assistente fa una domanda riapre il microfono', (
    tester,
  ) async {
    voice = _FakeVoice();
    await pump(tester);
    chat.reply = 'Da quale conto? Conto principale o Revolut?';
    voice.onResult!('aggiungi una spesa di 12 euro per la pizza', true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Da quale conto'), findsOneWidget);
    expect(voice.starts, 2);
  });

  testWidgets('se finisce senza risultato finale usa il parziale', (
    tester,
  ) async {
    voice = _FakeVoice();
    await pump(tester);
    voice.onResult!('spese di novembre', false);
    voice.onDone!();
    await tester.pumpAndSettle();
    expect(chat.asked, ['spese di novembre']);
  });

  testWidgets('errore del microfono mostrato in italiano', (tester) async {
    voice = _FakeVoice();
    await pump(tester);
    voice.onError!(voiceErrorMessage('error_no_match'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Non ho sentito nulla'), findsOneWidget);
    expect(chat.asked, isEmpty);
  });

  testWidgets('senza riconoscimento vocale si può scrivere', (tester) async {
    voice = _FakeVoice(available: false);
    await pump(tester);
    expect(find.textContaining('non è disponibile'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Dove posso risparmiare?');
    await tester.tap(find.byTooltip('Invia'));
    await tester.pumpAndSettle();
    expect(chat.asked, ['Dove posso risparmiare?']);
  });
}
