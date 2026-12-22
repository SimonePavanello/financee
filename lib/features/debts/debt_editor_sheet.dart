import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/category_style.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/common.dart';

/// Apre l'editor di un debito. Restituisce l'id del debito salvato.
Future<int?> showDebtEditor(BuildContext context, {DebtEntity? existing}) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => DebtEditorSheet(existing: existing),
    );

class DebtEditorSheet extends ConsumerStatefulWidget {
  const DebtEditorSheet({super.key, this.existing});

  final DebtEntity? existing;

  @override
  ConsumerState<DebtEditorSheet> createState() => _DebtEditorSheetState();
}

class _DebtEditorSheetState extends ConsumerState<DebtEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _installment;
  late final TextEditingController _count;
  late final TextEditingController _paidBefore;
  late DebtKind _kind;
  late String _iconKey;
  late int _color;
  String? _nameError;
  String? _amountError;
  String? _installmentError;
  String? _countError;
  String? _paidBeforeError;
  bool _saving = false;

  bool get _isNew => widget.existing == null;
  bool get _isInstallments => _kind == DebtKind.installments;

  static final _moneyFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        RegExp(r'^\d{0,9}([.,]\d{0,2})?$').hasMatch(newValue.text)
        ? newValue
        : oldValue,
  );
  static final _countFormatter = FilteringTextInputFormatter.digitsOnly;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _kind = e?.kind ?? DebtKind.amount;
    final installments = e != null && e.kind == DebtKind.installments;
    final prior = installments
        ? (e.installmentCents ?? 0) * e.paidInstallments
        : 0;
    _name = TextEditingController(text: e?.name ?? '');
    // Passando da "a rate" a "importo totale" si parte da quanto restava.
    _amount = TextEditingController(
      text: e == null ? '' : centsToInput(e.amountCents - prior),
    );
    _installment = TextEditingController(
      text: e?.installmentCents == null ? '' : centsToInput(e!.installmentCents!),
    );
    _count = TextEditingController(text: e?.installmentCount?.toString() ?? '');
    _paidBefore = TextEditingController(
      text: installments ? '${e.paidInstallments}' : '0',
    );
    _iconKey = e?.iconKey ?? 'loan';
    _color = e?.color ?? 0xFFF43F5E;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _installment.dispose();
    _count.dispose();
    _paidBefore.dispose();
    super.dispose();
  }

  int? get _countValue => int.tryParse(_count.text.trim());
  int get _paidBeforeValue => int.tryParse(_paidBefore.text.trim()) ?? 0;

  Future<void> _save() async {
    final name = _name.text.trim();
    final amount = parseAmountToCents(_amount.text);
    final installment = parseAmountToCents(_installment.text);
    final count = _countValue;
    final paidBefore = _paidBeforeValue;
    setState(() {
      _nameError = name.isEmpty ? l10n.nameTheDebt : null;
      if (_isInstallments) {
        _amountError = null;
        _installmentError = installment == null || installment <= 0
            ? l10n.enterInstallmentAmount
            : null;
        _countError = count == null || count < 1
            ? l10n.enterInstallmentCount
            : null;
        _paidBeforeError = count != null && paidBefore > count
            ? l10n.cannotExceedTotalInstallments
            : null;
      } else {
        _amountError = amount == null || amount <= 0
            ? l10n.enterAmountAboveZero
            : null;
        _installmentError = _countError = _paidBeforeError = null;
      }
    });
    if (_nameError != null ||
        _amountError != null ||
        _installmentError != null ||
        _countError != null ||
        _paidBeforeError != null) {
      return;
    }

    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final navigator = Navigator.of(context);
    final int id;
    if (_isNew) {
      id = await db.createDebt(
        name: name,
        amountCents: _isInstallments ? 0 : amount!,
        iconKey: _iconKey,
        color: _color,
        kind: _kind,
        installmentCents: _isInstallments ? installment : null,
        installmentCount: _isInstallments ? count : null,
        paidInstallments: _isInstallments ? paidBefore : 0,
      );
    } else {
      id = widget.existing!.id;
      await db.updateDebt(
        widget.existing!.copyWith(
          name: name,
          amountCents: _isInstallments ? 0 : amount,
          iconKey: _iconKey,
          color: _color,
          kind: _kind,
          installmentCents: Value(_isInstallments ? installment : null),
          installmentCount: Value(_isInstallments ? count : null),
          paidInstallments: _isInstallments ? paidBefore : 0,
        ),
      );
    }
    navigator.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = Color(_color);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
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
              _isNew ? l10n.newDebt : l10n.editDebt,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  CategoryAvatar.icon(
                    icon: debtIcon(_iconKey),
                    color: color,
                    size: 76,
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder(
                    valueListenable: _name,
                    builder: (context, value, _) => Text(
                      value.text.trim().isEmpty
                          ? l10n.preview
                          : value.text.trim(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: value.text.trim().isEmpty
                            ? scheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SegmentedButton<DebtKind>(
              segments: [
                ButtonSegment(
                  value: DebtKind.amount,
                  label: Text(l10n.totalAmountLabel),
                  icon: Icon(Icons.payments_rounded),
                ),
                ButtonSegment(
                  value: DebtKind.installments,
                  label: Text(l10n.inInstallments),
                  icon: Icon(Icons.calendar_month_rounded),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 10),
            Text(
              _isInstallments
                  ? l10n.installmentsDebtHelp
                  : l10n.amountDebtHelp,
              style: muted,
            ),
            const SizedBox(height: 20),
            _Label(l10n.name),
            TextField(
              controller: _name,
              autofocus: _isNew,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: _isInstallments
                    ? l10n.installmentDebtNameHint
                    : l10n.amountDebtNameHint,
                errorText: _nameError,
                counterText: '',
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 16),
            if (_isInstallments) ...[
              _Label(l10n.installmentAmount),
              TextField(
                controller: _installment,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [_moneyFormatter],
                decoration: InputDecoration(
                  hintText: centsToInput(0),
                  prefixText: '$currencySymbol ',
                  errorText: _installmentError,
                ),
                onChanged: (_) => setState(() => _installmentError = null),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Label(l10n.installmentCount),
                        TextField(
                          controller: _count,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            _countFormatter,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: InputDecoration(
                            hintText: l10n.installmentCountHint,
                            errorText: _countError,
                            errorMaxLines: 2,
                          ),
                          onChanged: (_) => setState(() {
                            _countError = null;
                            _paidBeforeError = null;
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Label(l10n.installmentsAlreadyPaid),
                        TextField(
                          controller: _paidBefore,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            _countFormatter,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: InputDecoration(
                            hintText: '0',
                            errorText: _paidBeforeError,
                            errorMaxLines: 2,
                          ),
                          onChanged: (_) =>
                              setState(() => _paidBeforeError = null),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.alreadyPaidHelp,
                style: muted,
              ),
              _InstallmentsPreview(
                installmentCents: parseAmountToCents(_installment.text),
                count: _countValue,
                paidBefore: _paidBeforeValue,
              ),
            ] else ...[
              _Label(l10n.amountToRepay),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [_moneyFormatter],
                decoration: InputDecoration(
                  hintText: centsToInput(0),
                  prefixText: '$currencySymbol ',
                  errorText: _amountError,
                  helperText:
                      l10n.amountToRepayHelp,
                  helperMaxLines: 2,
                ),
                onChanged: (_) {
                  if (_amountError != null) {
                    setState(() => _amountError = null);
                  }
                },
              ),
            ],
            const SizedBox(height: 20),
            _Label(l10n.color),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in kCategoryColors)
                  ColorDot(
                    color: c,
                    selected: c.toARGB32() == _color,
                    onTap: () => setState(() => _color = c.toARGB32()),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _Label(l10n.icon),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in kDebtIcons.entries)
                  IconOption(
                    icon: entry.value,
                    color: color,
                    selected: entry.key == _iconKey,
                    onTap: () => setState(() => _iconKey = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: _isNew ? l10n.createDebt : l10n.saveChanges,
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Riepilogo di un debito a rate mentre lo si compila.
class _InstallmentsPreview extends StatelessWidget {
  const _InstallmentsPreview({
    required this.installmentCents,
    required this.count,
    required this.paidBefore,
  });

  final int? installmentCents;
  final int? count;
  final int paidBefore;

  @override
  Widget build(BuildContext context) {
    final rate = installmentCents;
    final n = count;
    if (rate == null || rate <= 0 || n == null || n < 1 || paidBefore > n) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final left = n - paidBefore;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          left == 0
              ? l10n.debtTotalAllPaid(formatMoney(rate * n), n)
              : l10n.debtTotalSummary(formatMoney(rate * n), paidBefore > 0 ? l10n.alreadyPaidAmount(formatMoney(rate * paidBefore)) : '', formatMoney(rate * left), plural(left, l10n.installmentOne, l10n.installmentMany)),
          style: theme.textTheme.bodyMedium,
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
