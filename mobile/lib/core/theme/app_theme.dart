import 'package:material_ui/material_ui.dart';

/// Seluruh design token resmi identitas BPS & aksesibilitas terpusat di satu file.
class AppTokens {
  const AppTokens._();

  // Identitas warna resmi BPS
  static const Color bpsBlue = Color(0xFF0093DD);
  static const Color bpsGreen = Color(0xFF68B92E);
  static const Color bpsOrange = Color(0xFFEB891B);
  static const Color textPrimary = Color(0xFF102A43);
  static const Color textSecondary = Color(0xFF334E68);
  static const Color background = Color(0xFFE6EEF6);

  // Varian gelap berkontras tinggi (>= 4.5:1 untuk teks kecil & tombol berteks putih)
  static const Color bpsBlueDark = Color(0xFF005A96);
  static const Color bpsGreenDark = Color(0xFF3D7A1C);
  static const Color bpsOrangeDark = Color(0xFFA85800);
  static const Color errorDark = Color(0xFFB42318);

  // Token Mode Gelap
  static const Color darkBackground = Color(0xFF07121E);
  static const Color darkSurface = Color(0xFF152536);
  static const Color darkSurfaceElevated = Color(0xFF1D3248);
  static const Color darkBorder = Color(0xFF2D4660);
  static const Color darkTextPrimary = Color(0xFFF1F6FA);
  static const Color darkTextSecondary = Color(0xFFC2D4E6);
  static const Color darkBlueAccent = Color(0xFF5CC4FF);
  static const Color darkGreenAccent = Color(0xFF8BE052);
  static const Color darkOrangeAccent = Color(0xFFFFB454);
  static const Color darkErrorAccent = Color(0xFFFF8A80);

  // Gradasi latar sejuk berkontras lembut agar kartu konten putih lebih menonjol
  static const List<Color> lightBackdropColors = [
    Color(0xFFD9E9F7),
    Color(0xFFE8EFF6),
    Color(0xFFDCEEE2),
  ];

  static const List<Color> darkBackdropColors = [
    Color(0xFF06101B),
    Color(0xFF091420),
    Color(0xFF071613),
  ];

  // Garis tepi, sudut membulat, jarak, target sentuh, efek kaca
  static const Color lightBorder = Color(0xFFD4E3F0);
  static const Color lightGlassBorder = Color(0xCCFFFFFF);
  static const Color darkGlassBorder = Color(0x408FD3FF);

  static const double radiusSm = 14.0;
  static const double radiusMd = 22.0;
  static const double radiusLg = 26.0;
  static const double radiusPill = 999.0;

  static const double spaceXs = 8.0;
  static const double spaceSm = 12.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 22.0;
  static const double spaceXl = 28.0;

  static const double minTouchTarget = 48.0;
  static const double glassBlurSigma = 18.0;

  // Durasi animasi singkat & mendukung pengaturan "kurangi gerakan"
  static const Duration animFast = Duration(milliseconds: 160);
  static const Duration animNormal = Duration(milliseconds: 220);

  static Duration motionDuration(
    BuildContext context, [
    Duration base = animNormal,
  ]) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ??
        MediaQuery.maybeOf(context)?.disableAnimations ??
        false;
    return disableAnimations ? Duration.zero : base;
  }

  /// Helper warna adaptif terhadap mode terang / gelap.
  static Color onSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextPrimary
        : textPrimary;
  }

  static Color onSurfaceMuted(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextSecondary
        : textSecondary;
  }

  static Color primaryText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBlueAccent
        : bpsBlueDark;
  }

  static Color successText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkGreenAccent
        : bpsGreenDark;
  }

  static Color warningText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkOrangeAccent
        : bpsOrangeDark;
  }

  static Color solidSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSurface
        : Colors.white;
  }

  static Color borderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBorder
        : lightBorder;
  }
}

class AppTheme {
  const AppTheme._();

  // Alias kompatibilitas untuk layar Tahap 2–6 agar langsung memakai varian kontras tinggi
  static const Color primaryBlue = AppTokens.bpsBlueDark;
  static const Color accentOrange = AppTokens.bpsOrangeDark;
  static const Color accentGreen = AppTokens.bpsGreenDark;
  static const Color surfaceBackground = AppTokens.background;

  static TextTheme _buildTextTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: primary,
        height: 1.25,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: primary,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: primary,
        height: 1.55,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primary,
        height: 1.55,
      ),
      bodySmall: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: secondary,
        height: 1.45,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.25,
      ),
      labelMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: secondary,
        height: 1.25,
      ),
    );
  }

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppTokens.bpsBlue,
      brightness: Brightness.light,
      primary: AppTokens.bpsBlueDark,
      onPrimary: Colors.white,
      secondary: AppTokens.bpsOrangeDark,
      onSecondary: Colors.white,
      tertiary: AppTokens.bpsGreenDark,
      onTertiary: Colors.white,
      surface: Colors.white,
      onSurface: AppTokens.textPrimary,
      onSurfaceVariant: AppTokens.textSecondary,
      error: AppTokens.errorDark,
      onError: Colors.white,
    );

    final textTheme = _buildTextTheme(
      primary: AppTokens.textPrimary,
      secondary: AppTokens.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.background,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.bpsBlueDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: const BorderSide(color: AppTokens.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          color: AppTokens.textSecondary,
          fontSize: 16,
        ),
        labelStyle: const TextStyle(
          color: AppTokens.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: const TextStyle(
          color: AppTokens.textSecondary,
          fontSize: 14,
        ),
        errorStyle: const TextStyle(
          color: AppTokens.errorDark,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.lightBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.lightBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.bpsBlueDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.errorDark, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.bpsBlueDark,
          foregroundColor: Colors.white,
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.bpsBlueDark,
          side: const BorderSide(color: AppTokens.bpsBlueDark, width: 1.5),
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.bpsBlueDark,
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppTokens.bpsBlue.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? AppTokens.bpsBlueDark
                : AppTokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? AppTokens.bpsBlueDark
                : AppTokens.textSecondary,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppTokens.bpsBlue.withValues(alpha: 0.18),
        side: const BorderSide(color: AppTokens.lightBorder, width: 1.2),
        labelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTokens.textPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppTokens.bpsBlueDark,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTokens.textPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppTokens.bpsBlue,
      brightness: Brightness.dark,
      primary: AppTokens.darkBlueAccent,
      onPrimary: AppTokens.darkBackground,
      secondary: AppTokens.darkOrangeAccent,
      onSecondary: AppTokens.darkBackground,
      tertiary: AppTokens.darkGreenAccent,
      onTertiary: AppTokens.darkBackground,
      surface: AppTokens.darkSurface,
      onSurface: AppTokens.darkTextPrimary,
      onSurfaceVariant: AppTokens.darkTextSecondary,
      error: AppTokens.darkErrorAccent,
      onError: AppTokens.darkBackground,
    );

    final textTheme = _buildTextTheme(
      primary: AppTokens.darkTextPrimary,
      secondary: AppTokens.darkTextSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.darkBackground,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.darkSurface,
        foregroundColor: AppTokens.darkTextPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppTokens.darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: const BorderSide(color: AppTokens.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          color: AppTokens.darkTextSecondary,
          fontSize: 16,
        ),
        labelStyle: const TextStyle(
          color: AppTokens.darkTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: const TextStyle(
          color: AppTokens.darkTextSecondary,
          fontSize: 14,
        ),
        errorStyle: const TextStyle(
          color: AppTokens.darkErrorAccent,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.darkBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(color: AppTokens.darkBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(
            color: AppTokens.darkBlueAccent,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: const BorderSide(
            color: AppTokens.darkErrorAccent,
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.bpsBlueDark,
          foregroundColor: Colors.white,
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.darkBlueAccent,
          side: const BorderSide(color: AppTokens.darkBlueAccent, width: 1.5),
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.darkBlueAccent,
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppTokens.darkSurface,
        indicatorColor: AppTokens.darkBlueAccent.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? AppTokens.darkBlueAccent
                : AppTokens.darkTextSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? AppTokens.darkBlueAccent
                : AppTokens.darkTextSecondary,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.darkSurface,
        selectedColor: AppTokens.darkBlueAccent.withValues(alpha: 0.24),
        side: const BorderSide(color: AppTokens.darkBorder, width: 1.2),
        labelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTokens.darkTextPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppTokens.darkBlueAccent,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTokens.darkSurfaceElevated,
        contentTextStyle: const TextStyle(
          color: AppTokens.darkTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
    );
  }
}
