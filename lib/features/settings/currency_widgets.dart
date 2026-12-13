import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency.dart';
import '../../core/utils/formatters.dart';
import '../../providers.dart';
import '../../widgets/app_logo.dart';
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
              title: Text(capitalize(c.name)),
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

/// Primo setup: si sceglie la valuta prima di entrare nell'app.
class CurrencySetupScreen extends ConsumerStatefulWidget {
  const CurrencySetupScreen({super.key});

  @override
  ConsumerState<CurrencySetupScreen> createState() =>
      _CurrencySetupScreenState();
}

class _CurrencySetupScreenState extends ConsumerState<CurrencySetupScreen> {
  AppCurrency? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selected ??= suggestedCurrency(
      WidgetsBinding.instance.platformDispatcher.locale
          .toLanguageTag()
          .replaceAll('-', '_'),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
                children: [
                  PageContainer(
                    maxWidth: 560,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: AppLogo(size: 64)),
                        const SizedBox(height: 20),
                        Text(
                          'Benvenuto in Financee',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'In che valuta tieni i conti? Potrai cambiarla '
                          'quando vuoi dalle impostazioni.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppCard(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: CurrencyList(
                            selected: selected,
                            onSelected: (c) => setState(() => _selected = c),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: PageContainer(
                maxWidth: 560,
                child: GradientButton(
                  label: 'Inizia con ${selected.code}',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () =>
                      ref.read(currencyProvider.notifier).set(selected),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scheda delle impostazioni per cambiare valuta.
class CurrencySettingsCard extends ConsumerWidget {
  const CurrencySettingsCard({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final current = ref.read(currencyProvider);
    final picked = await showModalBottomSheet<AppCurrency>(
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
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: SectionHeader(
                title: 'Valuta',
                subtitle: 'Gli importi già salvati non vengono convertiti',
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
    if (picked == null || picked == current || !context.mounted) return;
    ref.read(currencyProvider.notifier).set(picked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Valuta impostata: ${picked.name} (${picked.code})'),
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SectionHeader(
              title: 'Valuta',
              subtitle: 'Come vengono mostrati tutti gli importi',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.currency_exchange_rounded),
            title: Text('${capitalize(currency.name)} (${currency.code})'),
            subtitle: Text('Esempio: ${formatMoney(124050)}'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _change(context, ref),
          ),
        ],
      ),
    );
  }
}
