import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/movements_filter.dart';
import '../transactions/transactions_screen.dart';
import 'assistant_providers.dart';
import 'assistant_screen.dart';
import 'connect_openai_sheet.dart';

/// Apre l'assistente vocale in una scheda flottante sopra la schermata
/// corrente: ascolta la domanda, la manda all'assistente e mostra la risposta
/// senza cambiare scheda. Se OpenAI non è collegato, prima propone di
/// collegarlo.
Future<void> openVoiceAssistant(BuildContext context, WidgetRef ref) async {
  if (!ref.read(assistantConnectedProvider)) {
    final ok = await showConnectOpenAiSheet(context);
    if (ok != true || !context.mounted) return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (_) => const VoiceAssistantSheet(),
  );
}

/// Riconoscimento vocale, astratto per poterlo sostituire nei test.
abstract class VoiceRecognizer {
  /// Inizia ad ascoltare. Restituisce false se il riconoscimento vocale non è
  /// disponibile (permesso negato, nessun servizio sul dispositivo…).
  Future<bool> start({
    required void Function(String words, bool isFinal) onResult,
    required void Function(bool listening) onListening,
    required void Function() onDone,
    required void Function(String message) onError,
  });

  /// Smette di ascoltare e consegna il risultato finale.
  Future<void> stop();

  /// Smette di ascoltare senza consegnare nulla.
  Future<void> cancel();
}

final voiceRecognizerProvider = Provider<VoiceRecognizer>(
  (ref) => SpeechToTextRecognizer(),
);

/// [VoiceRecognizer] con il riconoscimento vocale del sistema (Google su
/// Android, Apple su iOS) tramite speech_to_text, in italiano.
class SpeechToTextRecognizer implements VoiceRecognizer {
  final _speech = SpeechToText();
  static String? _localeId;

  void Function(bool listening)? _onListening;
  void Function()? _onDone;
  void Function(String message)? _onError;

  @override
  Future<bool> start({
    required void Function(String words, bool isFinal) onResult,
    required void Function(bool listening) onListening,
    required void Function() onDone,
    required void Function(String message) onError,
  }) async {
    _onListening = onListening;
    _onDone = onDone;
    _onError = onError;
    // speech_to_text è un singleton che registra i listener solo alla prima
    // initialize: li reimpostiamo a ogni ascolto.
    _speech.statusListener = _status;
    _speech.errorListener = _error;
    final bool ok;
    try {
      ok = await _speech.initialize(onStatus: _status, onError: _error);
    } catch (_) {
      return false;
    }
    if (!ok) return false;
    _localeId ??= await _italianLocale();
    await _speech.listen(
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 3),
      ),
    );
    return true;
  }

  Future<String?> _italianLocale() async {
    try {
      final system = await _speech.systemLocale();
      if (system != null && system.localeId.toLowerCase().startsWith('it')) {
        return system.localeId;
      }
      final locales = await _speech.locales();
      for (final l in locales) {
        if (l.localeId.toLowerCase().startsWith('it')) return l.localeId;
      }
      return system?.localeId;
    } catch (_) {
      return null;
    }
  }

  void _status(String status) {
    if (status == SpeechToText.doneStatus) {
      _onDone?.call();
    } else {
      _onListening?.call(status == SpeechToText.listeningStatus);
    }
  }

  void _error(SpeechRecognitionError error) {
    _onError?.call(voiceErrorMessage(error.errorMsg));
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}

/// Messaggio in italiano per i codici di errore del riconoscimento vocale.
String voiceErrorMessage(String code) {
  switch (code) {
    case 'error_no_match':
    case 'error_speech_timeout':
      return 'Non ho sentito nulla. Tocca il microfono e riprova.';
    case 'error_permission':
    case 'error_insufficient_permissions':
      return 'Serve il permesso del microfono: attivalo nelle impostazioni '
          'del telefono.';
    case 'error_network':
    case 'error_network_timeout':
    case 'error_server':
    case 'error_server_disconnected':
      return 'Il riconoscimento vocale non è raggiungibile. Controlla la '
          'connessione.';
    case 'error_busy':
    case 'error_recognizer_busy':
      return 'Il microfono è occupato. Riprova tra un attimo.';
    case 'error_language_not_supported':
    case 'error_language_unavailable':
      return 'L\'italiano non è disponibile per la dettatura su questo '
          'dispositivo.';
    default:
      return 'Non sono riuscito a capire. Riprova o scrivi la domanda.';
  }
}

/// Esempio mostrato mentre l'assistente ascolta.
const kVoiceExample = '«Quanto ho speso al ristorante questo mese?»';

class VoiceAssistantSheet extends ConsumerStatefulWidget {
  const VoiceAssistantSheet({super.key});

  @override
  ConsumerState<VoiceAssistantSheet> createState() =>
      _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends ConsumerState<VoiceAssistantSheet>
    with SingleTickerProviderStateMixin {
  late final VoiceRecognizer _voice = ref.read(voiceRecognizerProvider);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  final _input = TextEditingController();
  final _scroll = ScrollController();

  bool _listening = false;
  bool _voiceAvailable = true;
  bool _typing = false;
  String _heard = '';
  String? _error;

  /// Ultima domanda inviata da questa scheda.
  String? _question;

  /// Numero di messaggi nella chat quando è partita la domanda: la risposta è
  /// il primo messaggio dell'assistente dopo questo indice.
  int _askedAt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  @override
  void dispose() {
    if (_listening) _voice.cancel();
    _pulse.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _setListening(bool value) {
    if (!mounted || value == _listening) return;
    setState(() => _listening = value);
    value ? _pulse.repeat(reverse: true) : _pulse.stop();
  }

  Future<void> _listen() async {
    if (ref.read(assistantChatProvider).busy) return;
    setState(() {
      _heard = '';
      _error = null;
      _typing = false;
    });
    var delivered = false;
    final ok = await _voice.start(
      onResult: (words, isFinal) {
        if (!mounted || delivered) return;
        setState(() => _heard = words);
        if (isFinal) {
          delivered = true;
          _setListening(false);
          _ask(words);
        }
      },
      onListening: _setListening,
      onDone: () {
        _setListening(false);
        // Fine dell'ascolto senza risultato finale: usiamo il parziale.
        if (!delivered && mounted && _heard.trim().isNotEmpty) {
          delivered = true;
          _ask(_heard);
        }
      },
      onError: (message) {
        if (!mounted) return;
        _setListening(false);
        setState(() => _error = message);
      },
    );
    if (!mounted) return;
    if (ok) {
      _setListening(true);
    } else {
      setState(() {
        _voiceAvailable = false;
        _typing = true;
        _error =
            'Il riconoscimento vocale non è disponibile: scrivi la '
            'domanda.';
      });
    }
  }

  void _ask(String text) {
    final question = text.trim();
    if (question.isEmpty) {
      setState(() => _error = voiceErrorMessage('error_no_match'));
      return;
    }
    final chat = ref.read(assistantChatProvider);
    if (chat.busy) return;
    setState(() {
      _question = question;
      _askedAt = chat.messages.length;
      _error = null;
      _heard = '';
    });
    _input.clear();
    ref.read(assistantChatProvider.notifier).send(question);
  }

  void _micPressed() {
    if (_listening) {
      _voice.stop();
    } else {
      _listen();
    }
  }

  void _openFullChat() {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute(builder: (_) => const AssistantScreen()));
  }

  /// Chiude la scheda e apre i movimenti filtrati sopra la schermata sotto.
  void _openMovements(MovementsFilter filter) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute(
        builder: (_) => TransactionsScreen(initialFilter: filter),
      ),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chat = ref.watch(assistantChatProvider);
    ref.listen(assistantChatProvider, (prev, next) {
      if (prev?.partial.length != next.partial.length ||
          prev?.messages.length != next.messages.length) {
        _scrollToEnd();
      }
      // Se l'assistente fa una domanda (es. "Da quale conto?") riapre
      // subito il microfono per la risposta.
      if (prev?.busy == true &&
          !next.busy &&
          _question != null &&
          !_typing &&
          _voiceAvailable &&
          next.messages.isNotEmpty) {
        final last = next.messages.last;
        if (!last.isError && last.text.trim().endsWith('?')) _listen();
      }
    });

    ChatMessage? answer;
    if (_question != null) {
      for (var i = _askedAt; i < chat.messages.length; i++) {
        if (chat.messages[i].role == ChatRole.assistant) {
          answer = chat.messages[i];
          break;
        }
      }
    }
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        12,
        12,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
          child: Material(
            elevation: 8,
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Assistente',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Apri la chat completa',
                        onPressed: _openFullChat,
                        icon: const Icon(Icons.open_in_full_rounded, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Chiudi',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: _question == null
                        ? _Prompt(
                            heard: _heard,
                            listening: _listening,
                            typing: _typing,
                          )
                        : _Exchange(
                            question: _question!,
                            answer: answer,
                            partial: chat.busy ? chat.partial : '',
                            busy: chat.busy,
                            status: chat.status,
                            heard: _listening ? _heard : '',
                            onOpenMovements: _openMovements,
                          ),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  child: _typing
                      ? _TextComposer(
                          controller: _input,
                          enabled: !chat.busy,
                          onSend: _ask,
                          onMic: _voiceAvailable ? _listen : null,
                        )
                      : Row(
                          children: [
                            const SizedBox(width: 48),
                            Expanded(
                              child: Center(
                                child: _MicButton(
                                  listening: _listening,
                                  enabled: !chat.busy,
                                  pulse: _pulse,
                                  onPressed: _micPressed,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Scrivi la domanda',
                              onPressed: () {
                                if (_listening) _voice.cancel();
                                _setListening(false);
                                setState(() => _typing = true);
                              },
                              icon: const Icon(Icons.keyboard_outlined),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Prima della domanda: cosa sta sentendo, o un esempio.
class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.heard,
    required this.listening,
    required this.typing,
  });

  final String heard;
  final bool listening;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    if (heard.isNotEmpty) {
      return Text(
        heard,
        style: theme.textTheme.titleLarge?.copyWith(height: 1.3),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          typing
              ? 'Scrivi la tua domanda'
              : listening
              ? 'Ti ascolto…'
              : 'Tocca il microfono e fai una domanda',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Per esempio: $kVoiceExample',
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
      ],
    );
  }
}

/// Domanda e risposta (in streaming mentre arriva).
class _Exchange extends StatelessWidget {
  const _Exchange({
    required this.question,
    required this.answer,
    required this.partial,
    required this.busy,
    required this.status,
    required this.heard,
    required this.onOpenMovements,
  });

  final String question;
  final ChatMessage? answer;
  final String partial;
  final bool busy;
  final String? status;

  /// Nuova domanda che si sta dettando, mostrata sotto la risposta.
  final String heard;

  final ValueChanged<MovementsFilter> onOpenMovements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.45);
    final text = answer?.text ?? partial;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: theme.textTheme.titleMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 12),
        for (final a in answer?.added ?? const <AddedMovement>[])
          AddedMovementCard(movement: a),
        if (answer?.added.isNotEmpty ?? false) const SizedBox(height: 8),
        if (text.isNotEmpty)
          SimpleMarkdown(
            text,
            style: answer?.isError == true
                ? body?.copyWith(color: scheme.error)
                : body,
          )
        else if (busy)
          AssistantThinking(status: status),
        if (answer?.links.isNotEmpty ?? false) const SizedBox(height: 8),
        for (final f in answer?.links ?? const <MovementsFilter>[])
          MovementsLinkButton(filter: f, onOpen: () => onOpenMovements(f)),
        if (heard.isNotEmpty) ...[
          const Divider(height: 28),
          Text(heard, style: theme.textTheme.titleMedium),
        ],
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.listening,
    required this.enabled,
    required this.pulse,
    required this.onPressed,
  });

  final bool listening;
  final bool enabled;
  final Animation<double> pulse;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, child) => Container(
        padding: EdgeInsets.all(listening ? 4 + 8 * pulse.value : 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: listening
              ? scheme.primary.withValues(alpha: 0.18)
              : Colors.transparent,
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: 64,
        child: IconButton.filled(
          tooltip: listening ? 'Ho finito' : 'Parla',
          onPressed: enabled ? onPressed : null,
          icon: Icon(
            listening ? Icons.stop_rounded : Icons.mic_rounded,
            size: 30,
          ),
        ),
      ),
    );
  }
}

class _TextComposer extends StatelessWidget {
  const _TextComposer({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.onMic,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSend;
  final VoidCallback? onMic;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onMic != null)
          IconButton(
            tooltip: 'Parla',
            onPressed: enabled ? onMic : null,
            icon: const Icon(Icons.mic_none_rounded),
          ),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Fai una domanda…',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
            ),
            onSubmitted: onSend,
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: 'Invia',
          onPressed: enabled ? () => onSend(controller.text) : null,
          icon: const Icon(Icons.arrow_upward_rounded),
        ),
      ],
    );
  }
}
