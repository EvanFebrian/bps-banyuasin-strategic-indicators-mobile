import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_surfaces.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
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
              title: 'Tentang Aplikasi',
              subtitle: 'Pengaturan tampilan, sumber data, dan privasi',
              onBack: () => Navigator.of(context).maybePop(),
              backLabel: 'Kembali',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spaceMd,
                  AppTokens.spaceMd,
                  AppTokens.spaceMd,
                  AppTokens.spaceXl,
                ),
                children: [
                  GlassCard(
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    borderColor: Colors.white.withValues(alpha: 0.36),
                    gradient: const LinearGradient(
                      colors: [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    padding: const EdgeInsets.all(20),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.analytics_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConfig.appName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${AppConfig.appSubtitle} • Kode Wilayah ${AppConfig.bpsDomain}',
                                style: TextStyle(
                                  color: Color(0xFFF0F9FF),
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Versi 1.0.0',
                                style: TextStyle(
                                  color: Color(0xFFE0F2FE),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  _InfoCard(
                    icon: Icons.palette_outlined,
                    accentColor: AppTokens.primaryText(context),
                    title: 'Pengaturan Tampilan & Performa',
                    body:
                        'Anda dapat mengubah Tema Terang, Tema Gelap, atau mengaktifkan Tampilan Solid agar aplikasi lebih ringan di ponsel spesifikasi rendah.',
                    footer: AppButton(
                      label: 'Buka Pengaturan Tampilan',
                      icon: Icons.tune_rounded,
                      variant: AppButtonVariant.primary,
                      fullWidth: true,
                      onPressed: () => AppAppearanceSheet.show(context),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                  _InfoCard(
                    icon: Icons.verified_outlined,
                    accentColor: AppTokens.primaryText(context),
                    title: 'Sumber Data Resmi & Atribusi',
                    body:
                        'Seluruh data indikator strategis, Berita Resmi Statistik (BRS), dan katalog publikasi statistik pada aplikasi ini bersumber dari portal resmi Badan Pusat Statistik Kabupaten Banyuasin (${AppConfig.bpsWebsiteUrl}) dan layanan Web API resmi BPS (https://webapi.bps.go.id/).',
                    footer: AppButton(
                      label: 'Kunjungi Website BPS Banyuasin',
                      icon: Icons.open_in_new_rounded,
                      variant: AppButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: () =>
                          _openUrl(context, AppConfig.bpsWebsiteUrl),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                  _InfoCard(
                    icon: Icons.support_agent_rounded,
                    accentColor: AppTokens.successText(context),
                    title: 'Pelayanan Statistik Terpadu (PST)',
                    body:
                        'Layanan konsultasi, audiensi, dan permohonan data statistik resmi Kabupaten Banyuasin.\n\n'
                        'Lokasi: Pangkalan Balai, Kabupaten Banyuasin, Sumatera Selatan\n'
                        'Jam Layanan: Hari kerja Senin–Jumat',
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                  _InfoCard(
                    icon: Icons.privacy_tip_outlined,
                    accentColor: AppTokens.warningText(context),
                    title: 'Kebijakan Privasi',
                    body:
                        '• Aplikasi ini tidak mengumpulkan lokasi GPS, daftar kontak, maupun data sensitif perangkat.\n'
                        '• Informasi yang dikirimkan melalui formulir Audiensi & Permohonan Data hanya digunakan untuk tindak lanjut layanan resmi BPS Kabupaten Banyuasin.\n'
                        '• Fitur cek status tiket hanya menampilkan kode tiket, jenis layanan, tanggal audiensi, dan status — tanpa menampilkan data pribadi pemohon atau catatan internal petugas.\n'
                        '• Daftar tabel tersimpan dan riwayat kode tiket disimpan secara lokal di perangkat Anda dan dapat dihapus dengan menghapus data aplikasi.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.body,
    this.footer,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SolidCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 22, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            body,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: AppTokens.onSurface(context),
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: AppTokens.spaceMd),
            footer!,
          ],
        ],
      ),
    );
  }
}
