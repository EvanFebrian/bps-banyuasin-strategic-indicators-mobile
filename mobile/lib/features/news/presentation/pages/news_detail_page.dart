import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../cubit/news_cubit.dart';

class NewsDetailPage extends StatelessWidget {
  const NewsDetailPage({super.key, required this.newsId});

  final String newsId;

  Future<void> _openSourceUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan belum bisa dibuka. Pastikan browser dan internet di HP Anda aktif.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackdrop(
        child: Column(
          children: [
            AppPageHeader(
              title: 'Baca Berita',
              subtitle: 'Informasi resmi BPS Kabupaten Banyuasin',
              onBack: () => Navigator.of(context).maybePop(),
              backLabel: 'Kembali',
            ),
            Expanded(
              child: BlocBuilder<NewsDetailCubit, NewsDetailState>(
                builder: (context, state) {
                  if (state.status == NewsDetailStatus.initial ||
                      state.status == NewsDetailStatus.loading) {
                    return const LoadingView(
                      message: 'Sedang memuat isi berita...',
                    );
                  }
                  if (state.status == NewsDetailStatus.failure ||
                      state.item == null) {
                    return ErrorRetryView(
                      message: state.errorMessage ?? 'Berita tidak ditemukan.',
                      onRetry: () =>
                          context.read<NewsDetailCubit>().loadDetail(newsId),
                    );
                  }

                  final item = state.item!;
                  final isBrs = item.category.toLowerCase().contains('resmi');

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceMd,
                      AppTokens.spaceMd,
                      AppTokens.spaceMd,
                      AppTokens.spaceXl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.fromCache) const OfflineBanner(),
                        SolidCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  AppStatusBadge(
                                    label: item.category,
                                    icon: isBrs
                                        ? Icons.campaign_outlined
                                        : Icons.article_outlined,
                                    tone: isBrs
                                        ? AppStatusTone.warning
                                        : AppStatusTone.info,
                                  ),
                                  AppStatusBadge(
                                    label: 'Dirilis: ${item.releaseDate}',
                                    icon: Icons.calendar_today_rounded,
                                    tone: AppStatusTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTokens.spaceSm),
                              Text(
                                item.title,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        SolidCard(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            item.content,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.7,
                              color: AppTokens.onSurface(context),
                            ),
                          ),
                        ),
                        if (item.sourceUrl.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.spaceLg),
                          AppButton(
                            label: 'Buka di Website Resmi BPS',
                            icon: Icons.open_in_new_rounded,
                            variant: AppButtonVariant.primary,
                            fullWidth: true,
                            onPressed: () =>
                                _openSourceUrl(context, item.sourceUrl),
                          ),
                        ],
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
