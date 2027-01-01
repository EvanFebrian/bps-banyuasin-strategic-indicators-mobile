import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/indicator_entities.dart';
import '../cubit/indicators_cubit.dart';

class IndicatorsPage extends StatefulWidget {
  const IndicatorsPage({super.key});

  @override
  State<IndicatorsPage> createState() => _IndicatorsPageState();
}

class _IndicatorsPageState extends State<IndicatorsPage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _tablesSectionKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _scrollToTables() {
    final targetContext = _tablesSectionKey.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: AppTokens.motionDuration(context),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackdrop(
        child: Column(
          children: [
            _HomeHeader(
              onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
            ),
            Expanded(
              child: BlocBuilder<IndicatorsCubit, IndicatorsState>(
                builder: (context, state) {
                  if (state.status == IndicatorsStatus.initial ||
                      (state.status == IndicatorsStatus.loading &&
                          state.indicators.isEmpty)) {
                    return const LoadingView(
                      message: 'Sedang memuat data statistik Banyuasin...',
                    );
                  }

                  if (state.status == IndicatorsStatus.failure &&
                      state.indicators.isEmpty) {
                    return ErrorRetryView(
                      message: state.errorMessage ??
                          'Terjadi gangguan saat mengambil data dari server.',
                      onRetry: () => context.read<IndicatorsCubit>().loadAll(),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.spaceMd,
                        AppTokens.spaceMd,
                        AppTokens.spaceMd,
                        AppTokens.spaceXl,
                      ),
                      children: [
                        if (state.fromCache) const OfflineBanner(),
                        _HeroHighlightCard(
                          indicatorCount: state.indicators.length,
                          tableCount: state.tables.length,
                          onExploreTables: _scrollToTables,
                        ),
                        const SizedBox(height: AppTokens.spaceLg),
                        const _SectionHeader(
                          title: 'Ringkasan Data Utama',
                          subtitle:
                              'Ketuk kartu untuk melihat tabel, grafik, dan artinya.',
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        _KpiGrid(indicators: state.indicators),
                        const SizedBox(height: AppTokens.spaceXl),
                        Container(
                          key: _tablesSectionKey,
                          child: const _SectionHeader(
                            title: 'Daftar Tabel Data',
                            subtitle:
                                'Pilih topik atau ketik kata kunci yang ingin Anda cari.',
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        AppTextField(
                          controller: _searchController,
                          hintText:
                              'Cari data (misal: penduduk, kemiskinan)...',
                          prefixIcon: Icons.search_rounded,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) =>
                              context.read<IndicatorsCubit>().search(value),
                          onChanged: (value) {
                            if (value.isEmpty) {
                              context.read<IndicatorsCubit>().search('');
                            }
                          },
                          onClear: () {
                            _searchController.clear();
                            context.read<IndicatorsCubit>().search('');
                          },
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        _CategoryFilterBar(
                          selectedCategory: state.selectedCategory,
                          bookmarkedCount: state.bookmarkedIds.length,
                          onSelected: (cat) => context
                              .read<IndicatorsCubit>()
                              .selectCategory(cat),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        if (state.tables.isEmpty)
                          EmptyStateView(
                            title: 'Tabel belum ditemukan',
                            subtitle:
                                'Coba gunakan kata kunci lain atau pilih topik "Semua".',
                            icon: Icons.table_chart_outlined,
                            action: state.selectedCategory != 'Semua' ||
                                    _searchController.text.isNotEmpty
                                ? AppButton(
                                    label: 'Tampilkan Semua Tabel',
                                    icon: Icons.restart_alt_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<IndicatorsCubit>()
                                          .selectCategory('Semua');
                                      context
                                          .read<IndicatorsCubit>()
                                          .search('');
                                    },
                                  )
                                : null,
                          )
                        else
                          ...state.tables.map(
                            (table) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTokens.spaceSm,
                              ),
                              child: _TableSummaryCard(
                                table: table,
                                isBookmarked:
                                    state.bookmarkedIds.contains(table.id),
                                onTap: () async {
                                  await context
                                      .push('/indicators/tables/${table.id}');
                                  if (context.mounted) {
                                    context
                                        .read<IndicatorsCubit>()
                                        .refreshBookmarks();
                                  }
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      leadingIcon: Icons.analytics_rounded,
      title: AppConfig.appName,
      subtitle: 'Data Statistik Resmi BPS Banyuasin',
      actions: [
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            final icon = switch (themeMode) {
              ThemeMode.dark => Icons.dark_mode_outlined,
              ThemeMode.light => Icons.light_mode_outlined,
              ThemeMode.system => Icons.brightness_auto_outlined,
            };
            return AppLabeledActionButton(
              icon: icon,
              label: 'Tampilan',
              tooltip: 'Ubah tema warna dan mode tampilan',
              onPressed: () => AppAppearanceSheet.show(context),
            );
          },
        ),
        AppLabeledActionButton(
          icon: Icons.info_outline_rounded,
          label: 'Info',
          tooltip: 'Tentang aplikasi dan kebijakan privasi',
          onPressed: () => context.push('/about'),
        ),
        AppLabeledActionButton(
          icon: Icons.refresh_rounded,
          label: 'Muat Ulang',
          tooltip: 'Perbarui data terbaru',
          onPressed: onRefresh,
        ),
      ],
    );
  }
}

class _HeroHighlightCard extends StatelessWidget {
  const _HeroHighlightCard({
    required this.indicatorCount,
    required this.tableCount,
    required this.onExploreTables,
  });

  final int indicatorCount;
  final int tableCount;
  final VoidCallback onExploreTables;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      borderColor: Colors.white.withValues(alpha: 0.38),
      gradient: const LinearGradient(
        colors: [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, color: Colors.white, size: 18),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'BPS Kabupaten Banyuasin • 1607',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          const Text(
            'Lihat Data Statistik Daerah dengan Mudah',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              height: 1.28,
            ),
          ),
          const SizedBox(height: AppTokens.spaceXs),
          Text(
            'Tersedia $indicatorCount data utama dan $tableCount tabel resmi lengkap dengan grafik serta penjelasannya.',
            style: const TextStyle(
              color: Color(0xFFF0F9FF),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          AppButton(
            label: 'Lihat Daftar Tabel Data',
            icon: Icons.table_chart_rounded,
            variant: AppButtonVariant.cta,
            fullWidth: true,
            onPressed: onExploreTables,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTokens.onSurfaceMuted(context),
              ),
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.indicators});

  final List<StrategicIndicator> indicators;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 640 && scaledBody <= 19;
        final spacing = AppTokens.spaceSm;
        final itemWidth = useTwoColumns
            ? (constraints.maxWidth - spacing) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: indicators.map((indicator) {
            return SizedBox(
              width: itemWidth,
              child: _KpiCard(
                indicator: indicator,
                onTap: () {
                  if (indicator.tableId.isNotEmpty) {
                    context.push('/indicators/tables/${indicator.tableId}');
                  }
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.indicator,
    required this.onTap,
  });

  final StrategicIndicator indicator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUp = indicator.trend == 'up';
    final isDown = indicator.trend == 'down';

    final trendTone = isUp
        ? AppStatusTone.positive
        : isDown
            ? AppStatusTone.warning
            : AppStatusTone.neutral;
    final trendIcon = isUp
        ? Icons.trending_up_rounded
        : isDown
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;
    final trendWord = isUp
        ? 'Naik'
        : isDown
            ? 'Turun'
            : 'Tetap';

    final valueColor = AppTokens.primaryText(context);
    final mutedColor = AppTokens.onSurfaceMuted(context);

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppStatusBadge(
                label: indicator.category,
                icon: Icons.label_outline_rounded,
                tone: AppStatusTone.info,
              ),
              Text(
                'Tahun ${indicator.period}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            indicator.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface(context),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                indicator.value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                  height: 1.2,
                ),
              ),
              Text(
                indicator.unit,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppStatusBadge(
                label: '$trendWord • ${indicator.change}',
                icon: trendIcon,
                tone: trendTone,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lihat Tabel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: valueColor,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.bookmarkedCount,
    required this.onSelected,
  });

  final String selectedCategory;
  final int bookmarkedCount;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = AppTokens.bpsBlueDark;
    final inactiveBg = AppTokens.solidSurface(context);
    final inactiveFg = AppTokens.onSurface(context);
    final border = isDark ? AppTokens.darkBorder : AppTokens.lightBorder;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: IndicatorsState.categories.map((cat) {
        final selected = selectedCategory == cat;
        final label = cat == 'Tersimpan' && bookmarkedCount > 0
            ? 'Tersimpan ($bookmarkedCount)'
            : cat;
        final icon = switch (cat) {
          'Tersimpan' => Icons.bookmark_rounded,
          'Kependudukan' => Icons.people_outline_rounded,
          'Sosial' => Icons.school_outlined,
          'Ekonomi' => Icons.account_balance_wallet_outlined,
          _ => Icons.apps_rounded,
        };

        return Semantics(
          button: true,
          selected: selected,
          label: 'Filter topik $label',
          child: Material(
            color: selected ? activeBg : inactiveBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              side: BorderSide(
                color: selected ? activeBg : border,
                width: 1.3,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelected(cat),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? Icons.check_circle_rounded : icon,
                        size: 20,
                        color: selected ? Colors.white : inactiveFg,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : inactiveFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _TableSummaryCard extends StatelessWidget {
  const _TableSummaryCard({
    required this.table,
    required this.isBookmarked,
    required this.onTap,
  });

  final StatTableSummary table;
  final bool isBookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppTokens.primaryText(context);
    final iconBg = isDark
        ? const Color(0xFF14314A)
        : AppTokens.bpsBlue.withValues(alpha: 0.12);

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.table_chart_rounded,
                  color: accent,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  table.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface(context),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Topik: ${table.category} • Tahun ${table.period} • Satuan: ${table.unit}',
            style: TextStyle(
              fontSize: 16,
              color: AppTokens.onSurfaceMuted(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isBookmarked)
                const AppStatusBadge(
                  label: 'Tersimpan',
                  icon: Icons.bookmark_rounded,
                  tone: AppStatusTone.warning,
                )
              else
                const SizedBox.shrink(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Buka Tabel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: accent,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
