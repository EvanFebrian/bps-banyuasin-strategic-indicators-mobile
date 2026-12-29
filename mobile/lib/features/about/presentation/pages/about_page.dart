import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan eksternal.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang & Kebijakan Privasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, Color(0xFF1565C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.analytics_rounded, color: Colors.white, size: 40),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfig.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${AppConfig.appSubtitle} • Kode Wilayah ${AppConfig.bpsDomain}',
                        style: TextStyle(
                          color: Color(0xFFE3F2FD),
                          fontSize: 12.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Versi 1.0.0',
                        style: TextStyle(
                          color: Color(0xFFBBDEFB),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _InfoCard(
            icon: Icons.verified_outlined,
            accentColor: AppTheme.primaryBlue,
            title: 'Sumber Data Resmi & Atribusi',
            body:
                'Seluruh data indikator strategis, Berita Resmi Statistik (BRS), dan katalog publikasi statistik pada aplikasi ini bersumber dari portal resmi Badan Pusat Statistik Kabupaten Banyuasin (${AppConfig.bpsWebsiteUrl}) dan layanan Web API resmi BPS (https://webapi.bps.go.id/).',
            footer: OutlinedButton.icon(
              onPressed: () => _openUrl(context, AppConfig.bpsWebsiteUrl),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Kunjungi Website BPS Banyuasin'),
            ),
          ),
          const SizedBox(height: 12),
          const _InfoCard(
            icon: Icons.support_agent_rounded,
            accentColor: AppTheme.accentGreen,
            title: 'Pelayanan Statistik Terpadu (PST)',
            body:
                'Layanan konsultasi, audiensi, dan permohonan data statistik resmi Kabupaten Banyuasin.\n\n'
                'Lokasi: Pangkalan Balai, Kabupaten Banyuasin, Sumatera Selatan\n'
                'Jam Layanan: Hari kerja Senin–Jumat',
          ),
          const SizedBox(height: 12),
          const _InfoCard(
            icon: Icons.privacy_tip_outlined,
            accentColor: AppTheme.accentOrange,
            title: 'Kebijakan Privasi',
            body:
                '• Aplikasi ini tidak mengumpulkan lokasi GPS, daftar kontak, maupun data sensitif perangkat.\n'
                '• Informasi yang dikirimkan melalui formulir Audiensi & Permohonan Data hanya digunakan untuk tindak lanjut layanan resmi BPS Kabupaten Banyuasin.\n'
                '• Fitur cek status tiket hanya menampilkan kode tiket, jenis layanan, tanggal audiensi, dan status — tanpa menampilkan data pribadi pemohon atau catatan internal petugas.\n'
                '• Daftar bookmark tabel dan riwayat kode tiket disimpan secara lokal di perangkat pengguna dan dapat dihapus dengan menghapus data aplikasi.',
          ),
        ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: accentColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF102A43),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.55,
                color: Color(0xFF1E293B),
              ),
            ),
            if (footer != null) ...[
              const SizedBox(height: 12),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
