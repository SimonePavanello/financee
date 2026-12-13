import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../domain/movements_filter.dart';
import '../../widgets/common.dart';
import '../transactions/transactions_screen.dart';
import 'assistant_providers.dart';
import 'connect_openai_sheet.dart';

/// Apre l'assistente; se OpenAI non è collegato, prima propone di collegarlo.
Future<void> openAssistant(BuildContext context, WidgetRef ref) async {
  if (!ref.read(assistantConnectedProvider)) {
    final ok = await showConnectOpenAiSheet(context);
    if (ok != true || !context.mounted) return;
  }
  await Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const AssistantScreen()));
}

/// Domande proposte quando la conversazione è vuota.
/// Getter: le domande citano la valuta scelta.
List<String> get kSuggestedQuestions => [
  'In cosa ho speso di più questo mese?',
  'Quale mese dell\'ultimo anno ho speso di più, e perché?',
  'Confronta le mie spese di questo mese con la media degli ultimi 6 mesi',
  'Come sto messo coi budget questo mese?',
  'Quali abbonamenti e spese ricorrenti ho?',
  'Dove posso risparmiare ${formatMoney(10000)} al mese?',
  'Posso permettermi una spesa di ${formatMoney(50000)}?',
  'Sto andando bene con i miei obiettivi di risparmio?',
];

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final question = text ?? _input.text;
    if (question.trim().isEmpty) return;
    _input.clear();
    ref.read(assistantChatProvider.notifier).send(question);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(assistantChatProvider);
    final connected = ref.watch(assistantConnectedProvider);
    ref.listen(assistantChatProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length ||
          prev?.busy != next.busy ||
          prev?.partial.length != next.partial.length) {
        _scrollToEnd();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistente'),
        actions: [
          if (chat.messages.isNotEmpty)
            IconButton(
              tooltip: 'Nuova conversazione',
              onPressed: chat.busy
                  ? null
                  : ref.read(assistantChatProvider.notifier).clear,
              icon: const Icon(Icons.add_comment_outlined),
            ),
        ],
      ),
      body: !connected
          ? Center(
              child: EmptyState(
                icon: Icons.link_off_rounded,
                title: 'OpenAI non è collegato',
                message:
                    'Collegalo dalle impostazioni per usare l\'assistente.',
              ),
            )
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: chat.messages.isEmpty
                        ? _Welcome(onAsk: _send)
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount:
                                chat.messages.length + (chat.busy ? 1 : 0),
                            itemBuilder: (context, i) => PageContainer(
                              maxWidth: 760,
                              child: i < chat.messages.length
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _Bubble(message: chat.messages[i]),
                                        for (final a in chat.messages[i].added)
                                          AddedMovementCard(movement: a),
                                        for (final f in chat.messages[i].links)
                                          MovementsLinkButton(filter: f),
                                      ],
                                    )
                                  : chat.partial.isNotEmpty
                                  ? _Bubble(
                                      message: ChatMessage(
                                        ChatRole.assistant,
                                        chat.partial,
                                      ),
                                    )
                                  : AssistantThinking(status: chat.status),
                            ),
                          ),
                  ),
                  PageContainer(
                    maxWidth: 760,
                    child: _Composer(
                      controller: _input,
                      enabled: !chat.busy,
                      onSend: _send,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onAsk});

  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      children: [
        PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 36,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Chiedimi qualcosa sulle tue finanze',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Leggo i tuoi movimenti, conti, obiettivi e debiti per '
                'rispondere e darti consigli. Non sono un consulente '
                'finanziario: verifica sempre le decisioni importanti.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in kSuggestedQuestions)
                    ActionChip(
                      avatar: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                      ),
                      label: Text(q),
                      onPressed: () => onAsk(q),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.role == ChatRole.user;
    final bg = message.isError
        ? scheme.errorContainer
        : isUser
        ? scheme.primary
        : scheme.surfaceContainerHighest;
    final fg = message.isError
        ? scheme.onErrorContainer
        : isUser
        ? scheme.onPrimary
        : scheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
          ),
          child: isUser
              ? Text(
                  message.text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                )
              : SimpleMarkdown(
                  message.text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: fg,
                    height: 1.4,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Movimento registrato dall'assistente, con il pulsante per annullarlo.
class AddedMovementCard extends ConsumerStatefulWidget {
  const AddedMovementCard({super.key, required this.movement});

  final AddedMovement movement;

  @override
  ConsumerState<AddedMovementCard> createState() => _AddedMovementCardState();
}

class _AddedMovementCardState extends ConsumerState<AddedMovementCard> {
  bool _undoing = false;

  Future<void> _undo() async {
    setState(() => _undoing = true);
    try {
      await ref.read(assistantChatProvider.notifier).undo(widget.movement.id);
    } finally {
      if (mounted) setState(() => _undoing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = widget.movement;
    final tx = m.tx;
    final title = m.undone
        ? '${tx.isIncome ? 'Entrata' : 'Spesa'} annullata'
        : '${tx.isIncome ? 'Entrata' : 'Spesa'} aggiunta';
    final details = [
      tx.category.name,
      tx.account.name,
      formatDayHeader(tx.date),
      if (tx.note.isNotEmpty) tx.note,
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
        color: m.undone ? null : scheme.primaryContainer.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Icon(
            m.undone ? Icons.undo_rounded : Icons.check_circle_rounded,
            size: 20,
            color: m.undone ? scheme.onSurfaceVariant : scheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title · ${formatMoney(tx.amountCents)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: m.undone ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  details,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!m.undone)
            TextButton(
              onPressed: _undoing ? null : _undo,
              child: const Text('Annulla'),
            ),
        ],
      ),
    );
  }
}

/// Pulsante "Vedi movimenti": apre la pagina Movimenti con il filtro
/// preparato dall'assistente.
class MovementsLinkButton extends StatelessWidget {
  const MovementsLinkButton({super.key, required this.filter, this.onOpen});

  final MovementsFilter filter;

  /// Cosa fare al tocco; predefinito: apre la pagina sopra quella corrente.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      constraints: const BoxConstraints(maxWidth: 620),
      child: Material(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpen ?? () => openFilteredMovements(context, filter),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: 20,
                  color: scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vedi movimenti',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      Text(
                        filter.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSecondaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AssistantThinking extends StatelessWidget {
  const AssistantThinking({super.key, this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(
            status ?? 'Sto pensando…',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 5,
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
      ),
    );
  }
}

/// Markdown essenziale per le risposte: titoli (#), elenchi (- / * / 1.),
/// **grassetto** e *corsivo*. Basta per le risposte dell'assistente senza
/// aggiungere un pacchetto.
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static final _bullet = RegExp(r'^\s*[-*•]\s+');
  static final _numbered = RegExp(r'^\s*(\d+)[.)]\s+');
  static final _heading = RegExp(r'^\s*#{1,6}\s+');
  static final _inline = RegExp(r'\*\*(.+?)\*\*|__(.+?)__|\*(\S.*?)\*|`(.+?)`');

  List<InlineSpan> _spans(String line, TextStyle? base) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _inline.allMatches(line)) {
      if (m.start > last) {
        spans.add(TextSpan(text: line.substring(last, m.start)));
      }
      if (m.group(1) != null || m.group(2) != null) {
        spans.add(
          TextSpan(
            text: m.group(1) ?? m.group(2),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else if (m.group(3) != null) {
        spans.add(
          TextSpan(
            text: m.group(3),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: m.group(4),
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        );
      }
      last = m.end;
    }
    if (last < line.length) spans.add(TextSpan(text: line.substring(last)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final raw in text.split('\n')) {
      if (raw.trim().isEmpty) {
        children.add(const SizedBox(height: 6));
        continue;
      }
      if (_heading.hasMatch(raw)) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text.rich(
              TextSpan(children: _spans(raw.replaceFirst(_heading, ''), style)),
              style: style?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        );
        continue;
      }
      final bullet = _bullet.firstMatch(raw);
      final numbered = _numbered.firstMatch(raw);
      if (bullet != null || numbered != null) {
        final m = (bullet ?? numbered)!;
        final indent = raw.length - raw.trimLeft().length;
        children.add(
          Padding(
            padding: EdgeInsets.only(left: 4.0 + indent * 4, top: 1, bottom: 1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  child: Text(
                    numbered != null ? '${numbered.group(1)}.' : '•',
                    style: style,
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: _spans(raw.substring(m.end), style)),
                    style: style,
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }
      children.add(
        Text.rich(TextSpan(children: _spans(raw, style)), style: style),
      );
    }
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
