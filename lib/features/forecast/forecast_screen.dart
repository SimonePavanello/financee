import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/forecast.dart';
import '../../providers.dart';
import '../../widgets/category_widgets.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/privacy.dart';

/// Apre la previsione del saldo, eventualmente su un conto.
Future<void> openForecast(BuildContext context, {int? accountId}) =>
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ForecastScreen(accountId: accountId)),
    );

/// "+120,00 €" / "-45,00 €".
String _signed(int cents) =>
    '${cents >= 0 ? '+' : '-'}${formatMoney(cents.abs())}';

/// "dicembre" o, se cade in un altro anno, "gennaio 2028".
String _monthLabel(DateTime d, DateTime today) => d.year == today.year
    ? formatMonthName(d)
    : '${formatMonthName(d)} ${d.year}';

/// Avviso per un conto che va sotto zero.
String _negativeText(
  AccountForecast a,
  BalanceForecast f, {
  bool named = true,
}) {
  final month = a.firstNegativeMonth!;
  final when = month == 0
      ? 'entro fine mese'
      : 'a fine ${_monthLabel(f.monthEnd(month), f.today)}';
  final who = named ? 'Il conto "${a.account.name}"' : 'Il saldo';
  return '$who potrebbe andare sotto zero $when';
}

/// Saldo previsto: totale o di un conto, con grafico, avvisi e come è
/// stato calcolato.
class ForecastScreen extends ConsumerStatefulWidget {
  const ForecastScreen({super.key, this.accountId});

  /// Conto mostrato all'apertura (`null` = tutti).
  final int? accountId;

  @override
  ConsumerState<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends ConsumerState<ForecastScreen> {
  late int? _accountId = widget.accountId;

  @override
  Widget build(BuildContext context) {
    final forecast = ref.watch(forecastProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previsione del saldo'),
        actions: const [PrivacyToggleButton(), SizedBox(width: 8)],
      ),
      body: forecast.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e),
        data: (f) {
          if (f.isEmpty) {
            return const Center(
              child: EmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Nessun conto',
                message: 'Aggiungi un conto per vedere la previsione.',
              ),
            );
          }
          final selected = _accountId == null ? null : f.account(_accountId!);
          return _ForecastBody(
            forecast: f,
            selected: selected,
            onSelect: (id) => setState(() => _accountId = id),
          );
        },
      ),
    );
  }
}

class _ForecastBody extends StatelessWidget {
  const _ForecastBody({
    required this.forecast,
    required this.selected,
    required this.onSelect,
  });

  final BalanceForecast forecast;
  final AccountForecast? selected;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final f = forecast;
    final s = selected;
    final current = s?.currentCents ?? f.currentCents;
    final ends = s?.monthEnds ?? f.totalMonthEnds;
    final past = s?.pastMonthEnds ?? f.totalPastMonthEnds;
    final negatives = s == null
        ? f.goingNegative
        : [if (s.firstNegativeMonth != null) s];
    final color = s == null ? AppColors.indigo : Color(s.account.color);
    const gap = SizedBox(height: 16);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      children: [
        PageContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (f.accounts.length > 1) ...[
                _AccountChips(
                  forecast: f,
                  selectedId: s?.account.id,
                  onSelect: onSelect,
                ),
                gap,
              ],
              _HeroCard(forecast: f, current: current, ends: ends),
              for (final a in negatives) ...[
                gap,
                _WarningCard(
                  text:
                      '${_negativeText(a, f, named: s == null)}: '
                      '${formatMoney(a.monthEnds[a.firstNegativeMonth!])}.',
                  hiddenText: '${_negativeText(a, f, named: s == null)}.',
                ),
              ],
              gap,
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: 'Andamento',
                      subtitle: 'Saldo reale a fine mese e previsione',
                    ),
                    const SizedBox(height: 16),
                    ForecastChart(
                      forecast: f,
                      past: past,
                      current: current,
                      ends: ends,
                      color: color,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        LegendDot(color: color, label: 'Reale'),
                        LegendDot(
                          color: color.withValues(alpha: 0.5),
                          label: 'Previsto',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (s == null && f.accounts.length > 1) ...[
                gap,
                _AccountsCard(forecast: f, onSelect: onSelect),
              ],
              gap,
              _UpcomingCard(forecast: f, accountId: s?.account.id),
              gap,
              _HowCard(forecast: f),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountChips extends StatelessWidget {
  const _AccountChips({
    required this.forecast,
    required this.selectedId,
    required this.onSelect,
  });

  final BalanceForecast forecast;
  final int? selectedId;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Tutti i conti'),
            selected: selectedId == null,
            onSelected: (_) => onSelect(null),
          ),
          for (final a in forecast.accounts) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(a.account.name),
              selected: selectedId == a.account.id,
              onSelected: (_) => onSelect(a.account.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.forecast,
    required this.current,
    required this.ends,
  });

  final BalanceForecast forecast;
  final int current;
  final List<int> ends;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final f = forecast;
    final change = ends[0] - current;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A fine ${formatMonthName(f.monthEnd(0))}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          SensitiveAmount(
            cents: ends[0],
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: ends[0] < 0 ? AppColors.expense : null,
            ),
          ),
          const SizedBox(height: 4),
          SensitiveText(
            visibleText: 'Oggi ${formatMoney(current)} · ${_signed(change)}',
            hiddenText: 'Oggi $kHiddenAmount',
            style: muted,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, offset) in kForecastHorizons.skip(1).indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _HorizonTile(
                    label: forecastHorizonLabel(offset),
                    month: f.monthEnd(offset),
                    cents: ends[offset],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HorizonTile extends StatelessWidget {
  const _HorizonTile({
    required this.label,
    required this.month,
    required this.cents,
  });

  final String label;
  final DateTime month;
  final int cents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${formatShortMonth(month)} ${month.year}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SensitiveAmount(
              cents: cents,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: cents < 0 ? AppColors.expense : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.text, required this.hiddenText});

  final String text;
  final String hiddenText;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.expense.withValues(alpha: 0.08),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.expense),
          const SizedBox(width: 12),
          Expanded(
            child: SensitiveText(
              visibleText: text,
              hiddenText: hiddenText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Saldo reale a fine dei mesi passati (linea piena) e previsto (linea
/// tratteggiata), con la linea dello zero se il saldo ci arriva.
class ForecastChart extends ConsumerWidget {
  const ForecastChart({
    super.key,
    required this.forecast,
    required this.past,
    required this.current,
    required this.ends,
    required this.color,
    this.height = 220,
  });

  final BalanceForecast forecast;
  final List<int> past;
  final int current;
  final List<int> ends;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hidden = ref.watch(balancesHiddenProvider);
    final f = forecast;
    final today = f.today;

    // Asse x in mesi: 0 = fine del mese in corso, -1 = fine del mese
    // scorso; oggi cade in mezzo.
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final todayX = -1 + today.day / daysInMonth;
    final pastSpots = [
      for (final (i, c) in past.indexed)
        FlSpot((i - past.length).toDouble(), c / 100),
      FlSpot(todayX, current / 100),
    ];
    final futureSpots = [
      FlSpot(todayX, current / 100),
      for (final (i, c) in ends.indexed) FlSpot(i.toDouble(), c / 100),
    ];
    final labels = <double, String>{
      for (final (i, d) in f.pastMonthEndDates.indexed)
        (i - past.length).toDouble():
            'Fine ${formatShortMonth(d).toLowerCase()} ${d.year}',
      todayX: 'Oggi',
      for (var i = 0; i < ends.length; i++)
        i.toDouble():
            'Fine ${formatShortMonth(f.monthEnd(i)).toLowerCase()} ${f.monthEnd(i).year} (prevista)',
    };

    final values = [...past, current, ...ends];
    final top = math.max(0, values.reduce(math.max)) / 100;
    final bottom = math.min(0, values.reduce(math.min)) / 100;
    final pad = math.max((top - bottom) * 0.08, 1.0);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    LineChartBarData line(List<FlSpot> spots, {required bool dashed}) =>
        LineChartBarData(
          spots: spots,
          color: dashed ? color.withValues(alpha: 0.7) : color,
          barWidth: 3,
          dashArray: dashed ? const [6, 5] : null,
          isCurved: false,
          dotData: FlDotData(
            getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
              radius: 3,
              color: dashed ? scheme.surface : color,
              strokeWidth: 2,
              strokeColor: color,
            ),
          ),
          belowBarData: BarAreaData(
            show: !dashed,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.2),
                color.withValues(alpha: 0.02),
              ],
            ),
          ),
        );

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: -past.length.toDouble(),
          maxX: (ends.length - 1).toDouble(),
          minY: bottom - (bottom < 0 ? pad : 0),
          maxY: top + pad,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: scheme.outlineVariant,
              strokeWidth: 1,
              dashArray: const [4, 4],
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (bottom < 0)
                HorizontalLine(
                  y: 0,
                  color: AppColors.expense,
                  strokeWidth: 1.5,
                  dashArray: const [6, 4],
                ),
            ],
            verticalLines: [
              VerticalLine(
                x: todayX,
                color: scheme.outline.withValues(alpha: 0.5),
                strokeWidth: 1,
                dashArray: const [3, 3],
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
                getTitlesWidget: (value, meta) => isAxisEdgeLabel(value, meta)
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
                reservedSize: 28,
                interval: 3,
                getTitlesWidget: (value, meta) {
                  if (value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  final d = f.monthEnd(value.round());
                  return SideTitleWidget(
                    meta: meta,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(
                      d.month == 1
                          ? '${formatShortMonth(d)} ${d.year % 100}'
                          : formatShortMonth(d),
                      style: labelStyle,
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBorderRadius: BorderRadius.circular(12),
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItems: (spots) => [
                for (final (i, s) in spots.indexed)
                  // Oggi è in entrambe le linee: una sola etichetta.
                  i > 0 && s.x == spots.first.x
                      ? null
                      : LineTooltipItem(
                          '${labels[s.x] ?? ''}\n',
                          TextStyle(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          children: [
                            TextSpan(
                              text: hidden
                                  ? kHiddenAmount
                                  : formatMoney((s.y * 100).round()),
                              style: TextStyle(
                                color: scheme.onInverseSurface,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
              ],
            ),
          ),
          lineBarsData: [
            line(pastSpots, dashed: false),
            line(futureSpots, dashed: true),
          ],
        ),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}

class _AccountsCard extends StatelessWidget {
  const _AccountsCard({required this.forecast, required this.onSelect});

  final BalanceForecast forecast;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final f = forecast;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Per conto',
            subtitle:
                'Oggi, a fine ${formatMonthName(f.monthEnd(0))} e tra '
                '$kForecastMonths mesi',
          ),
          const SizedBox(height: 8),
          for (final (i, a) in f.accounts.indexed) ...[
            if (i > 0) const Divider(indent: 58),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(a.account.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    CategoryAvatar.account(a.account, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.account.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SensitiveText(
                            visibleText: 'Oggi ${formatMoney(a.currentCents)}',
                            hiddenText: 'Oggi $kHiddenAmount',
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SensitiveAmount(
                          cents: a.monthEnds[0],
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: a.monthEnds[0] < 0
                                ? AppColors.expense
                                : null,
                          ),
                        ),
                        SensitiveText(
                          visibleText:
                              '${formatMoney(a.monthEnds[kForecastMonths])} '
                              'tra $kForecastMonths mesi',
                          hiddenText:
                              '$kHiddenAmount tra $kForecastMonths mesi',
                          style: muted?.copyWith(
                            color: a.monthEnds[kForecastMonths] < 0
                                ? AppColors.expense
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Prossime scadenze e movimenti futuri che entrano nella previsione.
class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.forecast, required this.accountId});

  final BalanceForecast forecast;
  final int? accountId;

  static const _shown = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final f = forecast;
    final until = f.monthEnd(1);
    final events = f.events
        .where(
          (e) =>
              (accountId == null || e.accountId == accountId) &&
              !e.date.isAfter(until),
        )
        .toList();
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Scadenze in arrivo',
            subtitle:
                'Spese ricorrenti e movimenti futuri fino a fine '
                '${_monthLabel(until, f.today)}',
          ),
          const SizedBox(height: 8),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Nessuna scadenza.', style: muted),
            ),
          for (final e in events.take(_shown))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(
                      e.date == f.today ? 'Da pagare' : formatShortDate(e.date),
                      style: muted?.copyWith(
                        color: e.date == f.today ? AppColors.warning : null,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SensitiveAmount(
                    cents: e.cents,
                    format: _signed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: e.cents < 0 ? AppColors.expense : AppColors.income,
                    ),
                  ),
                ],
              ),
            ),
          if (events.length > _shown)
            Text('e altre ${events.length - _shown}', style: muted),
        ],
      ),
    );
  }
}

/// Le voci da cui viene la previsione.
class _HowCard extends StatelessWidget {
  const _HowCard({required this.forecast});

  final BalanceForecast forecast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final f = forecast;
    Widget row(String label, int cents, {bool bold = false, Color? color}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: bold
                      ? theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        )
                      : null,
                ),
              ),
              SensitiveAmount(
                cents: cents,
                format: _signed,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        );

    final topExpenses = f.expenseFlows.take(5).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Come è calcolata',
            subtitle: f.monthsAveraged == 0
                ? 'Nessun mese intero registrato: contano solo le scadenze'
                : f.monthsAveraged == 1
                ? 'Ogni mese, secondo l\'ultimo mese intero'
                : 'Ogni mese, in media negli ultimi ${f.monthsAveraged} mesi interi',
          ),
          const SizedBox(height: 10),
          row('Entrate', f.monthlyIncomeCents, color: AppColors.income),
          row('Spese variabili', -f.monthlyVariableExpenseCents),
          row('Spese ricorrenti', -f.recurringMonthlyCents),
          const Divider(),
          row(
            'Al mese',
            f.monthlyNetCents,
            bold: true,
            color: f.monthlyNetCents < 0 ? AppColors.expense : AppColors.income,
          ),
          if (topExpenses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Spese variabili per categoria',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            for (final x in topExpenses) row(x.category.name, -x.monthlyCents),
          ],
          const SizedBox(height: 12),
          Text(
            'È una stima: le spese ricorrenti e i movimenti con data futura '
            'cadono nel loro giorno (quelle collegate a un debito si fermano '
            'quando è saldato); entrate, altre spese e trasferimenti tra conti '
            'seguono la media degli ultimi mesi. Nel mese in corso si conta '
            'solo la parte che manca rispetto alla media.',
            style: muted,
          ),
        ],
      ),
    );
  }
}

/// Scheda della dashboard: saldo previsto a fine mese e nei prossimi mesi,
/// con l'avviso se un conto va sotto zero.
class ForecastOverviewCard extends ConsumerWidget {
  const ForecastOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(forecastProvider).asData?.value;
    if (f == null || f.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final ends = f.totalMonthEnds;
    final negatives = f.goingNegative;
    return AppCard(
      onTap: () => openForecast(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Previsione del saldo',
            subtitle:
                'A fine ${formatMonthName(f.monthEnd(0))}: '
                '${formatMoney(ends[0])}',
            hiddenSubtitle:
                'A fine ${formatMonthName(f.monthEnd(0))}: $kHiddenAmount',
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ForecastChart(
            forecast: f,
            past: f.totalPastMonthEnds,
            current: f.currentCents,
            ends: ends,
            color: AppColors.indigo,
            height: 140,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (i, offset) in kForecastHorizons.skip(1).indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _HorizonTile(
                    label: forecastHorizonLabel(offset),
                    month: f.monthEnd(offset),
                    cents: ends[offset],
                  ),
                ),
              ],
            ],
          ),
          for (final a in negatives.take(2)) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.expense,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_negativeText(a, f)}.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.expense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
