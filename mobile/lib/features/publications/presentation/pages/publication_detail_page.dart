import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../cubit/publications_cubit.dart';

class PublicationDetailPage extends StatelessWidget {
  const PublicationDetailPage({super.key, required this.publicationId});

  final String publicationId;

  Future<void> _openPdf(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka berkas publikasi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Publikasi')),
      body: BlocBuilder<PublicationDetailCubit, PublicationDetailState>(
        builder: (context, state) {
          if (state.status == PublicationDetailStatus.initial ||
              state.status == PublicationDetailStatus.loading) {
            return const LoadingView(message: 'Memuat detail publikasi...');
          }
          if (state.status == PublicationDetailStatus.failure ||
              state.item == null) {
            return ErrorRetryView(
              message: state.errorMessage ?? 'Publikasi tidak ditemukan.',
              onRetry: () => context
                  .read<PublicationDetailCubit>()
                  .loadDetail(publicationId),
            );
          }

          final pub = state.item!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.fromCache) const OfflineBanner(),
                Text(
                  pub.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF102A43),
                        height: 1.25,
                      ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _MetaRow(label: 'No. Katalog', value: pub.catalogNo),
                        const Divider(height: 18),
                        _MetaRow(
                          label: 'No. Publikasi',
                          value: pub.publicationNo,
                        ),
                        const Divider(height: 18),
                        _MetaRow(label: 'ISSN / ISBN', value: pub.issn),
                        const Divider(height: 18),
                        _MetaRow(label: 'Tanggal Rilis', value: pub.releaseDate),
                        const Divider(height: 18),
                        _MetaRow(label: 'Ukuran Berkas', value: pub.fileSize),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Abstraksi',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      pub.abstractText,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Sitasi / Kutipan Publikasi',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          pub.toCitationText(),
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: pub.toCitationText()),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Kutipan publikasi berhasil disalin.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.content_copy_rounded, size: 18),
                          label: const Text('Salin Kutipan'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (pub.pdfUrl.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openPdf(context, pub.pdfUrl),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Buka / Unduh Publikasi (PDF)'),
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

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.blueGrey.shade600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF102A43),
            ),
          ),
        ),
      ],
    );
  }
}
