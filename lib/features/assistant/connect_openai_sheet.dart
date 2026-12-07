import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'assistant_providers.dart';
import 'chatgpt_logo.dart';
import 'openai_client.dart';

const kOpenAiKeysUrl = 'https://platform.openai.com/api-keys';

/// Apre il foglio per collegare l'assistente. Restituisce `true` se collegato.
Future<bool?> showConnectOpenAiSheet(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ConnectOpenAiSheet(),
    );

class ConnectOpenAiSheet extends ConsumerStatefulWidget {
  const ConnectOpenAiSheet({super.key});

  @override
  ConsumerState<ConnectOpenAiSheet> createState() => _ConnectOpenAiSheetState();
}

enum _Busy { none, chatGpt, apiKey }

class _ConnectOpenAiSheetState extends ConsumerState<ConnectOpenAiSheet> {
  final _controller = TextEditingController();
  bool _accepted = false;
  _Busy _busy = _Busy.none;
  bool _obscure = true;
  bool _showApiKey = false;
  String? _error;
  String? _keyError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _idle => _busy == _Busy.none;

  bool get _canSubmitKey =>
      _idle && _accepted && _controller.text.trim().length >= 20;

  Future<void> _run(_Busy kind, Future<void> Function() action) async {
    setState(() {
      _busy = kind;
      _error = null;
      _keyError = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context, true);
    } on OpenAiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (kind == _Busy.apiKey) {
          _keyError = e.message;
        } else {
          _error = e.message;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Collegamento non riuscito: $e');
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  void _connectChatGpt() => _run(
    _Busy.chatGpt,
    ref.read(assistantConnectionProvider.notifier).connectChatGpt,
  );

  void _connectApiKey() => _run(
    _Busy.apiKey,
    () => ref
        .read(assistantConnectionProvider.notifier)
        .connectApiKey(_controller.text),
  );

  Widget _spinner() => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );

  Widget _keyIcon() =>
      _busy == _Busy.apiKey ? _spinner() : const Icon(Icons.key_rounded);

  Widget _keyLabel() => Text(
    _busy == _Busy.apiKey ? 'Verifico la chiave…' : 'Collega con la chiave',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final chatGptSupported = ref.watch(chatGptLoginSupportedProvider);
    final showKey = _showApiKey || !chatGptSupported;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Collega l\'assistente',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  chatGptSupported
                      ? 'Accedi con il tuo account ChatGPT: le domande usano '
                            'il tuo abbonamento (Go, Plus, Pro o Business), '
                            'senza costi in più.'
                      : 'Sul web si usa una chiave API di OpenAI; "Continua '
                            'con ChatGPT" è disponibile nell\'app per '
                            'telefono.',
                  style: muted,
                ),
                const SizedBox(height: 16),
                _PrivacyBox(),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _accepted,
                  onChanged: _idle
                      ? (v) => setState(() => _accepted = v ?? false)
                      : null,
                  title: const Text(
                    'Accetto che i miei dati finanziari vengano inviati a OpenAI',
                  ),
                ),
                if (chatGptSupported) ...[
                  const SizedBox(height: 4),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _idle && _accepted ? _connectChatGpt : null,
                    icon: _busy == _Busy.chatGpt
                        ? _spinner()
                        : const ChatGptLogo(size: 20),
                    label: Text(
                      _busy == _Busy.chatGpt
                          ? 'Accesso in corso…'
                          : 'Continua con ChatGPT',
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    'Si apre la pagina di accesso di OpenAI. Puoi fissare un '
                    'limite settimanale per Financee in ChatGPT, '
                    'Impostazioni > Utilizzo.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _showApiKey = !_showApiKey),
                    child: Text(
                      _showApiKey
                          ? 'Nascondi la chiave API'
                          : 'Oppure usa una chiave API (a consumo)',
                    ),
                  ),
                ],
                if (showKey) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text(
                      'Copia l\'indirizzo per creare la chiave',
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: kOpenAiKeysUrl),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copiato: $kOpenAiKeysUrl'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    obscureText: _obscure,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Chiave API',
                      hintText: 'sk-…',
                      helperText: 'I costi vanno sul tuo account API OpenAI',
                      errorText: _keyError,
                      errorMaxLines: 4,
                      suffixIcon: IconButton(
                        tooltip: _obscure ? 'Mostra' : 'Nascondi',
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onChanged: (_) => setState(() => _keyError = null),
                    onSubmitted: (_) => _canSubmitKey ? _connectApiKey() : null,
                  ),
                  const SizedBox(height: 12),
                  if (chatGptSupported)
                    OutlinedButton.icon(
                      onPressed: _canSubmitKey ? _connectApiKey : null,
                      icon: _keyIcon(),
                      label: _keyLabel(),
                    )
                  else
                    FilledButton.icon(
                      onPressed: _canSubmitKey ? _connectApiKey : null,
                      icon: _keyIcon(),
                      label: _keyLabel(),
                    ),
                  if (!chatGptSupported && _error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Privacy',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '• Quando fai una domanda, i tuoi movimenti (date, importi, '
            'categorie, descrizioni), conti, obiettivi e debiti vengono '
            'inviati a OpenAI per rispondere.\n'
            '• Chiave e accesso restano nel portachiavi di questo dispositivo '
            'e non finiscono nei backup.\n'
            '• Le conversazioni non vengono salvate nell\'app e chiediamo a '
            'OpenAI di non conservarle.\n'
            '• Puoi scollegare l\'assistente quando vuoi dalle impostazioni.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
