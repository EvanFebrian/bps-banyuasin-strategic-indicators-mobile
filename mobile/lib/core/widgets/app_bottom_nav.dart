import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_surfaces.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Navigasi bawah mengambang bergaya kaca susu bersih (floating frosted dock)
/// dengan halo biru lembut pada tab aktif.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppNavItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = AppTokens.motionDuration(context, AppTokens.animFast);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: GlassCard(
          blurSigma: 24,
          borderRadius: BorderRadius.circular(30),
          tintColor: isDark
              ? AppTokens.darkSurface.withValues(alpha: 0.86)
              : Colors.white.withValues(alpha: 0.86),
          borderColor: isDark
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white,
          shadows: [
            BoxShadow(
              color: (isDark ? Colors.black : AppTokens.textPrimary)
                  .withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 28,
              spreadRadius: -4,
              offset: const Offset(0, 10),
            ),
          ],
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final activeColor = isDark
                  ? AppTokens.darkBlueAccent
                  : AppTokens.bpsBlueDark;
              final inactiveColor = isDark
                  ? AppTokens.darkTextSecondary
                  : const Color(0xFF627D98);
              final haloColor = isDark
                  ? AppTokens.darkBlueAccent.withValues(alpha: 0.20)
                  : AppTokens.bpsBlue.withValues(alpha: 0.15);

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: item.label,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTap(index),
                      borderRadius: BorderRadius.circular(24),
                      child: AnimatedContainer(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        constraints: const BoxConstraints(minHeight: 58),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? haloColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTokens.bpsBlue.withValues(
                                      alpha: isDark ? 0.16 : 0.12,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isSelected ? item.selectedIcon : item.icon,
                              size: 24,
                              color: isSelected ? activeColor : inactiveColor,
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color:
                                      isSelected ? activeColor : inactiveColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            AnimatedContainer(
                              duration: duration,
                              width: isSelected ? 18 : 0,
                              height: 3,
                              decoration: BoxDecoration(
                                color: activeColor,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusPill,
                                ),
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
        ),
      ),
    );
  }
}
