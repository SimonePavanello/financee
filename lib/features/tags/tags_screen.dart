import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../domain/movements_filter.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../transactions/transactions_screen.dart';
import 'tag_widgets.dart';

/// Apre la gestione delle etichette (dalle impostazioni).
Future<void> openTags(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TagsScreen()),
    );

class TagsScreen extends ConsumerWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(tagsProvider);
    final usage = ref.watch(tagUsageProvider).asData?.value ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('Etichette')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-tag',
        onPressed: () => showTagEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuova etichetta'),
      ),
      body: tags.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e),
        data: (all) => all.isEmpty
            ? const Center(
                child: EmptyState(
                  icon: Icons.sell_outlined,
                  title: 'Nessuna etichetta',
                  message: 'Le etichette raggruppano movimenti di categorie '
                      'diverse, come "Vacanza Sardegna" o "Lavori casa". '
                      'Creane una qui o direttamente da un movimento.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                children: [
                  PageContainer(
                    maxWidth: 720,
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          for (final (i, t) in all.indexed) ...[
                            if (i > 0) const Divider(indent: 56),
                            ListTile(
                              leading: Icon(
                                Icons.sell_rounded,
                                color: Color(t.color),
                              ),
                              title: Text(t.name),
                              subtitle: Text(
                                plural(usage[t.id] ?? 0, 'movimento', 'movimenti'),
                              ),
                              trailing: IconButton(
                                tooltip: 'Modifica',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    showTagEditor(context, existing: t),
                              ),
                              onTap: () => openFilteredMovements(
                                context,
                                MovementsFilter(tag: t),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
