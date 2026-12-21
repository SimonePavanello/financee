import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_database.dart';
import '../../domain/net_salary.dart';
import '../../domain/salary.dart';
import '../../providers.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';
import 'salary_profile_editor.dart';

/// Apre la pagina dello stipendio (RAL e RAT).
Future<void> openSalary(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SalaryScreen()));

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// "+4,2%" / "-1,5%".
String _signedPercent(double ratio) =>
    '${ratio >= 0 ? '+' : '-'}${formatPercent(ratio.abs())}';

/// Retribuzione: il profilo contrattuale in vigore con RAL, RAT e la loro
/// composizione, e lo storico dei profili.
class SalaryScreen extends ConsumerStatefulWidget {
  const SalaryScreen({super.key});

  @override
  ConsumerState<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends ConsumerState<SalaryScreen> {
  /// Profilo mostrato (`null` = quello in vigore).
  int? _selectedId;

  Future<void> _delete(SalarySummary s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminare questo profilo?'),
        content: Text(
          '"${s.title}", in vigore dal ${formatDate(s.validFrom)}, e le sue '
          'voci. I movimenti non cambiano.',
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
    if (ok != true) return;
    await ref.read(databaseProvider).deleteSalaryProfile(s.id);
    if (mounted) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(salaryHistoryProvider);
    final today = _today();
    final list = history.asData?.value ?? const <SalarySummary>[];
    final current = currentSalary(list, today);
    final selected =
        list.where((s) => s.id == _selectedId).firstOrNull ?? current;
    final estimate = selected == null || selected.ralCents == 0
        ? null
        : NetSalaryEstimate.compute(
            selected,
            TaxSituation.fromProfile(selected.profile),
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stipendio'),
        actions: const [PrivacyToggleButton(), SizedBox(width: 8)],
      ),
      floatingActionButton: selected == null
          ? null
          : FloatingActionButton.extended(
              heroTag: 'salary-new',
              onPressed: () async {
                final id = await openSalaryProfileEditor(
                  context,
                  copyFrom: current,
                );
                if (id != null && mounted) setState(() => _selectedId = id);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuovo profilo'),
            ),
      body: history.isLoading && !history.hasValue
          ? const Center(child: CircularProgressIndicator())
          : selected == null
          ? Center(
              child: EmptyState(
                icon: Icons.work_outline_rounded,
                title: 'RAL e RAT',
                message:
                    'Inserisci il tuo contratto e le voci della busta paga: '
                    'vedrai la retribuzione annua lorda (RAL), quella totale '
                    'con bonus e benefit (RAT) e come cambiano nel tempo.',
                actions: [
                  FilledButton.icon(
                    onPressed: () => openSalaryProfileEditor(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Crea il profilo'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              children: [
                PageContainer(
                  maxWidth: 720,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeroCard(
                        summary: selected,
                        previous: previousSalary(list, selected),
                        isCurrent: selected.id == current?.id,
                        today: today,
                        onEdit: () => openSalaryProfileEditor(
                          context,
                          existing: selected,
                        ),
                        onDelete: () => _delete(selected),
                      ),
                      if (estimate != null) ...[
                        const SizedBox(height: 16),
                        _NetCard(
                          summary: selected,
                          estimate: estimate,
                          onEdit: () => openSalaryProfileEditor(
                            context,
                            existing: selected,
                          ),
                        ),
                        if (selected.id == current?.id) ...[
                          const SizedBox(height: 16),
                          _ReceivedCard(estimate: estimate),
                        ],
                      ],
                      if (selected.breakdown.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _BreakdownCard(summary: selected),
                      ],
                      const SizedBox(height: 16),
                      _ItemsCard(
                        title: 'Voci fisse (RAL)',
                        emptyText:
                            'Nessuna voce fissa: aggiungi paga base, '
                            'contingenza, superminimo…',
                        items: selected.fixedItems,
                        payments: selected.profile.monthlyPayments,
                        totalCents: selected.ralCents,
                      ),
                      const SizedBox(height: 16),
                      _ItemsCard(
                        title: 'Variabili e benefit',
                        emptyText:
                            'Bonus, premi, buoni pasto, welfare e benefit '
                            'si aggiungono alla RAL per la RAT.',
                        items: selected.extraItems,
                        payments: selected.profile.monthlyPayments,
                        totalCents: selected.extrasCents,
                      ),
                      if (list.length > 1) ...[
                        const SizedBox(height: 16),
                        _HistoryCard(
                          history: list,
                          selectedId: selected.id,
                          currentId: current?.id,
                          onSelect: (id) => setState(() => _selectedId = id),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.summary,
    required this.previous,
    required this.isCurrent,
    required this.today,
    required this.onEdit,
    required this.onDelete,
  });

  final SalarySummary summary;
  final SalarySummary? previous;
  final bool isCurrent;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final s = summary;
    final p = s.profile;
    final details = [
      if (p.employer.trim().isNotEmpty && p.ccnl.trim().isNotEmpty)
        'CCNL ${p.ccnl.trim()}',
      if (p.employer.trim().isNotEmpty && p.level.trim().isNotEmpty)
        'livello ${p.level.trim()}',
      p.contractType.label,
      '${p.monthlyPayments} mensilità',
      if (s.isPartTime) 'part-time ${p.partTimePercent}%',
      if (p.weeklyHours != null) '${p.weeklyHours} ore a settimana',
    ].join(' · ');
    final years = s.seniorityYears(today);
    final change = previous == null
        ? null
        : changeRatio(previous!.ralCents, s.ralCents);
    final status = s.validFrom.isAfter(today)
        ? 'Dal ${formatDate(s.validFrom)}'
        : isCurrent
        ? 'In vigore dal ${formatDate(s.validFrom)}'
        : 'Dal ${formatDate(s.validFrom)} (precedente)';

    Widget figure(String label, int cents, {bool big = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: SensitiveAmount(
            cents: cents,
            style:
                (big
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(details, style: muted),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      style: muted?.copyWith(
                        color: isCurrent ? AppColors.income : null,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Modifica profilo',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                tooltip: 'Elimina profilo',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: figure('RAL', s.ralCents, big: true)),
              const SizedBox(width: 12),
              Expanded(child: figure('RAT', s.ratCents, big: true)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: figure('Lordo mensile', s.monthlyGrossCents)),
              const SizedBox(width: 12),
              Expanded(
                child: s.isPartTime
                    ? figure('RAL a tempo pieno', s.fullTimeRalCents)
                    : figure('Variabili e benefit', s.extrasCents),
              ),
            ],
          ),
          if (years != null || change != null || p.note.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            if (years != null)
              Text(
                'Anzianità: ${years == 0 ? 'meno di un anno' : plural(years, 'anno', 'anni')} '
                '(assunzione il ${formatDate(p.hireDate!)})',
                style: muted,
              ),
            if (change != null)
              Text(
                'RAL ${_signedPercent(change)} rispetto al profilo precedente',
                style: muted?.copyWith(
                  color: change >= 0 ? AppColors.income : AppColors.expense,
                  fontWeight: FontWeight.w700,
                ),
              ),
            if (p.note.trim().isNotEmpty) Text(p.note.trim(), style: muted),
          ],
        ],
      ),
    );
  }
}

/// Colore di una voce nella ripartizione: si salta nella palette (passo
/// 5 su 18 colori) perché voci vicine abbiano colori ben diversi.
Color _itemColor(int index) =>
    kCategoryColors[(index * 5) % kCategoryColors.length];

class _BreakdownCard extends ConsumerWidget {
  const _BreakdownCard({required this.summary});

  final SalarySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hidden = ref.watch(balancesHiddenProvider);
    final items = summary.breakdown;
    const size = 170.0;
    final chart = SizedBox.square(
      dimension: size,
      child: PieChart(
        PieChartData(
          startDegreeOffset: -90,
          sectionsSpace: 2,
          centerSpaceRadius: size / 2 - 26,
          sections: [
            for (final (i, t) in items.indexed)
              PieChartSectionData(
                value: t.annualCents.toDouble(),
                color: _itemColor(i),
                radius: 20,
                showTitle: false,
              ),
          ],
        ),
      ),
    );
    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, t) in items.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                LegendDot(color: _itemColor(i), label: t.title),
                const Spacer(),
                Text(
                  formatPercent(t.share),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 96,
                  child: Text(
                    hidden ? kHiddenAmount : formatMoney(t.annualCents),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Composizione della RAT',
            subtitle: summary.extrasCents > 0
                ? 'La RAL vale il ${formatPercent(summary.ralCents / math.max(summary.ratCents, 1))} '
                      'della RAT'
                : 'Valori all\'anno',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 520
                ? Row(
                    children: [
                      chart,
                      const SizedBox(width: 24),
                      Expanded(child: legend),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: chart),
                      const SizedBox(height: 16),
                      legend,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({
    required this.title,
    required this.emptyText,
    required this.items,
    required this.payments,
    required this.totalCents,
  });

  final String title;
  final String emptyText;
  final List<SalaryItemTotal> items;
  final int payments;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: title,
            subtitle: 'Totale ${formatMoney(totalCents)} all\'anno',
            hiddenSubtitle: 'Totale $kHiddenAmount all\'anno',
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(emptyText, style: muted),
            ),
          for (final (i, t) in items.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (t.item.frequency != SalaryItemFrequency.yearly)
                          SensitiveText(
                            visibleText:
                                '${formatMoney(t.item.amountCents)} '
                                '${t.item.frequency.suffix}'
                                '${t.item.frequency == SalaryItemFrequency.perPayment ? ' × $payments' : ' × 12'}',
                            hiddenText:
                                '$kHiddenAmount ${t.item.frequency.suffix}',
                            style: muted,
                          )
                        else if (t.item.label.trim().isNotEmpty)
                          Text(t.kind.label, style: muted),
                      ],
                    ),
                  ),
                  SensitiveAmount(
                    cents: t.annualCents,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Storico dei profili: grafico di RAL e RAT e l'elenco, dal più recente.
class _HistoryCard extends ConsumerWidget {
  const _HistoryCard({
    required this.history,
    required this.selectedId,
    required this.currentId,
    required this.onSelect,
  });

  final List<SalarySummary> history;
  final int selectedId;
  final int? currentId;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hidden = ref.watch(balancesHiddenProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final chronological = history.reversed.toList();
    final top = chronological.fold<int>(0, (m, s) => math.max(m, s.ratCents));
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Storico',
            subtitle: 'Aumenti, cambi di livello e di lavoro',
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: top / 100 * 1.1,
                minY: 0,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: scheme.outlineVariant,
                    strokeWidth: 1,
                    dashArray: const [4, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: !hidden,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) =>
                          isAxisEdgeLabel(value, meta)
                          ? const SizedBox.shrink()
                          : SideTitleWidget(
                              meta: meta,
                              child: Text(
                                formatCompactAmount(value),
                                style: labelStyle,
                              ),
                            ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        final i = value.round();
                        if (i < 0 || i >= chronological.length) {
                          return const SizedBox.shrink();
                        }
                        final d = chronological[i].validFrom;
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            '${formatShortMonth(d)} ${d.year % 100}',
                            style: labelStyle,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => scheme.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                        BarTooltipItem(
                          '${rodIndex == 0 ? 'RAL' : 'RAT'} '
                          '${hidden ? kHiddenAmount : formatMoney((rod.toY * 100).round())}',
                          TextStyle(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                  ),
                ),
                barGroups: [
                  for (final (i, s) in chronological.indexed)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: s.ralCents / 100,
                          color: AppColors.indigo,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        BarChartRodData(
                          toY: s.ratCents / 100,
                          color: AppColors.income,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 16,
            children: [
              LegendDot(color: AppColors.indigo, label: 'RAL'),
              LegendDot(color: AppColors.income, label: 'RAT'),
            ],
          ),
          const SizedBox(height: 8),
          for (final (i, s) in history.indexed) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: s.id == selectedId,
              onTap: () => onSelect(s.id),
              title: Text(
                s.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'Dal ${formatDate(s.validFrom)}'
                '${s.id == currentId ? ' · in vigore' : ''}',
                style: muted,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SensitiveAmount(
                    cents: s.ralCents,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (previousSalary(history, s) case final prev?)
                    if (changeRatio(prev.ralCents, s.ralCents) case final c?)
                      Text(
                        _signedPercent(c),
                        style: muted?.copyWith(
                          color: c >= 0 ? AppColors.income : AppColors.expense,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Colori delle parti del lordo nella barra del netto.
const _netColor = AppColors.income;
const _inpsColor = AppColors.indigo;
const _irpefColor = AppColors.expense;
const _surtaxColor = AppColors.warning;

/// Stima del netto: quanto arriva in busta paga e dove va il resto.
class _NetCard extends ConsumerWidget {
  const _NetCard({
    required this.summary,
    required this.estimate,
    required this.onEdit,
  });

  final SalarySummary summary;
  final NetSalaryEstimate estimate;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hidden = ref.watch(balancesHiddenProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final e = estimate;
    final p = summary.profile;
    final region = p.taxRegion?.label ?? 'regione non indicata';

    Widget figure(String label, int cents, {bool big = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: SensitiveAmount(
            cents: cents,
            style:
                (big
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: big ? AppColors.income : null,
                    ),
          ),
        ),
      ],
    );

    // Barra: netto, contributi, IRPEF e addizionali sul lordo più i bonus
    // del cuneo (che arrivano in denaro).
    final surtax = e.regionalCents + e.municipalCents + e.substituteTaxCents;
    final parts = [
      ('Netto', math.max(0, e.netCents), _netColor),
      ('INPS', e.inpsCents, _inpsColor),
      ('IRPEF', e.irpefCents, _irpefColor),
      ('Addizionali', surtax, _surtaxColor),
    ].where((x) => x.$2 > 0).toList();
    final total = parts.fold(0, (s, x) => s + x.$2);

    String amount(NetLine line, int cents) => hidden
        ? kHiddenAmount
        : line == NetLine.gross
        ? formatMoney(cents)
        : cents < 0
        ? '− ${formatMoney(-cents)}'
        : '+ ${formatMoney(cents)}';

    final notes = [
      if (e.employmentDeductionCents > 0)
        'Detrazione per lavoro dipendente: ${formatMoney(e.employmentDeductionCents)}',
      if (e.familyDeductionCents > 0)
        'Detrazioni per familiari a carico: ${formatMoney(e.familyDeductionCents)}',
      if (e.cuneoDeductionCents > 0)
        'Detrazione aggiuntiva del cuneo fiscale: ${formatMoney(e.cuneoDeductionCents)}',
      if (e.taxableFringeCents > 0)
        'Fringe benefit oltre la soglia, tassati: ${formatMoney(e.taxableFringeCents)}',
      if (e.exemptBenefitsCents > 0)
        'Benefit esenti, non in denaro: ${formatMoney(e.exemptBenefitsCents)}',
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Netto stimato',
            subtitle: 'Regole fiscali $kTaxRulesYear · $region',
            trailing: IconButton(
              tooltip: 'Dati fiscali',
              onPressed: onEdit,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: figure(
                  'Netto per mensilità',
                  e.netPerPaymentCents,
                  big: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: figure('Netto all\'anno', e.netCents, big: true)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${e.payments} mensilità con le voci fisse; in media '
            '${hidden ? kHiddenAmount : formatMoney(e.netMonthlyCents)} al '
            'mese con bonus e premi. Ti resta il ${formatPercent(e.netRatio)} '
            'del lordo, aliquota IRPEF marginale ${formatPercent(e.marginalRate)}.',
            style: muted,
          ),
          if (total > 0) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, x) in parts.indexed) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: math.max(1, (x.$2 * 1000 / total).round()),
                        child: ColoredBox(color: x.$3),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (final x in parts)
                  LegendDot(
                    color: x.$3,
                    label: '${x.$1} ${formatPercent(x.$2 / total)}',
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          for (final (line, cents) in e.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(child: Text(line.label)),
                  Text(
                    amount(line, cents),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: line == NetLine.gross
                          ? null
                          : cents < 0
                          ? scheme.onSurfaceVariant
                          : AppColors.income,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Netto all\'anno',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SensitiveAmount(
                cents: e.netCents,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty && !hidden) ...[
            const SizedBox(height: 12),
            for (final n in notes) Text(n, style: muted),
          ],
          const SizedBox(height: 12),
          Text(
            'Stima su un anno intero di lavoro, a regime: le addizionali in '
            'busta paga sono quelle dell\'anno prima, trattenute da marzo a '
            'novembre, e la tredicesima ha meno detrazioni. Non considera '
            'altri redditi, oneri detraibili (spese mediche, mutuo…) né la '
            'tassazione agevolata degli aumenti contrattuali.',
            style: muted,
          ),
        ],
      ),
    );
  }
}

/// Stipendi registrati come entrate a confronto con il netto stimato.
class _ReceivedCard extends ConsumerWidget {
  const _ReceivedCard({required this.estimate});

  final NetSalaryEstimate estimate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hidden = ref.watch(balancesHiddenProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final months = ref.watch(receivedSalaryProvider).asData?.value;
    if (months == null) return const SizedBox.shrink();
    final paid = months.where((m) => m.cents > 0).toList();
    final expected = estimate.netPerPaymentCents;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    if (paid.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Stipendi ricevuti'),
            const SizedBox(height: 8),
            Text(
              'Registra lo stipendio come entrata nella categoria '
              '"Stipendio" per confrontarlo con il netto stimato.',
              style: muted,
            ),
          ],
        ),
      );
    }

    // Media dei mesi "normali": senza quelli con la tredicesima o la
    // quattordicesima (più di 1,5 volte la stima).
    final normal = paid
        .where((m) => expected == 0 || m.cents <= expected * 1.5)
        .toList();
    final average = normal.isEmpty
        ? 0
        : (normal.fold(0, (s, m) => s + m.cents) / normal.length).round();
    final diff = changeRatio(expected, average);
    final top = math.max(
      months.fold<int>(0, (m, x) => math.max(m, x.cents)),
      expected,
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Stipendi ricevuti',
            subtitle: 'Ultimi 12 mesi, dalla categoria Stipendio',
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                maxY: top / 100 * 1.15,
                minY: 0,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (expected > 0)
                      HorizontalLine(
                        y: expected / 100,
                        color: AppColors.indigo,
                        strokeWidth: 1.5,
                        dashArray: const [6, 4],
                      ),
                  ],
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: !hidden,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) =>
                          isAxisEdgeLabel(value, meta)
                          ? const SizedBox.shrink()
                          : SideTitleWidget(
                              meta: meta,
                              child: Text(
                                formatCompactAmount(value),
                                style: labelStyle,
                              ),
                            ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final i = value.round();
                        if (i < 0 || i >= months.length || i.isOdd) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            formatShortMonth(months[i].month),
                            style: labelStyle,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => scheme.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                        BarTooltipItem(
                          '${capitalize(formatMonthYear(months[group.x].month))}\n'
                          '${hidden ? kHiddenAmount : formatMoney(months[group.x].cents)}',
                          TextStyle(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                  ),
                ),
                barGroups: [
                  for (final (i, m) in months.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: m.cents / 100,
                          color: AppColors.income,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 16,
            children: [
              LegendDot(color: AppColors.income, label: 'Ricevuto'),
              LegendDot(color: AppColors.indigo, label: 'Netto stimato'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Media al mese ricevuta',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              SensitiveAmount(
                cents: average,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Netto stimato per mensilità',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              SensitiveAmount(
                cents: expected,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (diff != null) ...[
            const SizedBox(height: 8),
            Text(
              diff.abs() < 0.03
                  ? 'In linea con la stima.'
                  : 'Ricevi in media il ${formatPercent(diff.abs())} '
                        '${diff > 0 ? 'in più' : 'in meno'} della stima: '
                        '${diff > 0 ? 'straordinari, rimborsi o detrazioni non inserite?' : 'addizionali dell\'anno prima, trattenute o voci mancanti?'}',
              style: muted?.copyWith(
                fontWeight: FontWeight.w700,
                color: diff.abs() < 0.03 ? AppColors.income : null,
              ),
            ),
          ],
          if (normal.length < paid.length)
            Text(
              'I mesi con tredicesima o quattordicesima non entrano nella media.',
              style: muted,
            ),
        ],
      ),
    );
  }
}
