import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_surfaces.dart';

/// Header layar menonjol bergaya liquid glass (dengan cadangan solid).
/// Semua tombol aksi diletakkan di dalam [Wrap] sehingga aman pada layar kecil & font besar.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.onBack,
    this.backLabel = 'Kembali',
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onBack;
  final String backLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = AppTokens.onSurface(context);
    final subtitleColor = AppTokens.onSurfaceMuted(context);

    return GlassCard(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppTokens.radiusLg),
      ),
      tintColor: isDark
          ? AppTokens.darkSurface.withValues(alpha: 0.86)
          : Colors.white.withValues(alpha: 0.86),
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spaceMd,
        AppTokens.spaceSm,
        AppTokens.spaceMd,
        AppTokens.spaceMd,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (onBack != null) ...[
              AppLabeledActionButton(
                icon: Icons.arrow_back_rounded,
                label: backLabel,
                onPressed: onBack!,
              ),
              const SizedBox(height: AppTokens.spaceSm),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(leadingIcon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: titleColor),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: subtitleColor),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppTokens.spaceSm),
              Wrap(
                spacing: AppTokens.spaceXs,
                runSpacing: AppTokens.spaceXs,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
