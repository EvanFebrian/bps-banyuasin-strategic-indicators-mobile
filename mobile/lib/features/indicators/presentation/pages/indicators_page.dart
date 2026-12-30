import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConfig.appName),
            Text(
              AppConfig.appSubtitle,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final icon = switch (themeMode) {
                ThemeMode.dark => Icons.dark_mode_outlined,
                ThemeMode.light => Icons.light_mode_outlined,
                ThemeMode.system => Icons.brightness_auto_outlined,
              };
              return PopupMenuButton<ThemeMode>(
                tooltip: 'Ubah tema tampilan',
                icon: Icon(icon),
                onSelected: (mode) =>
                    context.read<ThemeCubit>().setThemeMode(mode),
                itemBuilder: (context) => [
                  CheckedPopupMenuItem(
                    value: ThemeMode.system,
                    checked: themeMode == ThemeMode.system,
                    child: const Text('Ikuti Sistem'),
                  ),
                  CheckedPopupMenuItem(
                    value: ThemeMode.light,
                    checked: themeMode == ThemeMode.light,
                    child: const Text('Mode Terang'),
                  ),
                  CheckedPopupMenuItem(
                    value: ThemeMode.dark,
                    checked: themeMode == ThemeMode.dark,
                    child: const Text('Mode Gelap'),
                  ),
                ],
              );
            },
          ),
          IconButton(
            tooltip: 'Tentang & Kebijakan Privasi',
            onPressed: () => context.push('/about'),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => context.read<IndicatorsCubit>().loadAll(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocBuilder<IndicatorsCubit, IndicatorsState>(
        builder: (context, state) {
          if (state.status == IndicatorsStatus.initial ||
              (state.status == IndicatorsStatus.loading &&
                  state.indicators.isEmpty)) {
            return const LoadingView(
              message: 'Memuat indikator strategis Banyuasin...',
            );
          }

          if (state.status == IndicatorsStatus.failure &&
              state.indicators.isEmpty) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Terjadi kesalahan.',
              onRetry: () => context.read<IndicatorsCubit>().loadAll(),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                if (state.fromCache) const OfflineBanner(),
                _buildHeroBanner(),
                const SizedBox(height: 18),
                const _SectionTitle(
                  title: 'Indikator Strategis Utama',
                  subtitle: 'Ketuk kartu untuk membuka tabel & grafik detail',
                ),
                const SizedBox(height: 10),
                _KpiGrid(indicators: state.indicators),
                const SizedBox(height: 22),
                const _SectionTitle(
                  title: 'Tabel Data Strategis',
                  subtitle: 'Filter kategori atau cari judul tabel',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) =>
                      context.read<IndicatorsCubit>().search(value),
                  onChanged: (value) {
                    if (value.isEmpty) {
                      context.read<IndicatorsCubit>().search('');
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari tabel (mis. penduduk, IPM, kemiskinan)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              context.read<IndicatorsCubit>().search('');
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: IndicatorsState.categories.map((cat) {
                      final selected = state.selectedCategory == cat;
                      final label = cat == 'Tersimpan' &&
                              state.bookmarkedIds.isNotEmpty
                          ? 'Tersimpan (${state.bookmarkedIds.length})'
                          : cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) =>
                              context.read<IndicatorsCubit>().selectCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (state.tables.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: EmptyStateView(
                      title: 'Tabel tidak ditemukan',
                      subtitle:
                          'Coba ubah kata kunci pencarian atau pilih kategori "Semua".',
                      icon: Icons.table_chart_outlined,
                    ),
                  )
                else
                  ...state.tables.map(
                    (table) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TableSummaryCard(
                        table: table,
                        isBookmarked: state.bookmarkedIds.contains(table.id),
                        onTap: () async {
                          await context.push('/indicators/tables/${table.id}');
                          if (context.mounted) {
                            context.read<IndicatorsCubit>().refreshBookmarks();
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
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.analytics_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Statistik Resmi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kabupaten Banyuasin (Kode Wilayah 1607)',
                  style: TextStyle(
                    color: Color(0xFFE3F2FD),
                    fontSize: 12.5,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
        final itemWidth =
            (constraints.maxWidth - ((crossAxisCount - 1) * 10)) / crossAxisCount;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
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
    final colorScheme = Theme.of(context).colorScheme;
    final isUp = indicator.trend == 'up';
    final isDown = indicator.trend == 'down';
    final badgeColor = isUp
        ? AppTheme.accentGreen
        : isDown
            ? AppTheme.accentOrange
            : colorScheme.onSurfaceVariant;
    final trendIcon = isUp
        ? Icons.trending_up_rounded
        : isDown
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                indicator.category.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                indicator.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                indicator.value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                ),
              ),
              Text(
                '${indicator.unit} • ${indicator.period}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(trendIcon, size: 15, color: badgeColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      indicator.change,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.table_chart_rounded,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      table.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${table.category} • Periode ${table.period} • Satuan: ${table.unit}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isBookmarked) ...[
                const Icon(
                  Icons.bookmark_rounded,
                  size: 18,
                  color: AppTheme.accentOrange,
                ),
                const SizedBox(width: 4),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.blueGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
