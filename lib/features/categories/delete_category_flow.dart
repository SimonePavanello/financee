import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_database.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';

/// Elimina una categoria. Se ha movimenti chiede in quale categoria
/// spostarli, così nessun dato va perso. Restituisce `true` se eliminata.
Future<bool> deleteCategoryFlow(
  BuildContext context,
  WidgetRef ref,
  CategoryEntity category,
) async {
  final db = ref.read(databaseProvider);
  final count = await db.countTransactionsForCategory(category.id);
  if (!context.mounted) return false;

  if (count == 0) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteNamedQ(category.name)),
        content: Text(l10n.categoryHasNoTransactions),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    await db.deleteCategory(category.id);
    return true;
  }

  final all = await db.getCategories();
  final targets = all
      .where((c) => c.type == category.type && c.id != category.id)
      .toList();
  if (!context.mounted) return false;

  if (targets.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cannotDelete),
        content: Text(
          l10n.cannotMoveTransactions(category.name, count, category.type == TxType.income ? l10n.incomeWord : l10n.expensesWord),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
    return false;
  }

  final targetId = await showDialog<int>(
    context: context,
    builder: (_) => _ReassignDialog(
      category: category,
      count: count,
      targets: targets,
    ),
  );
  if (targetId == null) return false;
  await db.deleteCategory(category.id, moveTransactionsTo: targetId);
  return true;
}

class _ReassignDialog extends StatefulWidget {
  const _ReassignDialog({
    required this.category,
    required this.count,
    required this.targets,
  });

  final CategoryEntity category;
  final int count;
  final List<CategoryEntity> targets;

  @override
  State<_ReassignDialog> createState() => _ReassignDialogState();
}

class _ReassignDialogState extends State<_ReassignDialog> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = widget.count;
    return AlertDialog(
      title: Text(l10n.deleteNamedQ(widget.category.name)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              n == 1
                  ? l10n.oneTransactionMoveIt
                  : l10n.transactionsMoveThem(n),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in widget.targets)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: CategoryAvatar.of(c, size: 36),
                      title: Text(c.name),
                      selected: _selected == c.id,
                      trailing: _selected == c.id
                          ? Icon(Icons.check_circle_rounded,
                              color: theme.colorScheme.primary)
                          : null,
                      onTap: () => setState(() => _selected = c.id),
                    ),
                ],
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
          style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
          onPressed:
              _selected == null ? null : () => Navigator.pop(context, _selected),
          child: Text(l10n.moveAndDelete),
        ),
      ],
    );
  }
}
