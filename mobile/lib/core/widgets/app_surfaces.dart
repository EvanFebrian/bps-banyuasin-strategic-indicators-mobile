import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/display_preference_cubit.dart';

/// Latar belakang gradasi lembut biru ke hijau sesuai identitas BPS.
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

    return DecoratedBox(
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
      child: child,
    );
  }
}

/// Kartu bergaya "liquid glass" (blur, transparansi, garis tepi terang, bayangan lembut).
/// Gunakan hanya untuk navigasi bawah, header, tombol mengambang, dan kartu sorotan.
/// Otomatis jatuh ke tampilan solid ketika [VisualStyleScope.useSolidOf] atau [forceSolid] bernilai true.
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
        (isDark ? AppTokens.darkGlassBorder : AppTokens.lightGlassBorder);

    final effectiveTint = tintColor ??
        (isDark
            ? AppTokens.darkSurface.withValues(alpha: useSolid ? 1.0 : 0.76)
            : Colors.white.withValues(alpha: useSolid ? 1.0 : 0.76));

    final effectiveShadows = shadows ??
        [
          BoxShadow(
            color: (isDark ? Colors.black : AppTokens.bpsBlueDark)
                .withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 18,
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
        color: gradient == null ? effectiveTint : null,
        gradient: gradient,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: effectiveBorder,
          width: useSolid ? 1.2 : 1.3,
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

/// Kartu berlatar solid untuk teks panjang, formulir, tabel, dan angka statistik.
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
    final effectiveBorder = borderColor ?? AppTokens.borderColor(context);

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
            color: (isDark ? Colors.black : AppTokens.bpsBlueDark)
                .withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: effectiveBg,
        shape: RoundedRectangleBorder(
          borderRadius: effectiveRadius,
          side: BorderSide(color: effectiveBorder, width: 1.2),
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
