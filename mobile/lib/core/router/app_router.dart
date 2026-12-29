import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/presentation/pages/about_page.dart';
import '../../features/indicators/presentation/cubit/indicators_cubit.dart';
import '../../features/indicators/presentation/cubit/table_detail_cubit.dart';
import '../../features/indicators/presentation/pages/indicators_page.dart';
import '../../features/indicators/presentation/pages/table_detail_page.dart';
import '../../features/news/presentation/cubit/news_cubit.dart';
import '../../features/news/presentation/pages/news_detail_page.dart';
import '../../features/news/presentation/pages/news_list_page.dart';
import '../../features/publications/presentation/cubit/publications_cubit.dart';
import '../../features/publications/presentation/pages/publication_detail_page.dart';
import '../../features/publications/presentation/pages/publications_page.dart';
import '../../features/service_request/presentation/cubit/service_request_cubit.dart';
import '../../features/service_request/presentation/pages/service_request_page.dart';
import '../../features/survey/presentation/cubit/survey_cubit.dart';
import '../../features/survey/presentation/pages/survey_page.dart';
import '../di/injection.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/indicators',
    routes: [
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/indicators',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<IndicatorsCubit>()..loadAll(),
                  child: const IndicatorsPage(),
                ),
                routes: [
                  GoRoute(
                    path: 'tables/:id',
                    builder: (context, state) {
                      final tableId = state.pathParameters['id'] ?? '';
                      return BlocProvider(
                        create: (_) =>
                            sl<TableDetailCubit>()..loadTable(tableId),
                        child: TableDetailPage(tableId: tableId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/news',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<NewsCubit>()..loadNews(),
                  child: const NewsListPage(),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final newsId = state.pathParameters['id'] ?? '';
                      return BlocProvider(
                        create: (_) =>
                            sl<NewsDetailCubit>()..loadDetail(newsId),
                        child: NewsDetailPage(newsId: newsId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/publications',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<PublicationsCubit>()..loadPublications(),
                  child: const PublicationsPage(),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final pubId = state.pathParameters['id'] ?? '';
                      return BlocProvider(
                        create: (_) =>
                            sl<PublicationDetailCubit>()..loadDetail(pubId),
                        child: PublicationDetailPage(publicationId: pubId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/service-request',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ServiceRequestCubit>(),
                  child: const ServiceRequestPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/survey',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<SurveyCubit>()..loadSummary(),
                  child: const SurveyPage(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Indikator',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Berita',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Publikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review_outlined),
            selectedIcon: Icon(Icons.rate_review_rounded),
            label: 'Survei',
          ),
        ],
      ),
    );
  }
}
