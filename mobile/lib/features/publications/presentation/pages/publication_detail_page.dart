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
                        _CatalogBentoGrid(
                          catalogNo: pub.catalogNo,
                          publicationNo: pub.publicationNo,
                          issn: pub.issn,
                          releaseDate: pub.releaseDate,
                          fileSize: pub.fileSize,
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

class _CatalogBentoGrid extends StatelessWidget {
  const _CatalogBentoGrid({
    required this.catalogNo,
    required this.publicationNo,
    required this.issn,
    required this.releaseDate,
    required this.fileSize,
  });

  final String catalogNo;
  final String publicationNo;
  final String issn;
  final String releaseDate;
  final String fileSize;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);
    final tiles = [
      _BentoInfoTile(
        icon: Icons.tag_rounded,
        iconColor: AppTokens.primaryText(context),
        label: 'NO. KATALOG',
        value: catalogNo,
      ),
      _BentoInfoTile(
        icon: Icons.menu_book_rounded,
        iconColor: AppTokens.successText(context),
        label: 'NO. PUBLIKASI',
        value: publicationNo,
      ),
      _BentoInfoTile(
        icon: Icons.calendar_today_rounded,
        iconColor: AppTokens.warningText(context),
        label: 'TANGGAL RILIS',
        value: releaseDate,
      ),
      _BentoInfoTile(
        icon: Icons.picture_as_pdf_outlined,
        iconColor: AppTokens.successText(context),
        label: 'UKURAN PDF',
        value: fileSize,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final useTwoCols = constraints.maxWidth >= 300 && scaledBody <= 20;
            final spacing = 10.0;
            final tileWidth = useTwoCols
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: tiles
                  .map((tile) => SizedBox(width: tileWidth, child: tile))
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 10),
        _BentoInfoTile(
          icon: Icons.qr_code_2_rounded,
          iconColor: AppTokens.primaryText(context),
          label: 'ISSN / ISBN',
          value: issn,
        ),
      ],
    );
  }
}

class _BentoInfoTile extends StatelessWidget {
  const _BentoInfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SolidCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppTokens.onSurfaceMuted(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTokens.onSurface(context),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
