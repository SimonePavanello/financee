import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../data/models.dart';
import '../../domain/salary.dart';
import '../../providers.dart';

/// Una voce in modifica nell'editor del profilo (non ancora salvata).
class SalaryItemDraft {
  const SalaryItemDraft({
    required this.kind,
    required this.amountCents,
    required this.frequency,
    this.label = '',
  });

  final SalaryItemKind kind;
  final int amountCents;
  final SalaryItemFrequency frequency;
  final String label;

  String get title => label.trim().isEmpty ? kind.label : label.trim();

  /// Importo annuo con [monthlyPayments] mensilità.
  int annualCents(int monthlyPayments) => switch (frequency) {
    SalaryItemFrequency.perPayment => amountCents * monthlyPayments,
    SalaryItemFrequency.monthly => amountCents * 12,
    SalaryItemFrequency.yearly => amountCents,
  };
}

/// Valore dei buoni pasto ricevuti negli ultimi 12 mesi (entrate sul conto
/// dei buoni), per proporlo come voce della RAT.
final mealVouchersLastYearProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final List<TransactionWithCategory> txs = await ref
      .watch(databaseProvider)
      .watchTransactionsBetween(
        DateTime(today.year - 1, today.month, today.day + 1),
        today.add(const Duration(days: 1)),
      )
      .first;
  return txs
      .where((t) => t.isIncome && t.account.kind == AccountKind.mealVoucher)
      .fold<int>(0, (s, t) => s + t.tx.amountCents);
});

/// Apre il foglio per aggiungere o modificare una voce della retribuzione.
Future<SalaryItemDraft?> showSalaryItemSheet(
  BuildContext context, {
  SalaryItemDraft? existing,
}) => showModalBottomSheet<SalaryItemDraft>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => _SalaryItemSheet(existing: existing),
);

class _SalaryItemSheet extends ConsumerStatefulWidget {
  const _SalaryItemSheet({this.existing});

  final SalaryItemDraft? existing;

  @override
  ConsumerState<_SalaryItemSheet> createState() => _SalaryItemSheetState();
}

class _SalaryItemSheetState extends ConsumerState<_SalaryItemSheet> {
  late SalaryItemKind _kind;
  late SalaryItemFrequency _frequency;
  late final TextEditingController _amount;
  late final TextEditingController _label;
  String? _amountError;

  static final _moneyFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        RegExp(r'^\d{0,9}([.,]\d{0,2})?$').hasMatch(newValue.text)
        ? newValue
        : oldValue,
  );

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _kind = e?.kind ?? SalaryItemKind.basePay;
    _frequency = e?.frequency ?? _kind.defaultFrequency;
    _amount = TextEditingController(
      text: e == null ? '' : centsToInput(e.amountCents),
    );
    _label = TextEditingController(text: e?.label ?? '');
  }

  @override
  void dispose() {
    _amount.dispose();
    _label.dispose();
    super.dispose();
  }

  void _selectKind(SalaryItemKind kind) => setState(() {
    _kind = kind;
    // Cambiando voce si propone la sua frequenza abituale.
    if (widget.existing == null) _frequency = kind.defaultFrequency;
  });

  void _save() {
    final cents = parseAmountToCents(_amount.text);
    if (cents == null || cents <= 0) {
      setState(() => _amountError = 'Inserisci un importo maggiore di zero');
      return;
    }
    Navigator.of(context).pop(
      SalaryItemDraft(
        kind: _kind,
        amountCents: cents,
        frequency: _frequency,
        label: _label.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final vouchers = _kind == SalaryItemKind.mealVouchers
        ? ref.watch(mealVouchersLastYearProvider).asData?.value ?? 0
        : 0;

    Widget kindChips(bool fixed) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final k in SalaryItemKind.values)
          if (k.isFixed == fixed)
            ChoiceChip(
              label: Text(k.label),
              selected: _kind == k,
              onSelected: (_) => _selectKind(k),
            ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existing == null ? 'Nuova voce' : 'Modifica voce',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            const _Label('Voci fisse (RAL)'),
            kindChips(true),
            const SizedBox(height: 16),
            const _Label('Variabili e benefit (RAT)'),
            kindChips(false),
            const SizedBox(height: 10),
            Text(_kind.hint, style: muted),
            const SizedBox(height: 20),
            const _Label('Importo lordo'),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [_moneyFormatter],
              decoration: InputDecoration(
                prefixText: '$currencySymbol ',
                hintText: '0,00',
                errorText: _amountError,
              ),
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            if (vouchers > 0) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.restaurant_rounded, size: 18),
                  label: Text(
                    'Usa i buoni ricevuti negli ultimi 12 mesi: '
                    '${formatMoney(vouchers)}',
                  ),
                  onPressed: () => setState(() {
                    _amount.text = centsToInput(vouchers);
                    _frequency = SalaryItemFrequency.yearly;
                    _amountError = null;
                  }),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const _Label('Ogni quanto'),
            SegmentedButton<SalaryItemFrequency>(
              segments: [
                for (final f in SalaryItemFrequency.values)
                  ButtonSegment(value: f, label: Text(f.label)),
              ],
              selected: {_frequency},
              onSelectionChanged: (s) => setState(() => _frequency = s.first),
            ),
            const SizedBox(height: 8),
            Text(switch (_frequency) {
              SalaryItemFrequency.perPayment =>
                'L\'importo di una mensilità: si moltiplica per le '
                    'mensilità (13ª e 14ª comprese).',
              SalaryItemFrequency.monthly =>
                'L\'importo di un mese: si moltiplica per 12.',
              SalaryItemFrequency.yearly => 'Il totale di un anno.',
            }, style: muted),
            const SizedBox(height: 16),
            const _Label('Descrizione (facoltativa)'),
            TextField(
              controller: _label,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: _kind.label,
                counterText: '',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(
                widget.existing == null ? 'Aggiungi voce' : 'Salva voce',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
