import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_state_view.dart';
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
      appBar: AppBar(
        title: const Text('Berita & BRS'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => context.read<NewsCubit>().loadNews(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocBuilder<NewsCubit, NewsState>(
        builder: (context, state) {
          if (state.status == NewsStatus.initial ||
              (state.status == NewsStatus.loading && state.items.isEmpty)) {
            return const LoadingView(message: 'Memuat berita terbaru...');
          }
          if (state.status == NewsStatus.failure && state.items.isEmpty) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Terjadi kesalahan.',
              onRetry: () => context.read<NewsCubit>().loadNews(),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) =>
                          context.read<NewsCubit>().loadNews(keyword: value),
                      onChanged: (value) {
                        if (value.isEmpty) {
                          context.read<NewsCubit>().loadNews(keyword: '');
                        }
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari berita atau rilis statistik...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  context
                                      .read<NewsCubit>()
                                      .loadNews(keyword: '');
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
                        children: NewsState.categories.map((cat) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: state.selectedCategory == cat,
                              onSelected: (_) =>
                                  context.read<NewsCubit>().selectCategory(cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<NewsCubit>().loadNews(),
                  child: state.items.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            EmptyStateView(
                              title: 'Berita tidak ditemukan',
                              subtitle: 'Coba kata kunci lain.',
                              icon: Icons.article_outlined,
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
                            final item = state
                                .items[state.fromCache ? index - 1 : index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => context.push('/news/${item.id}'),
                                  child: Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accentOrange
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                item.category,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFFE65100),
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            Icon(
                                              Icons.calendar_today_rounded,
                                              size: 13,
                                              color: Colors.blueGrey.shade500,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              item.releaseDate,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.blueGrey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF102A43),
                                            height: 1.3,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.summary,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.blueGrey.shade700,
                                            height: 1.4,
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
