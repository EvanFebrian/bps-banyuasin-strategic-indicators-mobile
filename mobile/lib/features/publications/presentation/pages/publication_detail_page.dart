import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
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
        const SnackBar(
          content: Text(
            'Berkas PDF belum bisa dibuka. Pastikan aplikasi pembaca PDF dan internet di HP Anda aktif.',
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
              title: 'Detail Publikasi',
              subtitle: 'Informasi buku dan berkas PDF resmi',
              onBack: () => Navigator.of(context).maybePop(),
              backLabel: 'Kembali',
            ),
            Expanded(
              child: BlocBuilder<PublicationDetailCubit, PublicationDetailState>(
                builder: (context, state) {
                  if (state.status == PublicationDetailStatus.initial ||
                      state.status == PublicationDetailStatus.loading) {
                    return const LoadingView(
                      message: 'Sedang memuat detail publikasi...',
                    );
                  }
                  if (state.status == PublicationDetailStatus.failure ||
                      state.item == null) {
                    return ErrorRetryView(
                      message: state.errorMessage ??
                          'Publikasi tidak ditemukan.',
                      onRetry: () => context
                          .read<PublicationDetailCubit>()
                          .loadDetail(publicationId),
                    );
                  }

                  final pub = state.item!;
                  final accent = AppTokens.primaryText(context);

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
                              Text(
                                pub.title,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppTokens.spaceSm),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  AppStatusBadge(
                                    label: 'Rilis: ${pub.releaseDate}',
                                    icon: Icons.calendar_today_rounded,
                                    tone: AppStatusTone.info,
                                  ),
                                  AppStatusBadge(
                                    label: 'PDF • ${pub.fileSize}',
                                    icon: Icons.picture_as_pdf_outlined,
                                    tone: AppStatusTone.positive,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (pub.pdfUrl.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.spaceMd),
                          AppButton(
                            label: 'Buka / Unduh Publikasi (PDF)',
                            icon: Icons.download_rounded,
                            variant: AppButtonVariant.cta,
                            fullWidth: true,
                            onPressed: () => _openPdf(context, pub.pdfUrl),
                          ),
                        ],
                        const SizedBox(height: AppTokens.spaceMd),
                        SolidCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeading(
                                icon: Icons.info_outline_rounded,
                                label: 'Informasi Katalog',
                                color: accent,
                              ),
                              const SizedBox(height: AppTokens.spaceSm),
                              _MetaItem(
                                label: 'Nomor Katalog',
                                value: pub.catalogNo,
                              ),
                              const Divider(height: 22),
                              _MetaItem(
                                label: 'Nomor Publikasi',
                                value: pub.publicationNo,
                              ),
                              const Divider(height: 22),
                              _MetaItem(
                                label: 'ISSN / ISBN',
                                value: pub.issn,
                              ),
                              const Divider(height: 22),
                              _MetaItem(
                                label: 'Tanggal Rilis',
                                value: pub.releaseDate,
                              ),
                              const Divider(height: 22),
                              _MetaItem(
                                label: 'Ukuran Berkas',
                                value: pub.fileSize,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        SolidCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeading(
                                icon: Icons.description_outlined,
                                label: 'Ringkasan Isi Publikasi',
                                color: accent,
                              ),
                              const SizedBox(height: AppTokens.spaceSm),
                              Text(
                                pub.abstractText,
                                style: TextStyle(
                                  fontSize: 17,
                                  height: 1.65,
                                  color: AppTokens.onSurface(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        SolidCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeading(
                                icon: Icons.format_quote_rounded,
                                label: 'Cara Mengutip Publikasi',
                                color: accent,
                              ),
                              const SizedBox(height: AppTokens.spaceSm),
                              SelectableText(
                                pub.toCitationText(),
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.55,
                                  color: AppTokens.onSurface(context),
                                ),
                              ),
                              const SizedBox(height: AppTokens.spaceMd),
                              AppButton(
                                label: 'Salin Kutipan',
                                icon: Icons.content_copy_rounded,
                                variant: AppButtonVariant.secondary,
                                fullWidth: true,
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
                              ),
                            ],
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTokens.onSurfaceMuted(context),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTokens.onSurface(context),
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
