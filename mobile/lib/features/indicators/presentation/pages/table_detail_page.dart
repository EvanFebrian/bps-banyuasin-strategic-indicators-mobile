import 'package:data_table_2/data_table_2.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/indicator_entities.dart';
import '../cubit/table_detail_cubit.dart';

class TableDetailPage extends StatelessWidget {
  const TableDetailPage({super.key, required this.tableId});

  final String tableId;

  Future<void> _showCopySheet(
    BuildContext context,
    StatTableDetail table,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTokens.solidSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        final textColor = AppTokens.onSurface(sheetContext);
        final mutedColor = AppTokens.onSurfaceMuted(sheetContext);
        final accent = AppTokens.primaryText(sheetContext);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTokens.borderColor(sheetContext),
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  'Salin Data Tabel',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih format salinan yang paling Anda butuhkan.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                SolidCard(
                  onTap: () async {
                    final csv = table.toCsvString();
                    await Clipboard.setData(ClipboardData(text: csv));
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Data tabel (CSV) berhasil disalin.'),
                        ),
                      );
                    }
                  },
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.table_rows_outlined, size: 26, color: accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Salin Tabel (Format CSV)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Cocok ditempel ke Excel atau Google Sheets',
                              style: TextStyle(fontSize: 15, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.spaceSm),
                SolidCard(
                  onTap: () async {
                    final summary = table.toSummaryText();
                    await Clipboard.setData(ClipboardData(text: summary));
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ringkasan data berhasil disalin.'),
                        ),
                      );
                    }
                  },
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.summarize_outlined, size: 26, color: accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Salin Ringkasan Data',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Teks singkat siap dibagikan lewat pesan',
                              style: TextStyle(fontSize: 15, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.spaceLg),
                AppButton(
                  label: 'Tutup',
                  icon: Icons.close_rounded,
                  variant: AppButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackdrop(
        child: Column(
          children: [
            BlocBuilder<TableDetailCubit, TableDetailState>(
              builder: (context, state) {
                final table = state.table;
                return AppPageHeader(
                  title: 'Detail Tabel Data',
                  subtitle: 'Tabel, grafik, dan penjelasan angka',
                  onBack: () => Navigator.of(context).maybePop(),
                  backLabel: 'Kembali',
                  actions: table == null
                      ? const []
                      : [
                          AppCompactIconButton(
                            icon: Icons.copy_all_rounded,
                            iconColor: AppTokens.primaryText(context),
                            tooltip: 'Salin Data',
                            onTap: () => _showCopySheet(context, table),
                          ),
                          AppCompactIconButton(
                            icon: state.isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            iconColor: AppTokens.warningText(context),
                            tooltip: state.isBookmarked ? 'Tersimpan' : 'Simpan',
                            onTap: () => context
                                .read<TableDetailCubit>()
                                .toggleBookmark(),
                          ),
                        ],
                );
              },
            ),
            Expanded(
              child: BlocBuilder<TableDetailCubit, TableDetailState>(
                builder: (context, state) {
                  if (state.status == TableDetailStatus.initial ||
                      state.status == TableDetailStatus.loading) {
                    return const LoadingView(
                      message: 'Sedang memuat tabel data...',
                    );
                  }

                  if (state.status == TableDetailStatus.failure ||
                      state.table == null) {
                    return ErrorRetryView(
                      message: state.errorMessage ??
                          'Tabel data tidak ditemukan.',
                      onRetry: () =>
                          context.read<TableDetailCubit>().loadTable(tableId),
                    );
                  }

                  final table = state.table!;
                  final hasChart =
                      table.chart != null && table.chart!.points.isNotEmpty;
                  final hasGuide = table.interpretation != null;
                  final hasSecondaryTab = hasChart || hasGuide;
                  final secondTabLabel = hasChart && hasGuide
                      ? 'Grafik & Interpretasi'
                      : (hasChart ? 'Grafik' : 'Interpretasi');

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceMd,
                      AppTokens.spaceMd,
                      AppTokens.spaceMd,
                      AppTokens.spaceXl,
                    ),
                    children: [
                      if (state.fromCache) const OfflineBanner(),
                      _TableMetadataCard(table: table),
                      if (hasSecondaryTab) ...[
                        const SizedBox(height: AppTokens.spaceMd),
                        _ViewModeSwitcher(
                          selectedMode: state.viewMode,
                          secondTabLabel: secondTabLabel,
                          secondTabIcon: hasChart
                              ? Icons.bar_chart_rounded
                              : Icons.lightbulb_outline_rounded,
                          onChanged: (mode) => context
                              .read<TableDetailCubit>()
                              .setViewMode(mode),
                        ),
                      ],
                      if (state.viewMode == TableViewMode.table &&
                          hasGuide) ...[
                        const SizedBox(height: AppTokens.spaceSm),
                        _ReadingGuideShortcutBanner(
                          onTap: () => context
                              .read<TableDetailCubit>()
                              .setViewMode(TableViewMode.chart),
                        ),
                      ],
                      const SizedBox(height: AppTokens.spaceMd),
                      if (state.viewMode == TableViewMode.chart &&
                          hasSecondaryTab)
                        ..._buildChartAndGuideChildren(
                          context: context,
                          chart: hasChart ? table.chart : null,
                          interpretation: table.interpretation,
                          unit: table.unit,
                          period: table.period,
                        )
                      else ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.swipe_rounded,
                              size: 20,
                              color: AppTokens.onSurfaceMuted(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Geser tabel ke kanan atau kiri untuk melihat semua kolom.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppTokens.onSurfaceMuted(context),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTokens.spaceXs),
                        SolidCard(
                          padding: EdgeInsets.zero,
                          child: SizedBox(
                            height: 360,
                            child: _StickyDataTable(table: table),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppTokens.spaceMd),
                      _SourceFooterCard(
                        source: table.source,
                        updatedAt: table.updatedAt,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildChartAndGuideChildren({
    required BuildContext context,
    TableChartData? chart,
    TableInterpretation? interpretation,
    required String unit,
    required String period,
  }) {
    final guide = interpretation;
    final accent = AppTokens.primaryText(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      if (chart != null)
        SolidCard(
          padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
          child: _ChartView(chart: chart),
        ),
      if (chart != null && guide != null) ...[
        const SizedBox(height: AppTokens.spaceLg),
        Row(
          children: [
            Icon(Icons.lightbulb_outline_rounded, size: 24, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Panduan Interpretasi Data',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceSm),
      ],
      if (guide != null) ...[
        if (guide.definition.isNotEmpty) ...[
          _GuideSectionCard(
            icon: Icons.info_outline_rounded,
            accentColor: accent,
            title: 'Apa Arti Indikator Ini?',
            child: Text(
              guide.definition,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTokens.onSurface(context),
                  ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
        ],
        if (guide.howToRead.isNotEmpty) ...[
          _GuideSectionCard(
            icon: Icons.menu_book_rounded,
            accentColor: AppTokens.successText(context),
            title: 'Panduan Satuan & Struktur Tabel',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppStatusBadge(
                      label: 'Satuan: $unit',
                      icon: Icons.straighten_rounded,
                      tone: AppStatusTone.positive,
                    ),
                    AppStatusBadge(
                      label: 'Periode: $period',
                      icon: Icons.calendar_today_rounded,
                      tone: AppStatusTone.info,
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  guide.howToRead,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTokens.onSurface(context),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
        ],
        if (guide.exampleReading.isNotEmpty) ...[
          SolidCard(
            backgroundColor: isDark
                ? const Color(0xFF14314A)
                : AppTokens.bpsBlue.withValues(alpha: 0.08),
            borderColor: isDark
                ? const Color(0xFF2D5D87)
                : AppTokens.bpsBlueDark.withValues(alpha: 0.28),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_quote_rounded, size: 22, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Contoh Interpretasi Data',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceXs),
                Text(
                  guide.exampleReading,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTokens.onSurface(context),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
        ],
        if (guide.keyInsights.isNotEmpty) ...[
          _GuideSectionCard(
            icon: Icons.insights_rounded,
            accentColor: AppTokens.warningText(context),
            title: 'Sorotan & Tren Utama',
            child: Column(
              children: List.generate(
                guide.keyInsights.length,
                (index) {
                  final badgeFg = AppTokens.warningText(context);
                  final badgeBg = isDark
                      ? const Color(0xFF3A2814)
                      : AppTokens.bpsOrange.withValues(alpha: 0.16);
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == guide.keyInsights.length - 1 ? 0 : 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: badgeBg,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: badgeFg,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            guide.keyInsights[index],
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTokens.onSurface(context),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
        ],
        if (guide.methodologyNote.isNotEmpty)
          _GuideSectionCard(
            icon: Icons.verified_outlined,
            accentColor: AppTokens.onSurfaceMuted(context),
            title: 'Catatan Konsep & Metodologi BPS',
            child: Text(
              guide.methodologyNote,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTokens.onSurfaceMuted(context),
                  ),
            ),
          ),
      ],
    ];
  }
}

class _TableMetadataCard extends StatelessWidget {
  const _TableMetadataCard({required this.table});

  final StatTableDetail table;

  @override
  Widget build(BuildContext context) {
    return SolidCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            table.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppStatusBadge(
                label: table.category,
                icon: Icons.label_outline_rounded,
                tone: AppStatusTone.info,
              ),
              AppStatusBadge(
                label: 'Tahun ${table.period}',
                icon: Icons.calendar_today_rounded,
                tone: AppStatusTone.neutral,
              ),
              AppStatusBadge(
                label: 'Satuan: ${table.unit}',
                icon: Icons.straighten_rounded,
                tone: AppStatusTone.positive,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ViewModeSwitcher extends StatelessWidget {
  const _ViewModeSwitcher({
    required this.selectedMode,
    required this.secondTabLabel,
    required this.secondTabIcon,
    required this.onChanged,
  });

  final TableViewMode selectedMode;
  final String secondTabLabel;
  final IconData secondTabIcon;
  final ValueChanged<TableViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 340 || scaledBody > 20;

        final tableButton = _SegmentButton(
          label: 'Tabel',
          icon: Icons.table_chart_outlined,
          selected: selectedMode == TableViewMode.table,
          onTap: () => onChanged(TableViewMode.table),
        );
        final chartButton = _SegmentButton(
          label: secondTabLabel,
          icon: secondTabIcon,
          selected: selectedMode == TableViewMode.chart,
          onTap: () => onChanged(TableViewMode.chart),
        );

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tableButton,
              const SizedBox(height: AppTokens.spaceXs),
              chartButton,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: tableButton),
            const SizedBox(width: AppTokens.spaceXs),
            Expanded(child: chartButton),
          ],
        );
      },
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppTokens.motionDuration(context, AppTokens.animFast);
    final bg = selected
        ? AppTokens.bpsBlueDark
        : AppTokens.solidSurface(context);
    final fg = selected ? Colors.white : AppTokens.onSurface(context);
    final border = selected
        ? AppTokens.bpsBlueDark
        : AppTokens.borderColor(context);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          side: BorderSide(color: border, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: fg),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
      return const EmptyStateView(
        title: 'Kolom tabel belum tersedia.',
        subtitle: 'Data tabel sedang disiapkan oleh BPS Kabupaten Banyuasin.',
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingBg = isDark
        ? const Color(0xFF14314A)
        : AppTokens.bpsBlue.withValues(alpha: 0.12);
    final headingFg = AppTokens.primaryText(context);
    final dataFg = AppTokens.onSurface(context);

    return DataTable2(
      columnSpacing: 18,
      horizontalMargin: 16,
      headingRowHeight: 56,
      dataRowHeight: 54,
      minWidth: (table.columns.length * 170).toDouble().clamp(540, 1600),
      fixedLeftColumns: 1,
      headingRowColor: WidgetStateProperty.all(headingBg),
      headingTextStyle: TextStyle(
        color: headingFg,
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
      dataTextStyle: TextStyle(
        color: dataFg,
        fontSize: 16,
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w500,
                  color: dataFg,
                ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chartColor = AppTokens.primaryText(context);
    final gridColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppTokens.textPrimary.withValues(alpha: 0.07);
    final axisTextColor = AppTokens.onSurfaceMuted(context);

    final values = chart.points.map((p) => p.value).toList();
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final spread = (maxVal - minVal).abs();
    final chartMinY = (minVal - (spread == 0 ? 1 : spread * 0.25))
        .clamp(0, double.infinity)
        .toDouble();
    final chartMaxY = maxVal + (spread == 0 ? 1 : spread * 0.2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          chart.yLabel.isNotEmpty ? chart.yLabel : 'Visualisasi Grafik',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: AppTokens.onSurface(context),
          ),
        ),
        const SizedBox(height: AppTokens.spaceMd),
        SizedBox(
          height: 250,
          child: chart.type == 'line'
              ? LineChart(
                  LineChartData(
                    minY: chartMinY,
                    maxY: chartMaxY,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: gridColor,
                        strokeWidth: 1,
                        dashArray: [5, 5],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: _buildTitles(chart.points, axisTextColor),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          chart.points.length,
                          (i) => FlSpot(i.toDouble(), chart.points[i].value),
                        ),
                        isCurved: true,
                        curveSmoothness: 0.35,
                        gradient: const LinearGradient(
                          colors: [AppTokens.bpsBlue, AppTokens.bpsGreen],
                        ),
                        barWidth: 4,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) =>
                              FlDotCirclePainter(
                            radius: 4.5,
                            color: Colors.white,
                            strokeWidth: 2.5,
                            strokeColor: chartColor,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AppTokens.bpsBlue.withValues(alpha: 0.22),
                              AppTokens.bpsGreen.withValues(alpha: 0.01),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: maxVal * 1.2,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: gridColor,
                        strokeWidth: 1,
                        dashArray: [5, 5],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: _buildTitles(chart.points, axisTextColor),
                    barGroups: List.generate(
                      chart.points.length,
                      (i) => BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: chart.points[i].value,
                            gradient: const LinearGradient(
                              colors: [
                                AppTokens.bpsBlue,
                                AppTokens.bpsBlueDark,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            width: 22,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        if (chart.xLabel.isNotEmpty) ...[
          const SizedBox(height: AppTokens.spaceXs),
          Center(
            child: Text(
              chart.xLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: axisTextColor,
              ),
            ),
          ),
        ],
      ],
    );
  }

  FlTitlesData _buildTitles(List<ChartPoint> points, Color labelColor) {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 54,
          getTitlesWidget: (value, meta) {
            return SideTitleWidget(
              meta: meta,
              space: 6,
              child: Text(
                meta.formattedValue,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= points.length) {
              return const SizedBox.shrink();
            }
            final label = points[index].label;
            final short =
                label.length > 10 ? '${label.substring(0, 9)}…' : label;
            return SideTitleWidget(
              meta: meta,
              space: 6,
              child: Text(
                short,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppTokens.primaryText(context);
    final bg = isDark
        ? const Color(0xFF14314A)
        : AppTokens.bpsBlue.withValues(alpha: 0.10);
    final border = isDark
        ? const Color(0xFF2D5D87)
        : AppTokens.bpsBlueDark.withValues(alpha: 0.25);

    return SolidCard(
      onTap: onTap,
      backgroundColor: bg,
      borderColor: border,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 22, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bingung arti angkanya? Lihat Grafik & Interpretasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: accent,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_rounded, size: 22, color: accent),
        ],
      ),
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
    return SolidCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 22, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceSm),
          child,
        ],
      ),
    );
  }
}

class _SourceFooterCard extends StatelessWidget {
  const _SourceFooterCard({
    required this.source,
    required this.updatedAt,
  });

  final String source;
  final String updatedAt;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.onSurfaceMuted(context);
    return SolidCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined, size: 22, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sumber: $source\nDiperbarui: $updatedAt',
              style: TextStyle(
                fontSize: 16,
                color: muted,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
