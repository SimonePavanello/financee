import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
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
        title: Text(l10n.openAiModel),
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
              decoration: InputDecoration(
                labelText: l10n.orTypeModelName,
              ),
              onSubmitted: (v) => Navigator.pop(context, v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.save),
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
        title: Text(l10n.disconnectAssistantQ),
        content: Text(
          chatGpt
              ? l10n.disconnectChatGptMessage
              : l10n.disconnectApiKeyMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.disconnect),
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
      final who = chatGpt.session.email ?? l10n.chatGptAccount;
      final plan = chatGpt.session.planType;
      subtitle =
          l10n.connectedWithChatGpt(who, plan == null ? '' : ' (${_planLabel(plan)})');
    } else if (connection is ApiKeyConnection) {
      subtitle = l10n.connectedWithApiKey;
    } else {
      subtitle = l10n.assistantOptional;
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(title: l10n.aiAssistant, subtitle: subtitle),
          ),
          const SizedBox(height: 8),
          if (connection == null)
            ListTile(
              leading: const ChatGptLogo(),
              title: Text(
                ref.watch(chatGptLoginSupportedProvider)
                    ? l10n.connectChatGpt
                    : l10n.connectOpenAi,
              ),
              subtitle: Text(
                ref.watch(chatGptLoginSupportedProvider)
                    ? l10n.connectChatGptSubtitle
                    : l10n.connectOpenAiSubtitle,
              ),
              onTap: () => showConnectOpenAiSheet(context),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: Text(l10n.openAssistant),
              subtitle: Text(
                l10n.openAssistantSubtitle,
              ),
              onTap: () => openAssistant(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.memory_rounded),
              title: Text(l10n.model),
              subtitle: Text(
                chatGpt != null
                    ? ref.watch(chatGptModelProvider) ??
                          l10n.chosenAutomatically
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
                chatGpt != null ? l10n.signOutChatGpt : l10n.disconnectOpenAi,
                style: const TextStyle(color: AppColors.expense),
              ),
              subtitle: Text(
                chatGpt != null
                    ? l10n.revokeAccessSubtitle
                    : l10n.deleteKeySubtitle,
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
      title: Text(l10n.chatGptModel),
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
                    ? message(l10n.openAiNoModels)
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
                decoration: InputDecoration(
                  labelText: l10n.orTypeModelName,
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
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
