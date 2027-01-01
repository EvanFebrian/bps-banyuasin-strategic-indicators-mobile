import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/display_preference_cubit.dart';
import '../theme/theme_cubit.dart';
import 'app_button.dart';
import 'app_status_badge.dart';
import 'app_surfaces.dart';

/// Dialog konfirmasi pakai ulang sebelum tindakan yang tidak bisa dibatalkan.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Ya, Lanjutkan',
    this.cancelLabel = 'Batal',
    this.icon = Icons.help_outline_rounded,
    this.confirmVariant = AppButtonVariant.cta,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final AppButtonVariant confirmVariant;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Ya, Lanjutkan',
    String cancelLabel = 'Batal',
    IconData icon = Icons.help_outline_rounded,
    AppButtonVariant confirmVariant = AppButtonVariant.cta,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        confirmVariant: confirmVariant,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
        isDark ? AppTokens.darkOrangeAccent : AppTokens.bpsOrangeDark;
    final iconBg = isDark
        ? const Color(0xFF3A2814)
        : AppTokens.bpsOrange.withValues(alpha: 0.16);

    return Dialog(
      backgroundColor: AppTokens.solidSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        side: BorderSide(color: AppTokens.borderColor(context), width: 1.2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: iconColor),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Text(
                title,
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
              const SizedBox(height: AppTokens.spaceLg),
              AppButton(
                label: confirmLabel,
                variant: confirmVariant,
                icon: Icons.check_rounded,
                fullWidth: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: AppTokens.spaceSm),
              AppButton(
                label: cancelLabel,
                variant: AppButtonVariant.secondary,
                icon: Icons.close_rounded,
                fullWidth: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lembar pengaturan tampilan (Tema Warna & Mode Solid Hemat Performa).
class AppAppearanceSheet extends StatelessWidget {
  const AppAppearanceSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTokens.solidSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusLg),
        ),
      ),
      builder: (_) => const AppAppearanceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = AppTokens.onSurface(context);
    final mutedColor = AppTokens.onSurfaceMuted(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTokens.borderColor(context),
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Text(
              'Pengaturan Tampilan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih warna dan efek layar yang paling nyaman untuk Anda.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Text(
              'Tema Warna',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: AppTokens.spaceXs),
            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return Column(
                  children: [
                    _ThemeOptionTile(
                      icon: Icons.brightness_auto_outlined,
                      title: 'Ikuti Pengaturan HP',
                      subtitle: 'Menyesuaikan otomatis dengan layar ponsel',
                      selected: themeMode == ThemeMode.system,
                      onTap: () => context
                          .read<ThemeCubit>()
                          .setThemeMode(ThemeMode.system),
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    _ThemeOptionTile(
                      icon: Icons.light_mode_outlined,
                      title: 'Mode Terang',
                      subtitle: 'Latar cerah, cocok untuk siang hari',
                      selected: themeMode == ThemeMode.light,
                      onTap: () => context
                          .read<ThemeCubit>()
                          .setThemeMode(ThemeMode.light),
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    _ThemeOptionTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Mode Gelap',
                      subtitle: 'Latar gelap, nyaman untuk malam hari',
                      selected: themeMode == ThemeMode.dark,
                      onTap: () => context
                          .read<ThemeCubit>()
                          .setThemeMode(ThemeMode.dark),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              'Kenyamanan & Performa',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: AppTokens.spaceXs),
            BlocBuilder<DisplayPreferenceCubit, bool>(
              builder: (context, useSolid) {
                return SolidCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: useSolid,
                    onChanged: (value) =>
                        context.read<DisplayPreferenceCubit>().setSolidMode(
                              value,
                            ),
                    title: Text(
                      'Tampilan Solid (Hemat Performa)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Matikan efek kaca buram agar aplikasi lebih ringan di ponsel spesifikasi rendah.',
                        style: TextStyle(
                          fontSize: 15,
                          color: mutedColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppTokens.spaceLg),
            AppButton(
              label: 'Selesai',
              icon: Icons.check_rounded,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.primaryText(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SolidCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: selected ? accent : AppTokens.borderColor(context),
      backgroundColor: selected
          ? (isDark
              ? const Color(0xFF14314A)
              : AppTokens.bpsBlue.withValues(alpha: 0.08))
          : AppTokens.solidSurface(context),
      child: Row(
        children: [
          Icon(icon, size: 26, color: selected ? accent : AppTokens.onSurfaceMuted(context)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppTokens.onSurfaceMuted(context),
                  ),
                ),
              ],
            ),
          ),
          if (selected) ...[
            const SizedBox(width: 8),
            const AppStatusBadge(
              label: 'Aktif',
              icon: Icons.check_circle_rounded,
              tone: AppStatusTone.positive,
            ),
          ],
        ],
      ),
    );
  }
}
