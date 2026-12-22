import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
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
      if (mounted) setState(() => _error = l10n.connectionFailed(e));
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
    _busy == _Busy.apiKey ? l10n.checkingKey : l10n.connectWithKey,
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
                  l10n.connectTheAssistant,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  chatGptSupported
                      ? l10n.connectChatGptIntro
                      : l10n.connectWebIntro,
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
                  title: Text(
                    l10n.acceptDataSentToOpenAi,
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
                          ? l10n.signingIn
                          : l10n.continueWithChatGpt,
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
                    l10n.openAiSignInHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _showApiKey = !_showApiKey),
                    child: Text(
                      _showApiKey
                          ? l10n.hideApiKey
                          : l10n.orUseApiKey,
                    ),
                  ),
                ],
                if (showKey) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(
                      l10n.copyKeyUrl,
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: kOpenAiKeysUrl),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.copiedUrl(kOpenAiKeysUrl)),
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
                      labelText: l10n.apiKey,
                      hintText: 'sk-…',
                      helperText: l10n.apiCostsHelp,
                      errorText: _keyError,
                      errorMaxLines: 4,
                      suffixIcon: IconButton(
                        tooltip: _obscure ? l10n.show : l10n.hide,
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
                l10n.privacy,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.assistantPrivacyPoints,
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
