import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/display_preference_cubit.dart';

/// Latar belakang pearl off-white super bersih dengan kabut gradasi pastel
/// sangat halus (biru, mint hijau, dan sentuhan tipis oranye BPS).
/// Otomatis beralih ke latar solid jika mode hemat performa aktif.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useSolid = VisualStyleScope.useSolidOf(context);

    if (useSolid) {
      return ColoredBox(
        color: isDark ? AppTokens.darkBackground : AppTokens.background,
        child: child,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? AppTokens.darkBackdropColors
                  : AppTokens.lightBackdropColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.52, 1.0],
            ),
          ),
        ),
        IgnorePointer(
          child: Stack(
            children: [
              Positioned(
                top: -140,
                left: -100,
                child: _SoftMist(
                  size: 420,
                  color: AppTokens.bpsBlue.withValues(
                    alpha: isDark ? 0.24 : 0.20,
                  ),
                ),
              ),
              Positioned(
                top: 160,
                right: -120,
                child: _SoftMist(
                  size: 380,
                  color: AppTokens.bpsOrange.withValues(
                    alpha: isDark ? 0.13 : 0.11,
                  ),
                ),
              ),
              Positioned(
                bottom: -140,
                left: -90,
                child: _SoftMist(
                  size: 420,
                  color: AppTokens.bpsGreen.withValues(
                    alpha: isDark ? 0.20 : 0.17,
                  ),
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _SoftMist extends StatelessWidget {
  const _SoftMist({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

/// Kartu kaca susu lembut (milk-white frosted glass) dengan tepi putih bersih
/// dan bayangan ultra-halus. Otomatis jatuh ke tampilan solid jika mode hemat performa aktif.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.tintColor,
    this.gradient,
    this.borderColor,
    this.forceSolid = false,
    this.onTap,
    this.semanticLabel,
    this.blurSigma = AppTokens.glassBlurSigma,
    this.shadows,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? tintColor;
  final Gradient? gradient;
  final Color? borderColor;
  final bool forceSolid;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double blurSigma;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useSolid = forceSolid || VisualStyleScope.useSolidOf(context);
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppTokens.radiusLg);

    final effectiveBorder = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: useSolid ? 0.10 : 0.14)
            : Colors.white.withValues(alpha: useSolid ? 0.95 : 0.92));

    final effectiveTint = tintColor ??
        (isDark
            ? AppTokens.darkSurface.withValues(alpha: useSolid ? 1.0 : 0.80)
            : Colors.white.withValues(alpha: useSolid ? 1.0 : 0.78));

    final Gradient? effectiveGradient = gradient ??
        (useSolid
            ? null
            : LinearGradient(
                colors: [
                  (isDark ? Colors.white : Colors.white).withValues(
                    alpha: isDark ? 0.06 : 0.88,
                  ),
                  effectiveTint,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ));

    final effectiveShadows = shadows ??
        [
          BoxShadow(
            color: (isDark ? Colors.black : AppTokens.textPrimary)
                .withValues(alpha: isDark ? 0.28 : 0.05),
            blurRadius: 22,
            spreadRadius: -3,
            offset: const Offset(0, 8),
          ),
        ];

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: effectiveRadius,
          child: content,
        ),
      );
    }

    final box = Container(
      decoration: BoxDecoration(
        color: effectiveGradient == null ? effectiveTint : null,
        gradient: effectiveGradient,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: effectiveBorder,
          width: 1.2,
        ),
      ),
      child: content,
    );

    final outer = Container(
      decoration: BoxDecoration(
        borderRadius: effectiveRadius,
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: useSolid
            ? box
            : BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: blurSigma,
                  sigmaY: blurSigma,
                ),
                child: box,
              ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: outer,
      );
    }
    return outer;
  }
}

/// Kartu solid putih bersih dengan bayangan super lembut tanpa garis tepi tebal.
class SolidCard extends StatelessWidget {
  const SolidCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.spaceMd),
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppTokens.radiusMd);
    final effectiveBg = backgroundColor ?? AppTokens.solidSurface(context);
    final effectiveBorder = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.10)
            : AppTokens.bpsBlueDark.withValues(alpha: 0.08));

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: content,
      );
    }

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: effectiveRadius,
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppTokens.textPrimary)
                .withValues(alpha: isDark ? 0.28 : 0.075),
            blurRadius: 18,
            spreadRadius: -2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: effectiveBg,
        shape: RoundedRectangleBorder(
          borderRadius: effectiveRadius,
          side: BorderSide(color: effectiveBorder, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: card,
      );
    }
    return card;
  }
}
