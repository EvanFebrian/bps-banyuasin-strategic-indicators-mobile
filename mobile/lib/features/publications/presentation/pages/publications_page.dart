import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_state_view.dart';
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
      appBar: AppBar(
        title: const Text('Publikasi Statistik'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => context.read<PublicationsCubit>().loadPublications(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocBuilder<PublicationsCubit, PublicationsState>(
        builder: (context, state) {
          if (state.status == PublicationsStatus.initial ||
              (state.status == PublicationsStatus.loading &&
                  state.items.isEmpty)) {
            return const LoadingView(message: 'Memuat katalog publikasi...');
          }
          if (state.status == PublicationsStatus.failure &&
              state.items.isEmpty) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Terjadi kesalahan.',
              onRetry: () =>
                  context.read<PublicationsCubit>().loadPublications(),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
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
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari publikasi (mis. Dalam Angka, PDRB)...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  context
                                      .read<PublicationsCubit>()
                                      .loadPublications(keyword: '');
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear_rounded),
                              )
                            : null,
                      ),
                    ),
                    if (state.availableYears.length > 1) ...[
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: state.availableYears.map((year) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(year),
                                selected: state.selectedYear == year,
                                onSelected: (_) => context
                                    .read<PublicationsCubit>()
                                    .selectYear(year),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<PublicationsCubit>().loadPublications(),
                  child: state.items.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            EmptyStateView(
                              title: 'Publikasi tidak ditemukan',
                              subtitle: 'Coba ubah kata kunci pencarian.',
                              icon: Icons.menu_book_outlined,
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount:
                              state.items.length + (state.fromCache ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (state.fromCache && index == 0) {
                              return const OfflineBanner();
                            }
                            final pub = state
                                .items[state.fromCache ? index - 1 : index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      context.push('/publications/${pub.id}'),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _CoverThumbnail(coverUrl: pub.coverUrl),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                pub.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF102A43),
                                                  height: 1.3,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                'Katalog: ${pub.catalogNo}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      Colors.blueGrey.shade600,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .calendar_today_rounded,
                                                    size: 12.5,
                                                    color: Colors
                                                        .blueGrey.shade500,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    pub.releaseDate,
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: Colors
                                                          .blueGrey.shade600,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 7,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme
                                                          .accentGreen
                                                          .withValues(
                                                              alpha: 0.12),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      'PDF • ${pub.fileSize}',
                                                      style: const TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppTheme
                                                            .accentGreen,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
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
      width: 64,
      height: 86,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, color: Colors.white, size: 28),
          SizedBox(height: 4),
          Text(
            'BPS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );

    if (coverUrl.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        coverUrl,
        width: 64,
        height: 86,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}
