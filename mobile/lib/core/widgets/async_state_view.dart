import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_surfaces.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Sedang memuat data...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: SolidCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: AppTokens.primaryText(context),
                strokeWidth: 3.5,
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurface(context),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warningFg =
        isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark;
    final tipBg = isDark
        ? const Color(0xFF14314A)
        : AppTokens.bpsBlue.withValues(alpha: 0.08);
    final tipBorder = isDark
        ? const Color(0xFF2D5D87)
        : AppTokens.bpsBlueDark.withValues(alpha: 0.24);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: SolidCard(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: warningFg.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 34,
                    color: warningFg,
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Text(
                'Data Belum Bisa Dimuat',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppTokens.spaceXs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTokens.onSurfaceMuted(context),
                    ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tipBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  border: Border.all(color: tipBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 20,
                          color: AppTokens.primaryText(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Cara Memperbaiki:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTokens.primaryText(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '1. Pastikan internet di HP Anda aktif.\n'
                      '2. Tunggu beberapa saat lalu ketuk tombol di bawah.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTokens.onSurface(context),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              AppButton(
                label: retryLabel,
                icon: Icons.refresh_rounded,
                fullWidth: true,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SolidCard(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 52,
              color: AppTokens.primaryText(context),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTokens.onSurface(context),
                  ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTokens.onSurfaceMuted(context),
                    ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    this.message =
        'Sedang memakai data tersimpan di HP karena internet belum terhubung.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF3A2814) : const Color(0xFFFFF6E8);
    final border =
        isDark ? const Color(0xFF8C5F29) : const Color(0xFFF3C68F);
    final fg = isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      margin: const EdgeInsets.only(bottom: AppTokens.spaceMd),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.wifi_off_rounded, size: 22, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: fg,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
