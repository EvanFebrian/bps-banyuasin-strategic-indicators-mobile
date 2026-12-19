import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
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
        const SnackBar(content: Text('Tidak dapat membuka tautan berita.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Berita')),
      body: BlocBuilder<NewsDetailCubit, NewsDetailState>(
        builder: (context, state) {
          if (state.status == NewsDetailStatus.initial ||
              state.status == NewsDetailStatus.loading) {
            return const LoadingView(message: 'Memuat isi berita...');
          }
          if (state.status == NewsDetailStatus.failure || state.item == null) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Berita tidak ditemukan.',
              onRetry: () =>
                  context.read<NewsDetailCubit>().loadDetail(newsId),
            );
          }

          final item = state.item!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.fromCache) const OfflineBanner(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF102A43),
                        height: 1.25,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.blueGrey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dirilis: ${item.releaseDate}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      item.content,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.65,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (item.sourceUrl.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openSourceUrl(context, item.sourceUrl),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Buka di Website BPS Banyuasin'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
