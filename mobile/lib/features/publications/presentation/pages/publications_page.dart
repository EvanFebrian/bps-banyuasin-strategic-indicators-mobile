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
import '../../domain/entities/publication_item.dart';
import '../cubit/publications_cubit.dart';

class PublicationsPage extends StatefulWidget {
  const PublicationsPage({super.key});

  @override
  State<PublicationsPage> createState() => _PublicationsPageState();
}

class _PublicationsPageState extends State<PublicationsPage> {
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
              leadingIcon: Icons.menu_book_rounded,
              title: 'Publikasi Statistik',
              subtitle: 'Buku dan laporan statistik resmi BPS Banyuasin',
              actions: [
                AppLabeledActionButton(
                  icon: Icons.refresh_rounded,
                  label: 'Muat Ulang',
                  tooltip: 'Perbarui daftar publikasi',
                  onPressed: () =>
                      context.read<PublicationsCubit>().loadPublications(),
                ),
              ],
            ),
            Expanded(
              child: BlocBuilder<PublicationsCubit, PublicationsState>(
                builder: (context, state) {
                  if (state.status == PublicationsStatus.initial ||
                      (state.status == PublicationsStatus.loading &&
                          state.items.isEmpty)) {
                    return const LoadingView(
                      message: 'Sedang memuat daftar publikasi...',
                    );
                  }
                  if (state.status == PublicationsStatus.failure &&
                      state.items.isEmpty) {
                    return ErrorRetryView(
                      message: state.errorMessage ??
                          'Daftar publikasi belum bisa dimuat.',
                      onRetry: () =>
                          context.read<PublicationsCubit>().loadPublications(),
                    );
                  }

                  final hasActiveFilter = state.selectedYear != 'Semua' ||
                      _searchController.text.isNotEmpty;

                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<PublicationsCubit>().loadPublications(),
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
                          hintText: 'Cari buku (misal: Dalam Angka, PDRB)...',
                          prefixIcon: Icons.search_rounded,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) => context
                              .read<PublicationsCubit>()
                              .loadPublications(keyword: value),
                          onChanged: (value) {
                            if (value.isEmpty) {
                              context
                                  .read<PublicationsCubit>()
                                  .loadPublications(keyword: '');
                            }
                          },
                          onClear: () {
                            _searchController.clear();
                            context
                                .read<PublicationsCubit>()
                                .loadPublications(keyword: '');
                          },
                        ),
                        if (state.availableYears.length > 1) ...[
                          const SizedBox(height: AppTokens.spaceSm),
                          _YearFilterBar(
                            years: state.availableYears,
                            selectedYear: state.selectedYear,
                            onSelected: (year) => context
                                .read<PublicationsCubit>()
                                .selectYear(year),
                          ),
                        ],
                        const SizedBox(height: AppTokens.spaceMd),
                        if (state.items.isEmpty)
                          EmptyStateView(
                            title: 'Publikasi belum ditemukan',
                            subtitle:
                                'Coba gunakan kata kunci lain atau pilih tahun "Semua".',
                            icon: Icons.menu_book_outlined,
                            action: hasActiveFilter
                                ? AppButton(
                                    label: 'Tampilkan Semua Publikasi',
                                    icon: Icons.restart_alt_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<PublicationsCubit>()
                                          .selectYear('Semua');
                                      context
                                          .read<PublicationsCubit>()
                                          .loadPublications(keyword: '');
                                    },
                                  )
                                : null,
                          )
                        else
                          ...state.items.map(
                            (pub) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTokens.spaceSm,
                              ),
                              child: _PublicationCard(
                                publication: pub,
                                onTap: () =>
                                    context.push('/publications/${pub.id}'),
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

class _YearFilterBar extends StatelessWidget {
  const _YearFilterBar({
    required this.years,
    required this.selectedYear,
    required this.onSelected,
  });

  final List<String> years;
  final String selectedYear;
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
      children: years.map((year) {
        final selected = selectedYear == year;
        return Semantics(
          button: true,
          selected: selected,
          label: 'Filter tahun $year',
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
              onTap: () => onSelected(year),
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
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.calendar_today_rounded,
                        size: 18,
                        color: selected ? Colors.white : inactiveFg,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          year,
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

class _PublicationCard extends StatelessWidget {
  const _PublicationCard({
    required this.publication,
    required this.onTap,
  });

  final PublicationItem publication;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.primaryText(context);
    final muted = AppTokens.onSurfaceMuted(context);

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoverThumbnail(coverUrl: publication.coverUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      publication.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.onSurface(context),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No. Katalog: ${publication.catalogNo}',
                      style: TextStyle(
                        fontSize: 15,
                        color: muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppStatusBadge(
                label: 'PDF • ${publication.fileSize}',
                icon: Icons.picture_as_pdf_outlined,
                tone: AppStatusTone.positive,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 16, color: muted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      publication.releaseDate,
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Lihat Detail & Unduh',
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

class _CoverThumbnail extends StatelessWidget {
  const _CoverThumbnail({required this.coverUrl});

  final String coverUrl;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 68,
      height: 92,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, color: Colors.white, size: 30),
          SizedBox(height: 4),
          Text(
            'BPS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );

    if (coverUrl.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        coverUrl,
        width: 68,
        height: 92,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}
