import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/survey_entity.dart';
import '../cubit/survey_cubit.dart';

class SurveyPage extends StatefulWidget {
  const SurveyPage({super.key});

  @override
  State<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends State<SurveyPage> {
  static const List<String> _serviceOptions = [
    'Tabel Indikator Strategis',
    'Berita Statistik',
    'Publikasi Statistik',
    'Audiensi',
    'Permohonan Data',
  ];

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _feedbackCtrl = TextEditingController();

  String _selectedService = _serviceOptions.first;
  int _ratingOverall = 5;
  int _ratingDataQuality = 5;
  int _ratingServiceSpeed = 5;
  int _ratingEaseOfAccess = 5;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  void _onSubmit() {
    context.read<SurveyCubit>().submit(
          SurveySubmission(
            respondentName: _nameCtrl.text.trim(),
            respondentEmail: _emailCtrl.text.trim(),
            serviceUsed: _selectedService,
            ratingOverall: _ratingOverall,
            ratingDataQuality: _ratingDataQuality,
            ratingServiceSpeed: _ratingServiceSpeed,
            ratingEaseOfAccess: _ratingEaseOfAccess,
            feedback: _feedbackCtrl.text.trim(),
          ),
        );
  }

  void _resetForm() {
    _nameCtrl.clear();
    _emailCtrl.clear();
    _feedbackCtrl.clear();
    setState(() {
      _selectedService = _serviceOptions.first;
      _ratingOverall = 5;
      _ratingDataQuality = 5;
      _ratingServiceSpeed = 5;
      _ratingEaseOfAccess = 5;
    });
    context.read<SurveyCubit>().resetSubmitStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survei Kepuasan Konsumen')),
      body: BlocConsumer<SurveyCubit, SurveyState>(
        listener: (context, state) {
          if (state.submitStatus == SurveySubmitStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _SummaryBanner(summary: state.summary),
              const SizedBox(height: 16),
              if (state.submitStatus == SurveySubmitStatus.submitted)
                _ThankYouCard(onFillAgain: _resetForm)
              else
                _buildSurveyForm(state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSurveyForm(SurveyState state) {
    final isSubmitting = state.submitStatus == SurveySubmitStatus.submitting;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bantu Kami Meningkatkan Layanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Berikan penilaian Anda terhadap layanan data BPS Kabupaten Banyuasin (skala 1–5 bintang).',
              style: TextStyle(fontSize: 12.5, color: Colors.blueGrey.shade600),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedService,
              decoration: const InputDecoration(
                labelText: 'Layanan yang Digunakan',
                prefixIcon: Icon(Icons.layers_outlined),
              ),
              items: _serviceOptions
                  .map(
                    (service) => DropdownMenuItem(
                      value: service,
                      child: Text(service),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedService = value);
              },
            ),
            const SizedBox(height: 18),
            _StarRatingRow(
              label: 'Kepuasan Keseluruhan',
              value: _ratingOverall,
              onChanged: (v) => setState(() => _ratingOverall = v),
            ),
            const Divider(height: 20),
            _StarRatingRow(
              label: 'Kualitas & Akurasi Data',
              value: _ratingDataQuality,
              onChanged: (v) => setState(() => _ratingDataQuality = v),
            ),
            const Divider(height: 20),
            _StarRatingRow(
              label: 'Kecepatan Layanan',
              value: _ratingServiceSpeed,
              onChanged: (v) => setState(() => _ratingServiceSpeed = v),
            ),
            const Divider(height: 20),
            _StarRatingRow(
              label: 'Kemudahan Akses Aplikasi',
              value: _ratingEaseOfAccess,
              onChanged: (v) => setState(() => _ratingEaseOfAccess = v),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama (Opsional)',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email (Opsional)',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feedbackCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Saran / Masukan (Opsional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isSubmitting ? null : _onSubmit,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.thumb_up_alt_outlined),
                label: Text(
                  isSubmitting ? 'Mengirim...' : 'Kirim Penilaian',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({this.summary});

  final SurveySummary? summary;

  @override
  Widget build(BuildContext context) {
    final total = summary?.totalResponses ?? 0;
    final avg = summary?.avgOverall ?? 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFFD54F),
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Indeks Kepuasan Pengguna',
                      style: TextStyle(
                        color: Color(0xFFE3F2FD),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total > 0
                          ? '${avg.toStringAsFixed(2)} / 5.00'
                          : 'Belum ada data',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Total responden: $total orang',
                      style: const TextStyle(
                        color: Color(0xFFBBDEFB),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (total > 0 && summary != null) ...[
            const SizedBox(height: 14),
            Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
            const SizedBox(height: 12),
            _AspectScoreBar(
              label: 'Kualitas & Akurasi Data',
              score: summary!.avgDataQuality,
            ),
            const SizedBox(height: 8),
            _AspectScoreBar(
              label: 'Kecepatan Layanan',
              score: summary!.avgServiceSpeed,
            ),
            const SizedBox(height: 8),
            _AspectScoreBar(
              label: 'Kemudahan Akses',
              score: summary!.avgEaseOfAccess,
            ),
          ],
        ],
      ),
    );
  }
}

class _AspectScoreBar extends StatelessWidget {
  const _AspectScoreBar({
    required this.label,
    required this.score,
  });

  final String label;
  final double score;

  @override
  Widget build(BuildContext context) {
    final normalized = (score / 5).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFE3F2FD),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              score.toStringAsFixed(2),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.22),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD54F)),
          ),
        ),
      ],
    );
  }
}

class _StarRatingRow extends StatelessWidget {
  const _StarRatingRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$value/5',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: List.generate(5, (idx) {
            final star = idx + 1;
            final active = star <= value;
            return IconButton(
              onPressed: () => onChanged(star),
              visualDensity: VisualDensity.compact,
              tooltip: '$star bintang',
              icon: Icon(
                active ? Icons.star_rounded : Icons.star_border_rounded,
                color: active
                    ? AppTheme.accentOrange
                    : Colors.blueGrey.shade300,
                size: 30,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ThankYouCard extends StatelessWidget {
  const _ThankYouCard({required this.onFillAgain});

  final VoidCallback onFillAgain;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.volunteer_activism_rounded,
              color: AppTheme.accentGreen,
              size: 56,
            ),
            const SizedBox(height: 12),
            const Text(
              'Terima Kasih atas Penilaian Anda!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Masukan Anda sangat membantu peningkatan kualitas pelayanan statistik di BPS Kabupaten Banyuasin.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onFillAgain,
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Isi Survei Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
