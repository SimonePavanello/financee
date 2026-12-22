import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

/// Elenco delle valute selezionabili, con un esempio di importo formattato.
class CurrencyList extends StatelessWidget {
  const CurrencyList({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppCurrency selected;
  final ValueChanged<AppCurrency> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RadioGroup<AppCurrency>(
      groupValue: selected,
      onChanged: (c) {
        if (c != null) onSelected(c);
      },
      child: Column(
        children: [
          for (final c in kCurrencies)
            RadioListTile<AppCurrency>(
              value: c,
              title: Text(capitalize(c.displayName)),
              subtitle: Text(c.code),
              secondary: Text(
                c.symbol,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
        ],
      ),
    );
  }
}

/// Foglio con l'elenco delle valute: restituisce quella toccata.
Future<AppCurrency?> showCurrencyPicker(
  BuildContext context,
  AppCurrency current,
) => showModalBottomSheet<AppCurrency>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.7,
    maxChildSize: 0.95,
    builder: (context, controller) => ListView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
          child: SectionHeader(
            title: l10n.currency,
            subtitle: l10n.savedAmountsNotConverted,
          ),
        ),
        CurrencyList(
          selected: current,
          onSelected: (c) => Navigator.pop(context, c),
        ),
      ],
    ),
  ),
);

/// Scheda delle impostazioni per cambiare valuta.
class CurrencySettingsCard extends ConsumerWidget {
  const CurrencySettingsCard({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final current = ref.read(currencyProvider);
    final picked = await showCurrencyPicker(context, current);
    if (picked == null || picked == current || !context.mounted) return;
    ref.read(currencyProvider.notifier).set(picked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.currencySet(picked.displayName, picked.code)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: l10n.currency,
              subtitle: l10n.howAmountsAreShown,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.currency_exchange_rounded),
            title: Text('${capitalize(currency.displayName)} (${currency.code})'),
            subtitle: Text(l10n.exampleAmount(formatMoney(124050))),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _change(context, ref),
          ),
        ],
      ),
    );
  }
}
