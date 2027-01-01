import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AppStatusTone { positive, warning, info, neutral }

/// Penanda status yang SELALU memadukan ikon dan tulisan (tidak hanya warna).
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    required this.icon,
    this.tone = AppStatusTone.info,
  });

  final String label;
  final IconData icon;
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color fg;
    final Color bg;
    final Color border;

    switch (tone) {
      case AppStatusTone.positive:
        fg = isDark ? AppTokens.darkGreenAccent : AppTokens.bpsGreenDark;
        bg = isDark
            ? const Color(0xFF1A3420)
            : AppTokens.bpsGreen.withValues(alpha: 0.14);
        border = isDark
            ? const Color(0xFF3E6F46)
            : AppTokens.bpsGreenDark.withValues(alpha: 0.3);
      case AppStatusTone.warning:
        fg = isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark;
        bg = isDark
            ? const Color(0xFF3A2814)
            : AppTokens.bpsOrange.withValues(alpha: 0.16);
        border = isDark
            ? const Color(0xFF7A5324)
            : AppTokens.bpsOrangeDark.withValues(alpha: 0.32);
      case AppStatusTone.info:
        fg = isDark ? AppTokens.darkBlueAccent : AppTokens.bpsBlueDark;
        bg = isDark
            ? const Color(0xFF14314A)
            : AppTokens.bpsBlue.withValues(alpha: 0.13);
        border = isDark
            ? const Color(0xFF2D5D87)
            : AppTokens.bpsBlueDark.withValues(alpha: 0.28);
      case AppStatusTone.neutral:
        fg = isDark ? AppTokens.darkTextSecondary : AppTokens.textSecondary;
        bg = isDark ? AppTokens.darkSurfaceElevated : const Color(0xFFEAF1F7);
        border = isDark ? AppTokens.darkBorder : AppTokens.lightBorder;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: fg,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
