import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/debts.dart';
import '../../domain/recurring_expenses.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import '../transactions/transaction_form_screen.dart' show AccountPicker;
import 'recurring_service.dart';

/// Apre l'editor di una spesa ricorrente. Restituisce l'id della spesa
/// salvata.
Future<int?> showRecurringExpenseEditor(
  BuildContext context, {
  RecurringExpenseEntity? existing,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => RecurringExpenseEditorSheet(existing: existing),
);

class RecurringExpenseEditorSheet extends ConsumerStatefulWidget {
  const RecurringExpenseEditorSheet({super.key, this.existing});

  final RecurringExpenseEntity? existing;

  @override
  ConsumerState<RecurringExpenseEditorSheet> createState() =>
      _RecurringExpenseEditorSheetState();
}

class _RecurringExpenseEditorSheetState
    extends ConsumerState<RecurringExpenseEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _amount;
  int? _categoryId;
  int? _accountId;
  late RecurrenceFrequency _frequency;
  late DateTime _start;
  DateTime? _end;
  late bool _autoRecord;
  int? _reminder;
  int? _debtId;
  bool _includePast = false;
  String? _nameError;
  String? _amountError;
  String? _categoryError;
  String? _endError;
  bool _saving = false;

  bool get _isNew => widget.existing == null;

  static final _moneyFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        RegExp(r'^\d{0,9}([.,]\d{0,2})?$').hasMatch(newValue.text)
        ? newValue
        : oldValue,
  );

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _amount = TextEditingController(
      text: e == null ? '' : centsToInput(e.amountCents),
    );
    _categoryId = e?.categoryId;
    _accountId = e?.accountId;
    _frequency = e?.frequency ?? RecurrenceFrequency.monthly;
    _start = e?.startDate ?? _today;
    _end = e?.endDate;
    _autoRecord = e?.autoRecord ?? false;
    _reminder = e?.reminderDaysBefore;
    _debtId = e?.debtId;
  }

  /// Collega il debito [debt] (`null` per scollegare). Per un debito a rate
  /// senza importo scritto propone la rata.
  void _selectDebt(DebtSummary? debt) => setState(() {
    _debtId = debt?.id;
    if (debt != null && debt.isInstallments && _amount.text.trim().isEmpty) {
      _amount.text = centsToInput(debt.installmentCents);
      _amountError = null;
    }
  });

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Scadenze già passate (prima di oggi) dalla data di inizio.
  int get _pastCount {
    if (!_start.isBefore(_today)) return 0;
    final yesterday = DateTime(_today.year, _today.month, _today.day - 1);
    return RecurrenceRule(
      start: _start,
      frequency: _frequency,
      end: _end,
    ).between(_start, yesterday).length;
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Prima scadenza',
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _end ?? DateTime(_start.year + 1, _start.month, _start.day),
      firstDate: _start,
      lastDate: DateTime(2100),
      helpText: 'Ultima scadenza entro il',
    );
    if (picked != null) {
      setState(() {
        _end = picked;
        _endError = null;
      });
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final amount = parseAmountToCents(_amount.text);
    final accounts = ref.read(accountsProvider).asData?.value ?? const [];
    final accountId =
        _accountId ??
        accounts.where((a) => a.kind == AccountKind.standard).firstOrNull?.id ??
        accounts.firstOrNull?.id;
    setState(() {
      _nameError = name.isEmpty ? 'Scrivi una descrizione' : null;
      _amountError = amount == null || amount <= 0
          ? 'Inserisci un importo maggiore di zero'
          : null;
      _categoryError = _categoryId == null ? 'Scegli una categoria' : null;
      _endError = _end != null && _end!.isBefore(_start)
          ? 'La fine non può essere prima dell\'inizio'
          : null;
    });
    if (_nameError != null ||
        _amountError != null ||
        _categoryError != null ||
        _endError != null ||
        accountId == null) {
      return;
    }

    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reminderChanged =
        _reminder != null && _reminder != widget.existing?.reminderDaysBefore;
    final int id;
    if (_isNew) {
      final yesterday = DateTime(_today.year, _today.month, _today.day - 1);
      id = await db.createRecurringExpense(
        name: name,
        amountCents: amount!,
        categoryId: _categoryId!,
        accountId: accountId,
        frequency: _frequency,
        startDate: _start,
        endDate: _end,
        autoRecord: _autoRecord,
        reminderDaysBefore: _reminder,
        // Senza "registra anche le passate" le scadenze prima di oggi si
        // considerano già pagate.
        lastHandledDate: _start.isBefore(_today) && !_includePast
            ? yesterday
            : null,
        debtId: _debtId,
      );
    } else {
      id = widget.existing!.id;
      await db.updateRecurringExpense(
        widget.existing!.copyWith(
          name: name,
          amountCents: amount,
          categoryId: _categoryId,
          accountId: accountId,
          frequency: _frequency,
          startDate: _start,
          endDate: Value(_end),
          autoRecord: _autoRecord,
          reminderDaysBefore: Value(_reminder),
          debtId: Value(_debtId),
        ),
      );
    }
    if (_autoRecord) await runRecurringAutoRecord(ref, messenger);
    if (reminderChanged && recurringRemindersSupported) {
      final granted = await ref
          .read(recurringReminderSchedulerProvider)
          .requestPermission();
      if (!granted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Notifiche non consentite: attivale nelle impostazioni del '
              'telefono per ricevere il promemoria.',
            ),
          ),
        );
      }
    }
    navigator.pop(id);
  }

  Future<void> _delete() async {
    final e = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminare "${e.name}"?'),
        content: const Text(
          'Non verranno più create spese per le prossime scadenze. Le spese '
          'già registrate restano tra i movimenti.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final navigator = Navigator.of(context);
    await ref.read(databaseProvider).deleteRecurringExpense(e.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final categories = (ref.watch(categoriesProvider).asData?.value ?? const [])
        .where((c) => c.type == TxType.expense)
        .toList();
    final accounts = ref.watch(accountsProvider).asData?.value ?? const [];
    final balances =
        ref.watch(accountBalancesProvider).asData?.value ?? const {};
    final accountId =
        _accountId ??
        accounts.where((a) => a.kind == AccountKind.standard).firstOrNull?.id ??
        accounts.firstOrNull?.id;
    final allDebts = ref.watch(debtsProvider).asData?.value ?? const [];
    // I debiti da saldare, più quello già collegato anche se saldato.
    final debts = [
      for (final d in allDebts)
        if (!d.isPaidOff || d.id == _debtId) d,
    ];
    final linkedDebt = debts.where((d) => d.id == _debtId).firstOrNull;
    final pastCount = _isNew ? _pastCount : 0;
    final next = RecurrenceRule(
      start: _start,
      frequency: _frequency,
      end: _end,
    ).firstOnOrAfter(_today);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isNew ? 'Nuova spesa ricorrente' : 'Modifica spesa ricorrente',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Descrizione'),
            TextField(
              controller: _name,
              autofocus: _isNew,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Es. Affitto, Bolletta luce, Netflix',
                errorText: _nameError,
                counterText: '',
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 16),
            const _Label('Importo'),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [_moneyFormatter],
              decoration: InputDecoration(
                hintText: '0,00',
                prefixText: '$currencySymbol ',
                errorText: _amountError,
                helperText:
                    'L\'importo previsto: confermando una scadenza puoi '
                    'cambiarlo (es. una bolletta più alta).',
                helperMaxLines: 2,
              ),
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            const SizedBox(height: 20),
            const _Label('Categoria'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    avatar: Icon(
                      categoryIcon(c.iconKey),
                      size: 18,
                      color: Color(c.color),
                    ),
                    label: Text(c.name),
                    selected: c.id == _categoryId,
                    onSelected: (_) => setState(() {
                      _categoryId = c.id;
                      _categoryError = null;
                    }),
                  ),
              ],
            ),
            if (_categoryError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _categoryError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            if (accounts.length > 1) ...[
              const SizedBox(height: 20),
              const _Label('Conto'),
              AccountPicker(
                accounts: accounts,
                balances: balances,
                selectedId: accountId,
                onSelected: (id) => setState(() => _accountId = id),
              ),
            ],
            if (debts.isNotEmpty) ...[
              const SizedBox(height: 20),
              const _Label('Debito collegato'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Nessuno'),
                    selected: linkedDebt == null,
                    onSelected: (_) => _selectDebt(null),
                  ),
                  for (final d in debts)
                    ChoiceChip(
                      avatar: Icon(
                        categoryIcon(d.debt.iconKey),
                        size: 18,
                        color: Color(d.debt.color),
                      ),
                      label: Text(d.debt.name),
                      selected: d.id == _debtId,
                      onSelected: (_) => _selectDebt(d),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                linkedDebt == null
                    ? 'Se è la rata di un prestito o un rimborso, collegala: '
                          'ogni scadenza registrata riduce il debito.'
                    : linkedDebt.isPaidOff
                    ? '${linkedDebt.debt.name} è saldato: non ci sono più '
                          'scadenze.'
                    : 'Ogni scadenza registrata è un pagamento di '
                          '${linkedDebt.debt.name} (restano '
                          '${ref.watch(balancesHiddenProvider) ? kHiddenAmount : formatMoney(linkedDebt.remainingCents)}). '
                          'Quando è saldato, le scadenze si fermano da sole.',
                style: muted,
              ),
            ],
            const SizedBox(height: 20),
            const _Label('Frequenza'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in RecurrenceFrequency.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: f == _frequency,
                    onSelected: (_) => setState(() => _frequency = f),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Label('Prima scadenza'),
                      OutlinedButton.icon(
                        onPressed: _pickStart,
                        icon: const Icon(Icons.event_rounded),
                        label: Text(formatDate(_start)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Label('Fine (facoltativa)'),
                      if (_end == null)
                        OutlinedButton.icon(
                          onPressed: _pickEnd,
                          icon: const Icon(Icons.event_busy_rounded),
                          label: const Text('Nessuna'),
                        )
                      else
                        InputChip(
                          label: Text(formatDate(_end!)),
                          onPressed: _pickEnd,
                          onDeleted: () => setState(() {
                            _end = null;
                            _endError = null;
                          }),
                          deleteButtonTooltipMessage: 'Togli la fine',
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _endError ??
                  (next == null
                      ? 'Nessuna scadenza da oggi in poi.'
                      : 'Prossima scadenza: ${formatWeekday(next)} '
                            '${formatDate(next)}.'),
              style: _endError == null
                  ? muted
                  : theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
            if (pastCount > 0) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _includePast,
                onChanged: (v) => setState(() => _includePast = v),
                title: Text(
                  pastCount == 1
                      ? 'Registra anche la scadenza passata'
                      : 'Registra anche le $pastCount scadenze passate',
                ),
                subtitle: const Text(
                  'Se le hai già inserite tra i movimenti lascialo spento.',
                ),
              ),
            ],
            const SizedBox(height: 20),
            const _Label('Alla scadenza'),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Chiedi conferma'),
                  icon: Icon(Icons.touch_app_rounded),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Registra da sola'),
                  icon: Icon(Icons.bolt_rounded),
                ),
              ],
              selected: {_autoRecord},
              onSelectionChanged: (s) => setState(() => _autoRecord = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _autoRecord
                  ? 'La spesa viene aggiunta ai movimenti da sola, il giorno '
                        'della scadenza (o alla prima apertura dell\'app dopo).'
                  : 'La scadenza compare tra quelle da confermare: la '
                        'registri con un tocco, cambiando l\'importo se serve, '
                        'o la salti.',
              style: muted,
            ),
            const SizedBox(height: 20),
            const _Label('Promemoria'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Nessuno'),
                  selected: _reminder == null,
                  onSelected: (_) => setState(() => _reminder = null),
                ),
                for (final days in kReminderOptions)
                  ChoiceChip(
                    label: Text(reminderLabel(days)),
                    selected: _reminder == days,
                    onSelected: (_) => setState(() => _reminder = days),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              recurringRemindersSupported
                  ? 'Una notifica alle $kReminderHour del mattino.'
                  : 'Le notifiche arrivano sull\'app per Android e iPhone.',
              style: muted,
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: _isNew ? 'Crea spesa ricorrente' : 'Salva modifiche',
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _save,
            ),
            if (!_isNew) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: AppColors.expense),
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Elimina spesa ricorrente'),
              ),
            ],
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
