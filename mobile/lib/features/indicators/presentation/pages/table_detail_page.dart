import 'package:data_table_2/data_table_2.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/indicator_entities.dart';
import '../cubit/table_detail_cubit.dart';

class TableDetailPage extends StatelessWidget {
  const TableDetailPage({super.key, required this.tableId});

  final String tableId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tabel Statistik'),
        actions: [
          BlocBuilder<TableDetailCubit, TableDetailState>(
            builder: (context, state) {
              final table = state.table;
              if (table == null) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                tooltip: 'Salin data tabel',
                icon: const Icon(Icons.copy_all_rounded),
                onSelected: (value) async {
                  final isCsv = value == 'csv';
                  final content =
                      isCsv ? table.toCsvString() : table.toSummaryText();
                  await Clipboard.setData(ClipboardData(text: content));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isCsv
                              ? 'Data tabel (CSV) berhasil disalin ke papan klip.'
                              : 'Ringkasan indikator berhasil disalin ke papan klip.',
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'csv',
                    child: Row(
                      children: [
                        Icon(Icons.table_rows_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Salin Tabel (Format CSV)'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'summary',
                    child: Row(
                      children: [
                        Icon(Icons.summarize_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Salin Ringkasan Indikator'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          BlocBuilder<TableDetailCubit, TableDetailState>(
            builder: (context, state) {
              if (state.table == null) return const SizedBox.shrink();
              return IconButton(
                tooltip: state.isBookmarked
                    ? 'Hapus dari bookmark'
                    : 'Simpan ke bookmark',
                onPressed: () =>
                    context.read<TableDetailCubit>().toggleBookmark(),
                icon: Icon(
                  state.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TableDetailCubit, TableDetailState>(
        builder: (context, state) {
          if (state.status == TableDetailStatus.initial ||
              state.status == TableDetailStatus.loading) {
            return const LoadingView(message: 'Memuat tabel statistik...');
          }

          if (state.status == TableDetailStatus.failure || state.table == null) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Tabel tidak ditemukan.',
              onRetry: () =>
                  context.read<TableDetailCubit>().loadTable(tableId),
            );
          }

          final table = state.table!;
          final hasChart = table.chart != null && table.chart!.points.isNotEmpty;
          final hasGuide = table.interpretation != null;
          final hasSecondaryTab = hasChart || hasGuide;
          final secondTabLabel = hasChart && hasGuide
              ? 'Grafik & Interpretasi'
              : (hasChart ? 'Grafik' : 'Interpretasi');

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.fromCache) const OfflineBanner(),
                Text(
                  table.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF102A43),
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${table.category} • Periode ${table.period} • Satuan: ${table.unit}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
                const SizedBox(height: 14),
                if (hasSecondaryTab)
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<TableViewMode>(
                      showSelectedIcon: false,
                      segments: [
                        const ButtonSegment<TableViewMode>(
                          value: TableViewMode.table,
                          icon: Icon(Icons.table_chart_outlined),
                          label: Text('Tabel'),
                        ),
                        ButtonSegment<TableViewMode>(
                          value: TableViewMode.chart,
                          icon: Icon(
                            hasChart
                                ? Icons.bar_chart_rounded
                                : Icons.lightbulb_outline_rounded,
                          ),
                          label: Text(secondTabLabel),
                        ),
                      ],
                      selected: {state.viewMode},
                      onSelectionChanged: (selection) {
                        context
                            .read<TableDetailCubit>()
                            .setViewMode(selection.first);
                      },
                    ),
                  ),
                if (state.viewMode == TableViewMode.table && hasGuide) ...[
                  const SizedBox(height: 10),
                  _ReadingGuideShortcutBanner(
                    onTap: () => context
                        .read<TableDetailCubit>()
                        .setViewMode(TableViewMode.chart),
                  ),
                ],
                const SizedBox(height: 12),
                Expanded(
                  child: state.viewMode == TableViewMode.chart &&
                          hasSecondaryTab
                      ? _ChartAndGuideView(
                          chart: hasChart ? table.chart : null,
                          interpretation: table.interpretation,
                          unit: table.unit,
                          period: table.period,
                        )
                      : Card(
                          clipBehavior: Clip.antiAlias,
                          child: _StickyDataTable(table: table),
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sumber: ${table.source} • Diperbarui: ${table.updatedAt}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StickyDataTable extends StatelessWidget {
  const _StickyDataTable({required this.table});

  final StatTableDetail table;

  @override
  Widget build(BuildContext context) {
    if (table.columns.isEmpty) {
      return const EmptyStateView(title: 'Kolom tabel belum tersedia.');
    }

    return DataTable2(
      columnSpacing: 16,
      horizontalMargin: 14,
      minWidth: (table.columns.length * 145).toDouble().clamp(520, 1400),
      fixedLeftColumns: 1,
      headingRowColor: WidgetStateProperty.all(
        AppTheme.primaryBlue.withValues(alpha: 0.08),
      ),
      headingTextStyle: const TextStyle(
        color: AppTheme.primaryBlue,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      dataTextStyle: const TextStyle(
        color: Color(0xFF1E293B),
        fontSize: 12.5,
      ),
      columns: List.generate(table.columns.length, (idx) {
        return DataColumn2(
          label: Text(table.columns[idx]),
          size: idx == 0 ? ColumnSize.L : ColumnSize.M,
          numeric: idx > 0,
        );
      }),
      rows: table.rows.map((row) {
        return DataRow2(
          cells: List.generate(table.columns.length, (idx) {
            final value = idx < row.length ? row[idx] : '-';
            return DataCell(
              Text(
                value,
                style: idx == 0
                    ? const TextStyle(fontWeight: FontWeight.w600)
                    : null,
              ),
            );
          }),
        );
      }).toList(),
    );
  }
}

class _ChartView extends StatelessWidget {
  const _ChartView({required this.chart});

  final TableChartData chart;

  @override
  Widget build(BuildContext context) {
    final values = chart.points.map((p) => p.value).toList();
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final spread = (maxVal - minVal).abs();
    final chartMinY = (minVal - (spread == 0 ? 1 : spread * 0.25))
        .clamp(0, double.infinity)
        .toDouble();
    final chartMaxY = maxVal + (spread == 0 ? 1 : spread * 0.2);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chart.yLabel.isNotEmpty ? chart.yLabel : 'Visualisasi Grafik',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: Color(0xFF102A43),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 240,
            child: chart.type == 'line'
                ? LineChart(
                    LineChartData(
                      minY: chartMinY,
                      maxY: chartMaxY,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.blueGrey.shade100),
                      ),
                      titlesData: _buildTitles(chart.points),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            chart.points.length,
                            (i) => FlSpot(i.toDouble(), chart.points[i].value),
                          ),
                          isCurved: true,
                          color: AppTheme.primaryBlue,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.primaryBlue.withValues(alpha: 0.14),
                          ),
                        ),
                      ],
                    ),
                  )
                : BarChart(
                    BarChartData(
                      minY: 0,
                      maxY: maxVal * 1.2,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.blueGrey.shade100),
                      ),
                      titlesData: _buildTitles(chart.points),
                      barGroups: List.generate(
                        chart.points.length,
                        (i) => BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: chart.points[i].value,
                              color: AppTheme.primaryBlue,
                              width: 18,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
          if (chart.xLabel.isNotEmpty) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                chart.xLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey.shade600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  FlTitlesData _buildTitles(List<ChartPoint> points) {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: const AxisTitles(
        sideTitles: SideTitles(showTitles: true, reservedSize: 48),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 38,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= points.length) {
              return const SizedBox.shrink();
            }
            final label = points[index].label;
            final short = label.length > 10 ? '${label.substring(0, 9)}…' : label;
            return SideTitleWidget(
              meta: meta,
              space: 6,
              child: Text(
                short,
                style: const TextStyle(fontSize: 10),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReadingGuideShortcutBanner extends StatelessWidget {
  const _ReadingGuideShortcutBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryBlue.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: AppTheme.primaryBlue,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bingung arti angkanya? Lihat Grafik & Interpretasi',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.primaryBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartAndGuideView extends StatelessWidget {
  const _ChartAndGuideView({
    this.chart,
    this.interpretation,
    required this.unit,
    required this.period,
  });

  final TableChartData? chart;
  final TableInterpretation? interpretation;
  final String unit;
  final String period;

  @override
  Widget build(BuildContext context) {
    final guide = interpretation;
    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        if (chart != null)
          Card(
            clipBehavior: Clip.antiAlias,
            child: _ChartView(chart: chart!),
          ),
        if (chart != null && guide != null) ...[
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 20,
                color: AppTheme.primaryBlue,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Panduan Interpretasi Data',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF102A43),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        if (guide != null) ...[
          if (guide.definition.isNotEmpty) ...[
            _GuideSectionCard(
              icon: Icons.info_outline_rounded,
              accentColor: AppTheme.primaryBlue,
              title: 'Apa Arti Indikator Ini?',
              child: Text(
                guide.definition,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (guide.howToRead.isNotEmpty) ...[
            _GuideSectionCard(
              icon: Icons.menu_book_rounded,
              accentColor: AppTheme.accentGreen,
              title: 'Panduan Satuan & Struktur Tabel',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaChip(label: 'Satuan: $unit'),
                      _MetaChip(label: 'Periode: $period'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    guide.howToRead,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.55,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (guide.exampleReading.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        size: 20,
                        color: AppTheme.primaryBlue,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Contoh Interpretasi Data',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    guide.exampleReading,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF102A43),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (guide.keyInsights.isNotEmpty) ...[
            _GuideSectionCard(
              icon: Icons.insights_rounded,
              accentColor: AppTheme.accentOrange,
              title: 'Sorotan & Tren Utama',
              child: Column(
                children: List.generate(
                  guide.keyInsights.length,
                  (index) => Padding(
                    padding: EdgeInsets.only(
                      bottom: index == guide.keyInsights.length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(top: 1),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppTheme.accentOrange.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            guide.keyInsights[index],
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (guide.methodologyNote.isNotEmpty)
            _GuideSectionCard(
              icon: Icons.verified_outlined,
              accentColor: Colors.blueGrey.shade600,
              title: 'Catatan Konsep & Metodologi BPS',
              child: Text(
                guide.methodologyNote,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: Colors.blueGrey.shade800,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _GuideSectionCard extends StatelessWidget {
  const _GuideSectionCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: accentColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF102A43),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppTheme.accentGreen,
        ),
      ),
    );
  }
}
