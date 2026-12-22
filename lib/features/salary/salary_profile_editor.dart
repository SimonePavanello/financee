import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/net_salary.dart';
import '../../domain/salary.dart';
import '../../l10n/l10n.dart';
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
      helpText: hire ? l10n.whenHired : l10n.validFromWhen,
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
          ? l10n.between1And100
          : null;
      _municipalError = municipal < 0 || municipal > 100
          ? l10n.between0And1Percent
          : null;
      _inpsError = inpsInvalid ? l10n.between0And15Percent : null;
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
          SectionHeader(
            title: l10n.taxData,
            subtitle: l10n.toEstimateNet,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ItalianRegion?>(
            initialValue: _region,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.regionOfResidence,
              helperText: l10n.forRegionalSurtax,
            ),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.regionNotSetBaseRate),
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
                    labelText: l10n.netMunicipal,
                    helperText: l10n.usuallyBetween,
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
                  decoration: InputDecoration(
                    labelText: l10n.exemptionUpTo,
                    helperText: l10n.optionalFeminine,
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
              labelText: l10n.employeeInps,
              hintText: centsToInput(defaultInpsRate(_contract)),
              helperText:
                  l10n.inpsDefaultHelp(centsToInput(defaultInpsRate(_contract)), _contract == ContractType.apprenticeship ? l10n.apprentices : l10n.mostContracts),
              suffixText: '%',
              errorText: _inpsError,
            ),
          ),
          gap,
          Text(l10n.dependants, style: theme.textTheme.labelLarge),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.dependentSpouse),
            value: _spouse,
            onChanged: (v) => setState(() => _spouse = v),
          ),
          _CounterRow(
            label: l10n.childrenUnder21,
            hint: l10n.childrenUnder21Hint,
            value: _childrenUnder21,
            onChanged: (v) => setState(() => _childrenUnder21 = v),
          ),
          _CounterRow(
            label: l10n.children21To29,
            value: _childrenOver21,
            onChanged: (v) => setState(() => _childrenOver21 = v),
          ),
          _CounterRow(
            label: l10n.otherDependants,
            hint: l10n.parentsGrandparents,
            value: _otherDependents,
            onChanged: (v) => setState(() => _otherDependents = v),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.dependantIncomeLimit,
            style: muted,
          ),
          if (_items.any((i) => i.kind == SalaryItemKind.performanceBonus))
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.detaxedPerformanceBonus),
              subtitle: Text(
                l10n.detaxedPerformanceBonusHelp,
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
            fixed ? l10n.fixedItemsRal : l10n.variablesAndBenefits,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (indexed.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                fixed
                    ? l10n.addFixedItemsHint
                    : l10n.addExtrasHint,
                style: muted,
              ),
            ),
          for (final (i, item) in indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(
                '${formatMoney(item.amountCents)} ${item.frequency.suffix}'
                '${item.frequency == SalaryItemFrequency.yearly ? '' : l10n.amountPerYearSuffix(formatMoney(item.annualCents(_payments)))}',
              ),
              onTap: () => _editItem(i),
              trailing: IconButton(
                tooltip: l10n.deleteItem,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => setState(() => _items.removeAt(i)),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newContractProfile : l10n.editProfile),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'salary-item-add',
        onPressed: () => _editItem(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addItem),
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
                        child: _Total(label: l10n.ralShort, cents: _ralCents),
                      ),
                      Expanded(
                        child: _Total(label: l10n.ratShort, cents: _ratCents),
                      ),
                      Expanded(
                        child: _Total(label: l10n.netPerYearShort, cents: _netCents),
                      ),
                    ],
                  ),
                ),
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(title: l10n.contract),
                      const SizedBox(height: 12),
                      field(
                        _employer,
                        l10n.employer,
                        hint: l10n.employerHint,
                      ),
                      gap,
                      field(
                        _ccnl,
                        l10n.ccnlLabel,
                        hint: l10n.ccnlHint,
                      ),
                      gap,
                      field(
                        _level,
                        l10n.level,
                        hint: l10n.levelHint,
                        maxLength: 30,
                      ),
                      gap,
                      Text(
                        l10n.contractType,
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
                      Text(l10n.monthlyPayments, style: theme.textTheme.labelLarge),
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
                        l10n.monthlyPaymentsHelp,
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
                                labelText: l10n.workingTimePercent,
                                helperText: l10n.fullTimeHelp,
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
                              decoration: InputDecoration(
                                labelText: l10n.hoursPerWeekLabel,
                                helperText: l10n.optionalMasculine,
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
                              label: l10n.validFromLabel,
                              value: formatDate(_validFrom),
                              onTap: () => _pickDate(hire: false),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DateButton(
                              label: l10n.hireDate,
                              value: _hireDate == null
                                  ? l10n.noneFeminine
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
                      field(_note, l10n.notes, hint: l10n.notesHint),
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
                        title: l10n.payItems,
                        subtitle: l10n.grossAsOnPayslip,
                        trailing: IconButton(
                          tooltip: l10n.addItem,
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
                tooltip: l10n.removeDate,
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
            tooltip: l10n.remove,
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
            tooltip: l10n.add,
            onPressed: value >= 10 ? null : () => onChanged(value + 1),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
