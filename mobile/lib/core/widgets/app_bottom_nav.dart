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

/// Navigasi bawah maksimal 5 menu dengan gaya liquid glass (cadangan solid),
/// label teks selalu terlihat, dan aman terhadap layar kecil serta font besar.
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

    return ColoredBox(
      color: isDark ? AppTokens.darkBackground : AppTokens.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: GlassCard(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            tintColor: isDark
                ? AppTokens.darkSurface.withValues(alpha: 0.90)
                : Colors.white.withValues(alpha: 0.88),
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
                    : AppTokens.textSecondary;
                final pillBg = isSelected
                    ? (isDark
                        ? AppTokens.darkBlueAccent.withValues(alpha: 0.22)
                        : AppTokens.bpsBlue.withValues(alpha: 0.16))
                    : Colors.transparent;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: item.label,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onTap(index),
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        child: AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          constraints: const BoxConstraints(minHeight: 56),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusMd),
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
                              const SizedBox(height: 3),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? activeColor
                                        : inactiveColor,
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
      ),
    );
  }
}
