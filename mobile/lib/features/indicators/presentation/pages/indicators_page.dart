import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_header.dart';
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
        child: BlocBuilder<IndicatorsCubit, IndicatorsState>(
          builder: (context, state) {
            if (state.status == IndicatorsStatus.initial ||
                (state.status == IndicatorsStatus.loading &&
                    state.indicators.isEmpty)) {
              return Column(
                children: [
                  _GreetingHeader(
                    onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
                  ),
                  const Expanded(
                    child: LoadingView(
                      message: 'Sedang memuat data statistik Banyuasin...',
                    ),
                  ),
                ],
              );
            }

            if (state.status == IndicatorsStatus.failure &&
                state.indicators.isEmpty) {
              return Column(
                children: [
                  _GreetingHeader(
                    onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
                  ),
                  Expanded(
                    child: ErrorRetryView(
                      message: state.errorMessage ??
                          'Terjadi gangguan saat mengambil data dari server.',
                      onRetry: () => context.read<IndicatorsCubit>().loadAll(),
                    ),
                  ),
                ],
              );
            }

            final featured =
                state.indicators.isNotEmpty ? state.indicators.first : null;

            return Column(
              children: [
                _GreetingHeader(
                  onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => context.read<IndicatorsCubit>().loadAll(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
                      children: [
                        if (state.fromCache) const OfflineBanner(),
                        _FeaturedHeroCard(
                          featured: featured,
                          indicatorCount: state.indicators.length,
                          tableCount: state.tables.length,
                          onOpenFeatured: () {
                            if (featured != null &&
                                featured.tableId.isNotEmpty) {
                              context.push(
                                '/indicators/tables/${featured.tableId}',
                              );
                            } else {
                              _scrollToTables();
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        _QuickActionsRow(onExploreTables: _scrollToTables),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                'Ringkasan Data Utama',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppTokens.onSurface(context),
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            _MiniActionPill(
                              label: 'Lihat Tabel',
                              onTap: _scrollToTables,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...state.indicators.map(
                          (indicator) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _IndicatorRowCard(
                              indicator: indicator,
                              onTap: () {
                                if (indicator.tableId.isNotEmpty) {
                                  context.push(
                                    '/indicators/tables/${indicator.tableId}',
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          key: _tablesSectionKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daftar Tabel Data',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppTokens.onSurface(context),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pilih topik atau cari data yang dibutuhkan',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: AppTokens.onSurfaceMuted(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _SearchBoxWrapper(
                          child: AppTextField(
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
                        ),
                        const SizedBox(height: 12),
                        _CategoryFilterBar(
                          selectedCategory: state.selectedCategory,
                          bookmarkedCount: state.bookmarkedIds.length,
                          onSelected: (cat) => context
                              .read<IndicatorsCubit>()
                              .selectCategory(cat),
                        ),
                        const SizedBox(height: 12),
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
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _TableRowCard(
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
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            final icon = switch (themeMode) {
              ThemeMode.dark => Icons.dark_mode_outlined,
              ThemeMode.light => Icons.light_mode_outlined,
              ThemeMode.system => Icons.brightness_auto_outlined,
            };
            return AppCompactIconButton(
              icon: icon,
              iconColor: AppTokens.primaryText(context),
              tooltip: 'Tampilan',
              onTap: () => AppAppearanceSheet.show(context),
            );
          },
        ),
        const SizedBox(width: 4),
        AppCompactIconButton(
          icon: Icons.info_outline_rounded,
          iconColor: AppTokens.successText(context),
          tooltip: 'Info',
          onTap: () => context.push('/about'),
        ),
        const SizedBox(width: 4),
        AppCompactIconButton(
          icon: Icons.refresh_rounded,
          iconColor: AppTokens.warningText(context),
          tooltip: 'Muat Ulang',
          onTap: onRefresh,
        ),
      ],
    );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat Datang di',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ),
        Text(
          AppConfig.appName,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTokens.onSurface(context),
            letterSpacing: -0.3,
            height: 1.18,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'BPS Banyuasin • 1607',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ),
      ],
    );

    final leadingRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const BpsLogoBadge(size: 44),
        const SizedBox(width: 11),
        Expanded(child: titleBlock),
      ],
    );

    return GlassCard(
      blurSigma: 18,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        colors: isDark
            ? [
                AppTokens.darkSurface.withValues(alpha: 0.90),
                const Color(0xFF0F2235).withValues(alpha: 0.86),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                const Color(0xFFF5FAFF).withValues(alpha: 0.88),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.95),
      shadows: [
        BoxShadow(
          color: (isDark ? Colors.black : AppTokens.bpsBlueDark)
              .withValues(alpha: isDark ? 0.30 : 0.09),
          blurRadius: 18,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackVertically =
                  constraints.maxWidth < 380 && scaledBody > 20;
              if (stackVertically) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leadingRow,
                    const SizedBox(height: 8),
                    actionButtons,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: leadingRow),
                  const SizedBox(width: 8),
                  actionButtons,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MiniActionPill extends StatelessWidget {
  const _MiniActionPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTokens.bpsBlueDark,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu sorotan utama biru BPS yang bersih dan berwibawa,
/// dengan pendaran hijau lembut, lencana tren kontras tinggi, dan tombol oranye.
class _FeaturedHeroCard extends StatelessWidget {
  const _FeaturedHeroCard({
    required this.featured,
    required this.indicatorCount,
    required this.tableCount,
    required this.onOpenFeatured,
  });

  final StrategicIndicator? featured;
  final int indicatorCount;
  final int tableCount;
  final VoidCallback onOpenFeatured;

  @override
  Widget build(BuildContext context) {
    final isUp = featured?.trend == 'up';
    final isDown = featured?.trend == 'down';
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
    final trendBg = isUp
        ? const Color(0xFF2E6B12)
        : isDown
            ? AppTokens.bpsOrangeDark
            : Colors.white.withValues(alpha: 0.20);

    return GlassCard(
      borderRadius: BorderRadius.circular(28),
      borderColor: Colors.white.withValues(alpha: 0.32),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0093DD),
          Color(0xFF006FB3),
          Color(0xFF00528A),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.56, 1.0],
      ),
      shadows: [
        BoxShadow(
          color: const Color(0xFF006FB3).withValues(alpha: 0.28),
          blurRadius: 28,
          spreadRadius: -4,
          offset: const Offset(0, 14),
        ),
      ],
      child: Stack(
        children: [
          Positioned(
            bottom: -70,
            right: -30,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTokens.bpsGreen.withValues(alpha: 0.30),
                      AppTokens.bpsGreen.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'SOROTAN UTAMA',
                      style: TextStyle(
                        color: Color(0xFFDCF1FE),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius:
                            BorderRadius.circular(AppTokens.radiusPill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.32),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'BPS 1607',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (featured != null) ...[
                  Text(
                    featured!.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(
                        featured!.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.12,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          '${featured!.unit} • ${featured!.period}',
                          style: const TextStyle(
                            color: Color(0xFFE0F2FE),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: trendBg,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusPill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(trendIcon, color: Colors.white, size: 17),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                '$trendWord • ${featured!.change}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _HeroCtaPill(
                        label: 'Lihat Grafik',
                        onTap: onOpenFeatured,
                      ),
                    ],
                  ),
                ] else ...[
                  const Text(
                    'Data Statistik Resmi Kabupaten Banyuasin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tersedia $indicatorCount data utama dan $tableCount tabel resmi.',
                    style: const TextStyle(
                      color: Color(0xFFE0F2FE),
                      fontSize: 15.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _HeroCtaPill(
                    label: 'Lihat Daftar Tabel',
                    onTap: onOpenFeatured,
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

class _HeroCtaPill extends StatelessWidget {
  const _HeroCtaPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD97706), AppTokens.bpsOrangeDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        boxShadow: [
          BoxShadow(
            color: AppTokens.bpsOrange.withValues(alpha: 0.32),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.north_east_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 4 kartu pintasan kaca susu (menyerupai Add / Category / Insights / Export di referensi).
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({required this.onExploreTables});

  final VoidCallback onExploreTables;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);

    final actions = [
      _QuickActionTile(
        label: 'Tabel',
        icon: Icons.table_chart_rounded,
        bgColor: isDark ? const Color(0xFF14314A) : const Color(0xFFDDF0FC),
        iconColor: isDark ? AppTokens.darkBlueAccent : AppTokens.bpsBlueDark,
        onTap: onExploreTables,
      ),
      _QuickActionTile(
        label: 'Berita',
        icon: Icons.article_rounded,
        bgColor: isDark ? const Color(0xFF3A2814) : const Color(0xFFFDEBD5),
        iconColor:
            isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark,
        onTap: () => context.go('/news'),
      ),
      _QuickActionTile(
        label: 'Publikasi',
        icon: Icons.menu_book_rounded,
        bgColor: isDark ? const Color(0xFF1A3420) : const Color(0xFFE0F4D5),
        iconColor: isDark ? AppTokens.darkGreenAccent : AppTokens.bpsGreenDark,
        onTap: () => context.go('/publications'),
      ),
      _QuickActionTile(
        label: 'Layanan',
        icon: Icons.support_agent_rounded,
        bgColor: isDark ? const Color(0xFF14343B) : const Color(0xFFDCF2F6),
        iconColor: isDark ? AppTokens.darkBlueAccent : AppTokens.bpsBlueDark,
        onTap: () => context.go('/service-request'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useFourCols = constraints.maxWidth >= 320 && scaledBody <= 19;
        if (useFourCols) {
          return Row(
            children: List.generate(actions.length, (i) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: i == 0 ? 0 : 4,
                    right: i == actions.length - 1 ? 0 : 4,
                  ),
                  child: actions[i],
                ),
              );
            }),
          );
        }

        final itemWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: actions
              .map((tile) => SizedBox(width: itemWidth, child: tile))
              .toList(),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      blurSigma: 14,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      semanticLabel: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: iconColor.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPalette {
  const _CategoryPalette({
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final Color bg;
  final Color fg;
  final IconData icon;

  static _CategoryPalette of(BuildContext context, String category) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lower = category.toLowerCase();
    if (lower.contains('sosial')) {
      return _CategoryPalette(
        bg: isDark ? const Color(0xFF1A3420) : const Color(0xFFEAF7E2),
        fg: isDark ? AppTokens.darkGreenAccent : AppTokens.bpsGreenDark,
        icon: Icons.school_rounded,
      );
    }
    if (lower.contains('ekonomi')) {
      return _CategoryPalette(
        bg: isDark ? const Color(0xFF3A2814) : const Color(0xFFFFF2E2),
        fg: isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark,
        icon: Icons.account_balance_wallet_rounded,
      );
    }
    return _CategoryPalette(
      bg: isDark ? const Color(0xFF14314A) : const Color(0xFFE6F4FD),
      fg: isDark ? AppTokens.darkBlueAccent : AppTokens.bpsBlueDark,
      icon: Icons.people_rounded,
    );
  }
}

class _IndicatorRowCard extends StatelessWidget {
  const _IndicatorRowCard({
    required this.indicator,
    required this.onTap,
  });

  final StrategicIndicator indicator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _CategoryPalette.of(context, indicator.category);
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);
    final isUp = indicator.trend == 'up';
    final isDown = indicator.trend == 'down';
    final trendColor = isUp
        ? AppTokens.successText(context)
        : isDown
            ? AppTokens.warningText(context)
            : AppTokens.onSurfaceMuted(context);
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

    final iconBox = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(palette.icon, size: 23, color: palette.fg),
    );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              indicator.title,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: AppTokens.onSurface(context),
                height: 1.25,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: palette.bg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                indicator.period,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: palette.fg,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          indicator.category,
          style: TextStyle(
            fontSize: 14.5,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ),
      ],
    );

    final valueBlock = Column(
      crossAxisAlignment:
          scaledBody > 19 ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          indicator.value,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTokens.onSurface(context),
            height: 1.2,
          ),
        ),
        Text(
          indicator.unit,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(trendIcon, size: 15, color: trendColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                '$trendWord ${indicator.change}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: trendColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: scaledBody > 19
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    iconBox,
                    const SizedBox(width: 12),
                    Expanded(child: titleBlock),
                  ],
                ),
                const SizedBox(height: 10),
                valueBlock,
              ],
            )
          : Row(
              children: [
                iconBox,
                const SizedBox(width: 12),
                Expanded(child: titleBlock),
                const SizedBox(width: 10),
                Flexible(child: valueBlock),
              ],
            ),
    );
  }
}

class _SearchBoxWrapper extends StatelessWidget {
  const _SearchBoxWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppTokens.textPrimary)
                .withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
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
    final inactiveBg = isDark
        ? AppTokens.darkSurface.withValues(alpha: 0.90)
        : Colors.white.withValues(alpha: 0.90);
    final inactiveFg = AppTokens.onSurface(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: List.generate(IndicatorsState.categories.length, (idx) {
          final cat = IndicatorsState.categories[idx];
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
          final activeColor = switch (cat) {
            'Tersimpan' || 'Ekonomi' => AppTokens.bpsOrangeDark,
            'Sosial' => AppTokens.bpsGreenDark,
            _ => AppTokens.bpsBlueDark,
          };
          final iconTint = switch (cat) {
            'Tersimpan' || 'Ekonomi' => AppTokens.bpsOrange,
            'Sosial' => AppTokens.bpsGreen,
            _ => AppTokens.bpsBlue,
          };

          return Padding(
            padding: EdgeInsets.only(
              right: idx == IndicatorsState.categories.length - 1 ? 0 : 8,
            ),
            child: Semantics(
              button: true,
              selected: selected,
              label: 'Filter topik $label',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(cat),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected ? activeColor : inactiveBg,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      border: selected
                          ? null
                          : Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.white,
                            ),
                      boxShadow: [
                        BoxShadow(
                          color: (selected ? activeColor : AppTokens.textPrimary)
                              .withValues(
                            alpha: selected ? 0.22 : (isDark ? 0.18 : 0.045),
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? Icons.check_circle_rounded : icon,
                            size: 16,
                            color: selected ? Colors.white : iconTint,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : inactiveFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TableRowCard extends StatelessWidget {
  const _TableRowCard({
    required this.table,
    required this.isBookmarked,
    required this.onTap,
  });

  final StatTableSummary table;
  final bool isBookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _CategoryPalette.of(context, table.category);

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: palette.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.table_chart_rounded, size: 22, color: palette.fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  table.title,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface(context),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${table.category} • ${table.period} • ${table.unit}',
                      style: TextStyle(
                        fontSize: 14.5,
                        color: AppTokens.onSurfaceMuted(context),
                      ),
                    ),
                    if (isBookmarked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bookmark_rounded,
                              size: 13,
                              color: AppTokens.bpsOrangeDark,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Tersimpan',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.bpsOrangeDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.chevron_right_rounded,
            size: 24,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ],
      ),
    );
  }
}
