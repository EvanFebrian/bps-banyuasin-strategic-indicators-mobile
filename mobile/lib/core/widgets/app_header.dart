import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_surfaces.dart';

/// Garis identitas 3 warna resmi BPS (Biru, Hijau, Oranye).
class BpsTriColorBar extends StatelessWidget {
  const BpsTriColorBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(
            color: AppTokens.bpsBlue,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(
            color: AppTokens.bpsGreen,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(
            color: AppTokens.bpsOrange,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
        ),
      ],
    );
  }
}

/// Lencana logo resmi Badan Pusat Statistik (BPS) di atas squircle putih bersih
/// agar tetap tajam dan kontras baik di mode terang maupun mode gelap.
class BpsLogoBadge extends StatelessWidget {
  const BpsLogoBadge({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppTokens.bpsBlueDark.withValues(alpha: 0.10),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTokens.bpsBlueDark.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/logo_bps.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Logo BPS',
        errorBuilder: (_, _, _) => Icon(
          Icons.analytics_rounded,
          size: size * 0.52,
          color: AppTokens.bpsBlueDark,
        ),
      ),
    );
  }
}

/// Emblem ikon gradien berbentuk squircle untuk memberi identitas warna
/// pada setiap header halaman secara bersih dan terukur.
class HeaderEmblem extends StatelessWidget {
  const HeaderEmblem({
    super.key,
    required this.icon,
    this.gradientColors = const [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
    this.size = 40,
  });

  final IconData icon;
  final List<Color> gradientColors;
  final double size;

  @override
  Widget build(BuildContext context) {
    final primaryColor = gradientColors.first;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.525, color: Colors.white),
    );
  }
}

/// Tombol ikon bulat kaca susu kecil & presisi (38dp visual, 44dp area sentuh)
/// lengkap dengan tooltip dan label aksesibilitas.
class AppCompactIconButton extends StatelessWidget {
  const AppCompactIconButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: GlassCard(
                blurSigma: 14,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                tintColor: isDark
                    ? AppTokens.darkSurface.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.90),
                padding: EdgeInsets.zero,
                shadows: [
                  BoxShadow(
                    color: (isDark ? Colors.black : AppTokens.textPrimary)
                        .withValues(alpha: isDark ? 0.28 : 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(icon, size: 19, color: iconColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header layar kaca susu (liquid glass) dengan emblem ikon berwarna di kiri
/// (atau tombol kembali) dan tombol ikon bulat kecil kaca susu di kanan.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leadingGradient,
    this.onBack,
    this.backLabel = 'Kembali',
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final List<Color>? leadingGradient;
  final VoidCallback? onBack;
  final String backLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaledBody = MediaQuery.textScalerOf(context).scale(16);

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTokens.onSurface(context),
            letterSpacing: -0.3,
            height: 1.2,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurfaceMuted(context),
              height: 1.3,
            ),
          ),
        ],
      ],
    );

    final leading = onBack != null
        ? Padding(
            padding: const EdgeInsets.only(right: 6),
            child: AppCompactIconButton(
              icon: Icons.arrow_back_rounded,
              iconColor: AppTokens.onSurface(context),
              tooltip: backLabel,
              onTap: onBack!,
            ),
          )
        : leadingIcon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 11),
                child: HeaderEmblem(
                  icon: leadingIcon!,
                  gradientColors: leadingGradient ??
                      const [AppTokens.bpsBlue, AppTokens.bpsBlueDark],
                ),
              )
            : null;

    final actionRow = actions.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(actions.length, (index) {
              return Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
                child: actions[index],
              );
            }),
          );

    return GlassCard(
      blurSigma: 18,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        colors: isDark
            ? [
                AppTokens.darkSurface.withValues(alpha: 0.90),
                const Color(0xFF0F2235).withValues(alpha: 0.86),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                const Color(0xFFF5FAFF).withValues(alpha: 0.88),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.95),
      shadows: [
        BoxShadow(
          color: (isDark ? Colors.black : AppTokens.bpsBlueDark)
              .withValues(alpha: isDark ? 0.30 : 0.09),
          blurRadius: 18,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackActions = actionRow != null &&
                  constraints.maxWidth < 380 &&
                  scaledBody > 20;

              if (stackActions) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ?leading,
                        Expanded(child: titleBlock),
                      ],
                    ),
                    const SizedBox(height: 8),
                    actionRow,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ?leading,
                  Expanded(child: titleBlock),
                  if (actionRow != null) ...[
                    const SizedBox(width: 8),
                    actionRow,
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
