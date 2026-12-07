import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'assistant_providers.dart';
import 'chatgpt_logo.dart';
import 'assistant_screen.dart';
import 'connect_openai_sheet.dart';

/// Scheda delle impostazioni per l'assistente AI (facoltativo).
class AssistantSettingsCard extends ConsumerWidget {
  const AssistantSettingsCard({super.key});

  /// Modello per la chiave API: suggeriti o scritto a mano.
  Future<void> _chooseApiModel(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(
      text: ref.read(openAiModelProvider),
    );
    final model = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modello OpenAI'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in kSuggestedOpenAiModels)
                  ActionChip(
                    label: Text(m),
                    onPressed: () => Navigator.pop(context, m),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Oppure scrivi il nome del modello',
              ),
              onSubmitted: (v) => Navigator.pop(context, v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Salva'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (model != null) ref.read(openAiModelProvider.notifier).set(model);
  }

  /// Modello per il piano ChatGPT: quelli che il piano offre.
  Future<void> _chooseChatGptModel(BuildContext context, WidgetRef ref) async {
    final model = await showDialog<String>(
      context: context,
      builder: (context) => const _ChatGptModelDialog(),
    );
    if (model != null) ref.read(chatGptModelProvider.notifier).set(model);
  }

  Future<void> _disconnect(
    BuildContext context,
    WidgetRef ref, {
    required bool chatGpt,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scollegare l\'assistente?'),
        content: Text(
          chatGpt
              ? 'Esci dall\'account ChatGPT su questo dispositivo: l\'accesso '
                    'viene revocato e la conversazione in corso chiusa.'
              : 'La chiave API viene cancellata da questo dispositivo e la '
                    'conversazione in corso chiusa. La chiave resta valida su '
                    'OpenAI: se non ti serve più, revocala dalla dashboard.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Scollega'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(assistantConnectionProvider.notifier).disconnect();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(assistantConnectionProvider).asData?.value;
    final chatGpt = connection is ChatGptConnection ? connection : null;

    final String subtitle;
    if (chatGpt != null) {
      final who = chatGpt.session.email ?? 'account ChatGPT';
      final plan = chatGpt.session.planType;
      subtitle =
          'Collegato con ChatGPT: $who'
          '${plan == null ? '' : ' (${_planLabel(plan)})'}';
    } else if (connection is ApiKeyConnection) {
      subtitle = 'Collegato con una chiave API OpenAI';
    } else {
      subtitle = 'Facoltativo: fai domande sui tuoi movimenti con ChatGPT';
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(title: 'Assistente AI', subtitle: subtitle),
          ),
          const SizedBox(height: 8),
          if (connection == null)
            ListTile(
              leading: const ChatGptLogo(),
              title: Text(
                ref.watch(chatGptLoginSupportedProvider)
                    ? 'Collega ChatGPT'
                    : 'Collega OpenAI',
              ),
              subtitle: Text(
                ref.watch(chatGptLoginSupportedProvider)
                    ? 'Con il tuo abbonamento Go o Plus, oppure una chiave API'
                    : 'Con una chiave API. I dati partono solo quando fai una domanda',
              ),
              onTap: () => showConnectOpenAiSheet(context),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: const Text('Apri l\'assistente'),
              subtitle: const Text(
                'Chiedi dove spendi di più, consigli, se puoi permetterti '
                'una spesa. A voce: tieni premuto + e scorri verso l\'alto.',
              ),
              onTap: () => openAssistant(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.memory_rounded),
              title: const Text('Modello'),
              subtitle: Text(
                chatGpt != null
                    ? ref.watch(chatGptModelProvider) ??
                          'Scelto automaticamente'
                    : ref.watch(openAiModelProvider),
              ),
              onTap: () => chatGpt != null
                  ? _chooseChatGptModel(context, ref)
                  : _chooseApiModel(context, ref),
            ),
            ListTile(
              leading: const Icon(
                Icons.link_off_rounded,
                color: AppColors.expense,
              ),
              title: Text(
                chatGpt != null ? 'Esci da ChatGPT' : 'Scollega OpenAI',
                style: const TextStyle(color: AppColors.expense),
              ),
              subtitle: Text(
                chatGpt != null
                    ? 'Revoca l\'accesso e cancella i token da questo dispositivo'
                    : 'Cancella la chiave da questo dispositivo',
              ),
              onTap: () => _disconnect(context, ref, chatGpt: chatGpt != null),
            ),
          ],
        ],
      ),
    );
  }

  static String _planLabel(String plan) => switch (plan.toLowerCase()) {
    'go' => 'Go',
    'plus' => 'Plus',
    'pro' => 'Pro',
    'business' || 'team' => 'Business',
    'enterprise' => 'Enterprise',
    'free' => 'Free',
    _ => plan,
  };
}

class _ChatGptModelDialog extends ConsumerStatefulWidget {
  const _ChatGptModelDialog();

  @override
  ConsumerState<_ChatGptModelDialog> createState() =>
      _ChatGptModelDialogState();
}

class _ChatGptModelDialogState extends ConsumerState<_ChatGptModelDialog> {
  late final _controller = TextEditingController(
    text: ref.read(chatGptModelProvider) ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final models = ref.watch(chatGptModelsProvider);
    final current = ref.watch(chatGptModelProvider);
    Widget message(String text) =>
        Padding(padding: const EdgeInsets.all(24), child: Text(text));
    return AlertDialog(
      title: const Text('Modello ChatGPT'),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: models.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => message('$e'),
                data: (list) => list.isEmpty
                    ? message('OpenAI non ha restituito un elenco di modelli.')
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final m in list)
                            ListTile(
                              leading: Icon(
                                m == current
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                              ),
                              title: Text(m),
                              onTap: () => Navigator.pop(context, m),
                            ),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: TextField(
                controller: _controller,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Oppure scrivi il nome del modello',
                ),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Salva'),
        ),
      ],
    );
  }
}
