import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_surfaces.dart';

enum AppButtonVariant { primary, cta, success, secondary }

/// Tombol utama pakai ulang yang selalu memenuhi area sentuh >= 48dp,
/// kontras >= 4.5:1, dan teks minimal 16sp.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    final Color fgColor;
    final BorderSide? borderSide;

    switch (variant) {
      case AppButtonVariant.primary:
        bgColor = AppTokens.bpsBlueDark;
        fgColor = Colors.white;
        borderSide = null;
      case AppButtonVariant.cta:
        bgColor = AppTokens.bpsOrangeDark;
        fgColor = Colors.white;
        borderSide = null;
      case AppButtonVariant.success:
        bgColor = AppTokens.bpsGreenDark;
        fgColor = Colors.white;
        borderSide = null;
      case AppButtonVariant.secondary:
        bgColor = AppTokens.solidSurface(context);
        fgColor = isDark ? AppTokens.darkBlueAccent : AppTokens.bpsBlueDark;
        borderSide = BorderSide(color: fgColor, width: 1.5);
    }

    final effectiveOnPressed = isLoading ? null : onPressed;

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: fgColor,
            ),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 22),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            softWrap: true,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ),
      ],
    );

    final button = ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        disabledBackgroundColor: bgColor.withValues(alpha: 0.55),
        disabledForegroundColor: fgColor.withValues(alpha: 0.85),
        side: borderSide,
        minimumSize: const Size(AppTokens.minTouchTarget, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
      child: child,
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

/// Tombol aksi ringkas untuk header/toolbar yang SELALU memiliki ikon + label teks.
class AppLabeledActionButton extends StatelessWidget {
  const AppLabeledActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppTokens.darkTextPrimary : AppTokens.bpsBlueDark;
    final bg = isDark
        ? AppTokens.darkSurfaceElevated.withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.94);
    final border = isDark ? AppTokens.darkBorder : AppTokens.lightBorder;

    final button = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        side: BorderSide(color: border, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
            minWidth: AppTokens.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Tombol mengambang bergaya liquid glass (dengan cadangan solid) dan label teks jelas.
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isDark
        ? AppTokens.bpsBlueDark.withValues(alpha: 0.92)
        : AppTokens.bpsBlueDark.withValues(alpha: 0.90);

    return GlassCard(
      onTap: onPressed,
      tintColor: tint,
      borderColor: Colors.white.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
