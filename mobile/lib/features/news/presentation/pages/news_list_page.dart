import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/news_item.dart';
import '../cubit/news_cubit.dart';

class NewsListPage extends StatefulWidget {
  const NewsListPage({super.key});

  @override
  State<NewsListPage> createState() => _NewsListPageState();
}

class _NewsListPageState extends State<NewsListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackdrop(
        child: Column(
          children: [
            AppPageHeader(
              leadingIcon: Icons.article_rounded,
              title: 'Berita Statistik',
              subtitle: 'Kabar terbaru dan Berita Resmi Statistik BPS',
              actions: [
                AppLabeledActionButton(
                  icon: Icons.refresh_rounded,
                  label: 'Muat Ulang',
                  tooltip: 'Perbarui daftar berita',
                  onPressed: () => context.read<NewsCubit>().loadNews(),
                ),
              ],
            ),
            Expanded(
              child: BlocBuilder<NewsCubit, NewsState>(
                builder: (context, state) {
                  if (state.status == NewsStatus.initial ||
                      (state.status == NewsStatus.loading &&
                          state.items.isEmpty)) {
                    return const LoadingView(
                      message: 'Sedang memuat berita terbaru...',
                    );
                  }
                  if (state.status == NewsStatus.failure &&
                      state.items.isEmpty) {
                    return ErrorRetryView(
                      message: state.errorMessage ??
                          'Daftar berita belum bisa dimuat.',
                      onRetry: () => context.read<NewsCubit>().loadNews(),
                    );
                  }

                  final hasActiveFilter = state.selectedCategory != 'Semua' ||
                      _searchController.text.isNotEmpty;

                  return RefreshIndicator(
                    onRefresh: () => context.read<NewsCubit>().loadNews(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.spaceMd,
                        AppTokens.spaceMd,
                        AppTokens.spaceMd,
                        AppTokens.spaceXl,
                      ),
                      children: [
                        if (state.fromCache) const OfflineBanner(),
                        AppTextField(
                          controller: _searchController,
                          hintText: 'Cari berita (misal: inflasi, sensus)...',
                          prefixIcon: Icons.search_rounded,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) => context
                              .read<NewsCubit>()
                              .loadNews(keyword: value),
                          onChanged: (value) {
                            if (value.isEmpty) {
                              context.read<NewsCubit>().loadNews(keyword: '');
                            }
                          },
                          onClear: () {
                            _searchController.clear();
                            context.read<NewsCubit>().loadNews(keyword: '');
                          },
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        _NewsCategoryBar(
                          selectedCategory: state.selectedCategory,
                          onSelected: (cat) =>
                              context.read<NewsCubit>().selectCategory(cat),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        if (state.items.isEmpty)
                          EmptyStateView(
                            title: 'Berita belum ditemukan',
                            subtitle:
                                'Coba gunakan kata kunci lain atau pilih kategori "Semua".',
                            icon: Icons.article_outlined,
                            action: hasActiveFilter
                                ? AppButton(
                                    label: 'Tampilkan Semua Berita',
                                    icon: Icons.restart_alt_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () {
                                      _searchController.clear();
                                      context.read<NewsCubit>().loadNews(
                                            keyword: '',
                                            category: 'Semua',
                                          );
                                    },
                                  )
                                : null,
                          )
                        else
                          ...state.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTokens.spaceSm,
                              ),
                              child: _NewsCard(
                                item: item,
                                onTap: () => context.push('/news/${item.id}'),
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

class _NewsCategoryBar extends StatelessWidget {
  const _NewsCategoryBar({
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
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
      children: NewsState.categories.map((cat) {
        final selected = selectedCategory == cat;
        final icon = switch (cat) {
          'Berita Resmi Statistik' => Icons.campaign_outlined,
          'Kegiatan' => Icons.event_note_rounded,
          'Informasi Layanan' => Icons.info_outline_rounded,
          _ => Icons.apps_rounded,
        };

        return Semantics(
          button: true,
          selected: selected,
          label: 'Filter kategori $cat',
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
                          cat,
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

class _NewsCard extends StatelessWidget {
  const _NewsCard({
    required this.item,
    required this.onTap,
  });

  final NewsItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.primaryText(context);
    final muted = AppTokens.onSurfaceMuted(context);
    final isBrs = item.category.toLowerCase().contains('resmi');
    final categoryIcon = isBrs
        ? Icons.campaign_outlined
        : item.category.toLowerCase().contains('kegiatan')
            ? Icons.event_note_rounded
            : Icons.info_outline_rounded;

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppStatusBadge(
                label: item.category,
                icon: categoryIcon,
                tone: isBrs ? AppStatusTone.warning : AppStatusTone.info,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 16, color: muted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.releaseDate,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface(context),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              color: muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Baca Selengkapnya',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_rounded, size: 20, color: accent),
            ],
          ),
        ],
      ),
    );
  }
}
