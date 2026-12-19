import 'package:data_table_2/data_table_2.dart';
import 'package:fl_chart/fl_chart.dart';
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
                if (hasChart)
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<TableViewMode>(
                      segments: const [
                        ButtonSegment<TableViewMode>(
                          value: TableViewMode.table,
                          icon: Icon(Icons.table_chart_outlined),
                          label: Text('Tabel'),
                        ),
                        ButtonSegment<TableViewMode>(
                          value: TableViewMode.chart,
                          icon: Icon(Icons.bar_chart_rounded),
                          label: Text('Grafik'),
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
                const SizedBox(height: 14),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: state.viewMode == TableViewMode.chart && hasChart
                        ? _ChartView(chart: table.chart!)
                        : _StickyDataTable(table: table),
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
          Expanded(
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
