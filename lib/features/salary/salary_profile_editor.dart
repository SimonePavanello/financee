import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/net_salary.dart';
import '../../domain/salary.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import 'salary_item_sheet.dart';

/// Apre l'editor di un profilo contrattuale. Con [existing] lo modifica; con
/// [copyFrom] ne crea uno nuovo partendo da quello (es. dopo un aumento).
/// Restituisce l'id del profilo salvato.
Future<int?> openSalaryProfileEditor(
  BuildContext context, {
  SalarySummary? existing,
  SalarySummary? copyFrom,
}) => Navigator.of(context).push<int>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) =>
        SalaryProfileEditorScreen(existing: existing, copyFrom: copyFrom),
  ),
);

class SalaryProfileEditorScreen extends ConsumerStatefulWidget {
  const SalaryProfileEditorScreen({super.key, this.existing, this.copyFrom});

  final SalarySummary? existing;
  final SalarySummary? copyFrom;

  @override
  ConsumerState<SalaryProfileEditorScreen> createState() =>
      _SalaryProfileEditorScreenState();
}

class _SalaryProfileEditorScreenState
    extends ConsumerState<SalaryProfileEditorScreen> {
  late final TextEditingController _employer;
  late final TextEditingController _ccnl;
  late final TextEditingController _level;
  late final TextEditingController _partTime;
  late final TextEditingController _hours;
  late final TextEditingController _note;
  late ContractType _contract;
  late int _payments;
  DateTime? _hireDate;
  late DateTime _validFrom;
  late List<SalaryItemDraft> _items;
  ItalianRegion? _region;
  late final TextEditingController _municipalRate;
  late final TextEditingController _municipalExemption;
  late final TextEditingController _inpsRate;
  late bool _spouse;
  late int _childrenUnder21;
  late int _childrenOver21;
  late int _otherDependents;
  late bool _premiumSubstitute;
  String? _partTimeError;
  String? _municipalError;
  String? _inpsError;
  bool _saving = false;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final source = widget.existing ?? widget.copyFrom;
    final p = source?.profile;
    final now = DateTime.now();
    _employer = TextEditingController(text: p?.employer ?? '');
    _ccnl = TextEditingController(text: p?.ccnl ?? '');
    _level = TextEditingController(text: p?.level ?? '');
    _partTime = TextEditingController(text: '${p?.partTimePercent ?? 100}');
    _hours = TextEditingController(text: p?.weeklyHours?.toString() ?? '');
    _note = TextEditingController(text: widget.existing?.profile.note ?? '');
    _contract = p?.contractType ?? ContractType.permanent;
    _payments = p?.monthlyPayments ?? 13;
    _hireDate = p?.hireDate;
    // Un profilo copiato vale da oggi; uno nuovo dal primo del mese.
    _validFrom =
        widget.existing?.validFrom ??
        (widget.copyFrom != null
            ? DateTime(now.year, now.month, now.day)
            : DateTime(now.year, now.month));
    _region = p?.taxRegion;
    _municipalRate = TextEditingController(
      text: centsToInput(p?.municipalRate ?? 80),
    );
    final exemption = p?.municipalExemptionCents ?? 0;
    _municipalExemption = TextEditingController(
      text: exemption == 0 ? '' : centsToInput(exemption),
    );
    _inpsRate = TextEditingController(
      text: p?.employeeInpsRate == null ? '' : centsToInput(p!.employeeInpsRate!),
    );
    _spouse = p?.spouseDependent ?? false;
    _childrenUnder21 = p?.childrenUnder21 ?? 0;
    _childrenOver21 = p?.childrenOver21 ?? 0;
    _otherDependents = p?.otherDependents ?? 0;
    _premiumSubstitute = p?.performanceBonusSubstitute ?? true;
    _items = [
      for (final i in source?.items ?? const <SalaryItemEntity>[])
        SalaryItemDraft(
          kind: i.kind,
          amountCents: i.amountCents,
          frequency: i.frequency,
          label: i.label,
        ),
    ];
  }

  @override
  void dispose() {
    _employer.dispose();
    _ccnl.dispose();
    _level.dispose();
    _partTime.dispose();
    _hours.dispose();
    _note.dispose();
    _municipalRate.dispose();
    _municipalExemption.dispose();
    _inpsRate.dispose();
    super.dispose();
  }

  int get _ralCents => _items
      .where((i) => i.kind.isFixed)
      .fold(0, (s, i) => s + i.annualCents(_payments));

  int get _ratCents => _items.fold(0, (s, i) => s + i.annualCents(_payments));

  /// Contributi INPS scritti, o `null` se il campo è vuoto (quelli del tipo
  /// di contratto).
  int? get _inpsInput =>
      _inpsRate.text.trim().isEmpty ? null : parseAmountToCents(_inpsRate.text);

  /// Netto annuo stimato con i dati inseriti finora.
  int get _netCents {
    final profile = SalaryProfileEntity(
      id: 0,
      employer: '',
      ccnl: '',
      level: '',
      contractType: _contract,
      monthlyPayments: _payments,
      partTimePercent: 100,
      validFrom: _validFrom,
      note: '',
      createdAt: _validFrom,
      taxRegion: _region,
      municipalRate: parseAmountToCents(_municipalRate.text) ?? 0,
      municipalExemptionCents:
          parseAmountToCents(_municipalExemption.text) ?? 0,
      employeeInpsRate: _inpsInput,
      spouseDependent: _spouse,
      childrenUnder21: _childrenUnder21,
      childrenOver21: _childrenOver21,
      otherDependents: _otherDependents,
      performanceBonusSubstitute: _premiumSubstitute,
    );
    final summary = SalarySummary(
      profile: profile,
      items: [
        for (final (n, i) in _items.indexed)
          SalaryItemEntity(
            id: n,
            profileId: 0,
            kind: i.kind,
            label: i.label,
            amountCents: i.amountCents,
            frequency: i.frequency,
            sortOrder: n,
          ),
      ],
    );
    return NetSalaryEstimate.compute(
      summary,
      TaxSituation.fromProfile(profile),
    ).netCents;
  }

  Future<void> _pickDate({required bool hire}) async {
    final now = DateTime.now();
    final initial = hire ? _hireDate ?? now : _validFrom;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1960),
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: hire ? 'Quando sei stato assunto?' : 'Da quando vale?',
    );
    if (picked == null) return;
    setState(() => hire ? _hireDate = picked : _validFrom = picked);
  }

  Future<void> _editItem([int? index]) async {
    final draft = await showSalaryItemSheet(
      context,
      existing: index == null ? null : _items[index],
    );
    if (draft == null || !mounted) return;
    setState(() {
      if (index == null) {
        _items.add(draft);
        // Le voci fisse prima dei benefit, nell'ordine delle voci.
        _items.sort((a, b) => a.kind.index.compareTo(b.kind.index));
      } else {
        _items[index] = draft;
      }
    });
  }

  Future<void> _save() async {
    final partTime = int.tryParse(_partTime.text.trim());
    final municipal = parseAmountToCents(_municipalRate.text) ?? -1;
    final inps = _inpsInput;
    final inpsInvalid =
        _inpsRate.text.trim().isNotEmpty && (inps == null || inps > 1500);
    setState(() {
      _partTimeError = partTime == null || partTime < 1 || partTime > 100
          ? 'Tra 1 e 100'
          : null;
      _municipalError = municipal < 0 || municipal > 100
          ? 'Tra 0 e 1%'
          : null;
      _inpsError = inpsInvalid ? 'Tra 0 e 15%' : null;
    });
    if (_partTimeError != null ||
        _municipalError != null ||
        _inpsError != null) {
      return;
    }
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final id = await ref.read(databaseProvider).saveSalaryProfile(
      SalaryProfilesCompanion(
        employer: Value(_employer.text.trim()),
        ccnl: Value(_ccnl.text.trim()),
        level: Value(_level.text.trim()),
        contractType: Value(_contract),
        monthlyPayments: Value(_payments),
        partTimePercent: Value(partTime!),
        weeklyHours: Value(int.tryParse(_hours.text.trim())),
        hireDate: Value(_hireDate),
        validFrom: Value(_validFrom),
        note: Value(_note.text.trim()),
        taxRegion: Value(_region),
        municipalRate: Value(municipal),
        municipalExemptionCents: Value(
          parseAmountToCents(_municipalExemption.text) ?? 0,
        ),
        employeeInpsRate: Value(inps),
        spouseDependent: Value(_spouse),
        childrenUnder21: Value(_childrenUnder21),
        childrenOver21: Value(_childrenOver21),
        otherDependents: Value(_otherDependents),
        performanceBonusSubstitute: Value(_premiumSubstitute),
      ),
      [
        for (final i in _items)
          SalaryItemsCompanion.insert(
            profileId: 0,
            kind: i.kind,
            label: Value(i.label),
            amountCents: i.amountCents,
            frequency: i.frequency,
          ),
      ],
      id: widget.existing?.id,
    );
    navigator.pop(id);
  }

  Widget _taxCard(ThemeData theme, TextStyle? muted) {
    const gap = SizedBox(height: 16);
    void refresh(String _) => setState(() {});
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Dati fiscali',
            subtitle: 'Per stimare il netto in busta paga',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ItalianRegion?>(
            initialValue: _region,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Regione di residenza',
              helperText: 'Per l\'addizionale regionale',
            ),
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('Non indicata (aliquota base 1,23%)'),
              ),
              for (final r in sortedRegions)
                DropdownMenuItem(value: r, child: Text(r.label)),
            ],
            onChanged: (r) => setState(() => _region = r),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _municipalRate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: refresh,
                  decoration: InputDecoration(
                    labelText: 'Addizionale comunale',
                    helperText: 'Di solito tra 0 e 0,8%',
                    suffixText: '%',
                    errorText: _municipalError,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _municipalExemption,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: refresh,
                  decoration: const InputDecoration(
                    labelText: 'Esenzione fino a',
                    helperText: 'Facoltativa',
                    suffixText: '€',
                  ),
                ),
              ),
            ],
          ),
          gap,
          TextField(
            controller: _inpsRate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: refresh,
            decoration: InputDecoration(
              labelText: 'Contributi INPS a tuo carico',
              hintText: centsToInput(defaultInpsRate(_contract)),
              helperText:
                  'Vuoto = ${centsToInput(defaultInpsRate(_contract))}% '
                  '(${_contract == ContractType.apprenticeship ? 'apprendisti' : 'la maggior parte dei contratti'})',
              suffixText: '%',
              errorText: _inpsError,
            ),
          ),
          gap,
          Text('Familiari a carico', style: theme.textTheme.labelLarge),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Coniuge a carico'),
            value: _spouse,
            onChanged: (v) => setState(() => _spouse = v),
          ),
          _CounterRow(
            label: 'Figli sotto i 21 anni',
            hint: 'Niente detrazione (c\'è l\'assegno unico), ma alzano la '
                'soglia dei fringe benefit',
            value: _childrenUnder21,
            onChanged: (v) => setState(() => _childrenUnder21 = v),
          ),
          _CounterRow(
            label: 'Figli dai 21 ai 29 anni',
            value: _childrenOver21,
            onChanged: (v) => setState(() => _childrenOver21 = v),
          ),
          _CounterRow(
            label: 'Altri familiari',
            hint: 'Genitori o nonni conviventi',
            value: _otherDependents,
            onChanged: (v) => setState(() => _otherDependents = v),
          ),
          const SizedBox(height: 6),
          Text(
            'A carico: reddito fino a 2.840,51 € all\'anno (4.000 € per i '
            'figli fino a 24 anni).',
            style: muted,
          ),
          if (_items.any((i) => i.kind == SalaryItemKind.performanceBonus))
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Premio di risultato detassato'),
              subtitle: const Text(
                'Imposta sostitutiva dell\'1% fino a 5.000 €, se c\'è '
                'l\'accordo aziendale',
              ),
              value: _premiumSubstitute,
              onChanged: (v) => setState(() => _premiumSubstitute = v),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const gap = SizedBox(height: 16);

    Widget field(
      TextEditingController c,
      String label, {
      String? hint,
      int maxLength = 60,
    }) => TextField(
      controller: c,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
      ),
    );

    Widget itemsSection(bool fixed) {
      final indexed = [
        for (final (i, item) in _items.indexed)
          if (item.kind.isFixed == fixed) (i, item),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            fixed ? 'Voci fisse (RAL)' : 'Variabili e benefit',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (indexed.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                fixed
                    ? 'Aggiungi paga base, contingenza, superminimo…'
                    : 'Bonus, premi, buoni pasto, welfare, benefit…',
                style: muted,
              ),
            ),
          for (final (i, item) in indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(
                '${formatMoney(item.amountCents)} ${item.frequency.suffix}'
                '${item.frequency == SalaryItemFrequency.yearly ? '' : ' · ${formatMoney(item.annualCents(_payments))} all\'anno'}',
              ),
              onTap: () => _editItem(i),
              trailing: IconButton(
                tooltip: 'Elimina voce',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => setState(() => _items.removeAt(i)),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Nuovo profilo contrattuale' : 'Modifica profilo'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Salva'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'salary-item-add',
        onPressed: () => _editItem(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Aggiungi voce'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
        children: [
          PageContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  color: AppColors.indigo.withValues(alpha: 0.08),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Total(label: 'RAL', cents: _ralCents),
                      ),
                      Expanded(
                        child: _Total(label: 'RAT', cents: _ratCents),
                      ),
                      Expanded(
                        child: _Total(label: 'Netto/anno', cents: _netCents),
                      ),
                    ],
                  ),
                ),
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(title: 'Contratto'),
                      const SizedBox(height: 12),
                      field(
                        _employer,
                        'Datore di lavoro',
                        hint: 'Es. Rossi S.p.A.',
                      ),
                      gap,
                      field(
                        _ccnl,
                        'CCNL',
                        hint: 'Es. Commercio, Metalmeccanici',
                      ),
                      gap,
                      field(
                        _level,
                        'Livello',
                        hint: 'Es. 3°, C2, Quadro',
                        maxLength: 30,
                      ),
                      gap,
                      Text(
                        'Tipo di contratto',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in ContractType.values)
                            ChoiceChip(
                              label: Text(c.label),
                              selected: _contract == c,
                              onSelected: (_) => setState(() => _contract = c),
                            ),
                        ],
                      ),
                      gap,
                      Text('Mensilità', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final n in kMonthlyPaymentOptions)
                            ChoiceChip(
                              label: Text('$n'),
                              selected: _payments == n,
                              onSelected: (_) => setState(() => _payments = n),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '13 con la tredicesima, 14 con anche la '
                        'quattordicesima.',
                        style: muted,
                      ),
                      gap,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _partTime,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                labelText: 'Orario (%)',
                                helperText: '100 = tempo pieno',
                                suffixText: '%',
                                errorText: _partTimeError,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _hours,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Ore a settimana',
                                helperText: 'Facoltativo',
                              ),
                            ),
                          ),
                        ],
                      ),
                      gap,
                      Row(
                        children: [
                          Expanded(
                            child: _DateButton(
                              label: 'In vigore dal',
                              value: formatDate(_validFrom),
                              onTap: () => _pickDate(hire: false),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DateButton(
                              label: 'Assunzione',
                              value: _hireDate == null
                                  ? 'Nessuna'
                                  : formatDate(_hireDate!),
                              onTap: () => _pickDate(hire: true),
                              onClear: _hireDate == null
                                  ? null
                                  : () => setState(() => _hireDate = null),
                            ),
                          ),
                        ],
                      ),
                      gap,
                      field(_note, 'Note', hint: 'Es. Passaggio al 2° livello'),
                    ],
                  ),
                ),
                gap,
                _taxCard(theme, muted),
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: 'Voci della retribuzione',
                        subtitle: 'Importi lordi, come in busta paga',
                        trailing: IconButton(
                          tooltip: 'Aggiungi voce',
                          onPressed: () => _editItem(),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      itemsSection(true),
                      const Divider(height: 24),
                      itemsSection(false),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.cents});

  final String label;
  final int cents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatMoney(cents),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.event_rounded, size: 18),
                label: Text(value),
              ),
            ),
            if (onClear != null)
              IconButton(
                tooltip: 'Togli la data',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
      ],
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyLarge),
                if (hint != null)
                  Text(
                    hint!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Togli',
            onPressed: value == 0 ? null : () => onChanged(value - 1),
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Aggiungi',
            onPressed: value >= 10 ? null : () => onChanged(value + 1),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
