import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_status_badge.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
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

  Future<void> _onSubmit() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Kirim Penilaian Survei?',
      message:
          'Terima kasih sudah meluangkan waktu. Penilaian yang dikirim akan langsung dicatat dan tidak dapat diubah kembali.',
      confirmLabel: 'Ya, Kirim Penilaian',
      cancelLabel: 'Periksa Lagi',
      icon: Icons.star_rounded,
      confirmVariant: AppButtonVariant.cta,
    );

    if (!confirmed || !mounted) return;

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
      body: AppBackdrop(
        child: Column(
          children: [
            const AppPageHeader(
              leadingIcon: Icons.star_rounded,
              leadingGradient: [
                AppTokens.bpsBlue,
                AppTokens.bpsBlueDark,
              ],
              title: 'Survei Kepuasan',
              subtitle: 'Bantu kami meningkatkan kualitas layanan BPS',
            ),
            Expanded(
              child: BlocConsumer<SurveyCubit, SurveyState>(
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
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceMd,
                      AppTokens.spaceSm,
                      AppTokens.spaceMd,
                      120,
                    ),
                    children: [
                      _SummaryBanner(summary: state.summary),
                      const SizedBox(height: AppTokens.spaceMd),
                      if (state.submitStatus == SurveySubmitStatus.submitted)
                        _ThankYouCard(onFillAgain: _resetForm)
                      else
                        _buildSurveyForm(context, state),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurveyForm(BuildContext context, SurveyState state) {
    final isSubmitting = state.submitStatus == SurveySubmitStatus.submitting;
    final textColor = AppTokens.onSurface(context);

    return SolidCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bantu Kami Meningkatkan Layanan',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Ketuk jumlah bintang dari 1 (Sangat Kurang) sampai 5 (Sangat Puas).',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTokens.onSurfaceMuted(context),
                ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Text(
            'Layanan yang Digunakan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedService,
            dropdownColor: AppTokens.solidSurface(context),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.layers_outlined),
            ),
            items: _serviceOptions
                .map(
                  (service) => DropdownMenuItem(
                    value: service,
                    child: Text(
                      service,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedService = value);
            },
          ),
          const SizedBox(height: AppTokens.spaceLg),
          _StarRatingRow(
            label: 'Kepuasan Keseluruhan',
            value: _ratingOverall,
            onChanged: (v) => setState(() => _ratingOverall = v),
          ),
          const Divider(height: 28),
          _StarRatingRow(
            label: 'Kualitas & Akurasi Data',
            value: _ratingDataQuality,
            onChanged: (v) => setState(() => _ratingDataQuality = v),
          ),
          const Divider(height: 28),
          _StarRatingRow(
            label: 'Kecepatan Layanan',
            value: _ratingServiceSpeed,
            onChanged: (v) => setState(() => _ratingServiceSpeed = v),
          ),
          const Divider(height: 28),
          _StarRatingRow(
            label: 'Kemudahan Akses Aplikasi',
            value: _ratingEaseOfAccess,
            onChanged: (v) => setState(() => _ratingEaseOfAccess = v),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          AppTextField(
            controller: _nameCtrl,
            label: 'Nama Anda (Opsional)',
            hintText: 'Boleh dikosongkan',
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppTokens.spaceMd),
          AppTextField(
            controller: _emailCtrl,
            label: 'Alamat Email (Opsional)',
            hintText: 'Contoh: nama@email.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppTokens.spaceMd),
          AppTextField(
            controller: _feedbackCtrl,
            label: 'Saran atau Masukan (Opsional)',
            hintText: 'Tuliskan saran untuk pelayanan yang lebih baik',
            maxLines: 3,
          ),
          const SizedBox(height: AppTokens.spaceLg),
          AppButton(
            label: isSubmitting ? 'Sedang Mengirim...' : 'Kirim Penilaian',
            icon: Icons.thumb_up_alt_outlined,
            variant: AppButtonVariant.cta,
            fullWidth: true,
            isLoading: isSubmitting,
            onPressed: _onSubmit,
          ),
        ],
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
    final percent = ((avg / 5) * 100).round().clamp(0, 100);

    return GlassCard(
      borderRadius: BorderRadius.circular(28),
      borderColor: Colors.white.withValues(alpha: 0.32),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0093DD),
          Color(0xFF006FB3),
          Color(0xFF00528A),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.56, 1.0],
      ),
      shadows: [
        BoxShadow(
          color: const Color(0xFF006FB3).withValues(alpha: 0.28),
          blurRadius: 28,
          spreadRadius: -4,
          offset: const Offset(0, 14),
        ),
      ],
      child: Stack(
        children: [
          Positioned(
            bottom: -70,
            right: -30,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTokens.bpsGreen.withValues(alpha: 0.28),
                      AppTokens.bpsGreen.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INDEKS KEPUASAN',
                            style: TextStyle(
                              color: Color(0xFFDCF1FE),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            total > 0
                                ? '${avg.toStringAsFixed(2)} / 5.00'
                                : 'Belum ada penilaian',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Total responden: $total orang',
                            style: const TextStyle(
                              color: Color(0xFFE0F2FE),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (total > 0) ...[
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: Stack(
                          fit: StackFit.expand,
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: (avg / 5).clamp(0.0, 1.0),
                              strokeWidth: 7,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.22),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF8BE052),
                              ),
                            ),
                            Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                    '$percent%',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (total > 0 && summary != null) ...[
                  const SizedBox(height: 16),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.24),
                    height: 1,
                  ),
                  const SizedBox(height: 14),
                  _AspectScoreBar(
                    label: 'Kualitas & Akurasi Data',
                    score: summary!.avgDataQuality,
                    color: const Color(0xFF93C5FD),
                  ),
                  const SizedBox(height: 10),
                  _AspectScoreBar(
                    label: 'Kecepatan Layanan',
                    score: summary!.avgServiceSpeed,
                    color: const Color(0xFFFCD34D),
                  ),
                  const SizedBox(height: 10),
                  _AspectScoreBar(
                    label: 'Kemudahan Akses',
                    score: summary!.avgEaseOfAccess,
                    color: const Color(0xFF8BE052),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AspectScoreBar extends StatelessWidget {
  const _AspectScoreBar({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final double score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final normalized = (score / 5).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 2,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE0F2FE),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${score.toStringAsFixed(2)} / 5',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.22),
            valueColor: AlwaysStoppedAnimation<Color>(color),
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

  String _wordForRating(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat Kurang';
      case 2:
        return 'Kurang';
      case 3:
        return 'Cukup';
      case 4:
        return 'Puas';
      default:
        return 'Sangat Puas';
    }
  }

  AppStatusTone _toneForRating(int rating) {
    if (rating >= 4) return AppStatusTone.positive;
    if (rating == 3) return AppStatusTone.info;
    return AppStatusTone.warning;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark
        ? const Color(0xFF3A2814)
        : AppTokens.bpsOrange.withValues(alpha: 0.16);
    final activeBorder = isDark
        ? AppTokens.darkOrangeAccent
        : AppTokens.bpsOrangeDark;
    final activeIcon = isDark
        ? AppTokens.darkOrangeAccent
        : AppTokens.bpsOrangeDark;
    final inactiveBg = AppTokens.solidSurface(context);
    final inactiveBorder = AppTokens.borderColor(context);
    final inactiveFg = AppTokens.onSurfaceMuted(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTokens.onSurface(context),
              ),
            ),
            AppStatusBadge(
              label: '$value/5 • ${_wordForRating(value)}',
              icon: Icons.star_rounded,
              tone: _toneForRating(value),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(5, (idx) {
            final star = idx + 1;
            final active = star <= value;
            return Semantics(
              button: true,
              selected: star == value,
              label: 'Nilai $star bintang: ${_wordForRating(star)}',
              child: Material(
                color: active ? activeBg : inactiveBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  side: BorderSide(
                    color: active ? activeBorder : inactiveBorder,
                    width: active ? 1.6 : 1.2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(star),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 50,
                      minHeight: 50,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            active
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: active ? activeIcon : inactiveFg,
                            size: 26,
                          ),
                          Text(
                            '$star',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? activeIcon
                                  : AppTokens.onSurface(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
    return SolidCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              Icons.volunteer_activism_rounded,
              color: AppTokens.successText(context),
              size: 60,
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            'Terima Kasih atas Penilaian Anda!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Masukan Anda sangat membantu peningkatan kualitas pelayanan statistik di BPS Kabupaten Banyuasin.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTokens.onSurfaceMuted(context),
                ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          AppButton(
            label: 'Isi Survei Lagi',
            icon: Icons.rate_review_outlined,
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onPressed: onFillAgain,
          ),
        ],
      ),
    );
  }
}
