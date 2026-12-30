import 'package:material_ui/material_ui.dart';

/// Accessible, WCAG AA/AAA-minded color palette designed for senior legibility.
class AppColors {
  // Primary deep teal (high contrast against white text & light surfaces)
  static const Color primary = Color(0xFF0B5E58);
  static const Color primaryDark = Color(0xFF064440);
  static const Color primaryLight = Color(0xFFCCFBF1);
  static const Color primarySurface = Color(0xFFF0FDFA);

  // Semantic accents with high-contrast text tones
  static const Color sos = Color(0xFFB91C1C);
  static const Color sosDark = Color(0xFF991B1B);
  static const Color sosLight = Color(0xFFFEE2E2);

  static const Color amber = Color(0xFFB45309);
  static const Color amberLight = Color(0xFFFEF3C7);

  static const Color sage = Color(0xFF166534);
  static const Color sageLight = Color(0xFFDCFCE7);

  static const Color blue = Color(0xFF1D4ED8);
  static const Color blueLight = Color(0xFFDBEAFE);

  static const Color violet = Color(0xFF6D28D9);
  static const Color violetLight = Color(0xFFEDE9FE);

  // Warm, low-glare surfaces & crisp ink neutrals
  static const Color background = Color(0xFFF6F5F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD6D3CD);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF374151);
  static const Color textMuted = Color(0xFF4B5563);

  // High-contrast overrides
  static const Color hcBackground = Color(0xFFFFFFFF);
  static const Color hcBorder = Color(0xFF111827);
  static const Color hcText = Color(0xFF000000);
}

class AppTheme {
  static ThemeData buildTheme({bool highContrast = false}) {
    final primaryColor = highContrast ? const Color(0xFF053835) : AppColors.primary;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      onPrimary: Colors.white,
      secondary: highContrast ? const Color(0xFF7C2D12) : AppColors.amber,
      error: AppColors.sos,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: highContrast ? AppColors.hcText : AppColors.textPrimary,
      brightness: Brightness.light,
    );

    final textColor = highContrast ? AppColors.hcText : AppColors.textPrimary;
    final subColor = highContrast ? AppColors.hcText : AppColors.textSecondary;
    final borderColor = highContrast ? AppColors.hcBorder : AppColors.border;
    final bgColor = highContrast ? AppColors.hcBackground : AppColors.background;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgColor,
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 1.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: textColor,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: highContrast ? 0 : 0.8,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: borderColor,
            width: highContrast ? 2.0 : 1.1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: borderColor, width: highContrast ? 2.0 : 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        extendedTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: borderColor,
            width: highContrast ? 1.8 : 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: primaryColor,
            width: 2.2,
          ),
        ),
        labelStyle: TextStyle(
          fontSize: 16,
          color: subColor,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          fontSize: 15.5,
          color: AppColors.textMuted,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        height: 78,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.primaryDark : subColor,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 28,
            color: selected ? AppColors.primaryDark : subColor,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        selectedIconTheme: const IconThemeData(
          size: 28,
          color: AppColors.primaryDark,
        ),
        unselectedIconTheme: IconThemeData(
          size: 26,
          color: subColor,
        ),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: subColor,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primaryLight,
        side: BorderSide(color: borderColor, width: highContrast ? 1.8 : 1.1),
        labelStyle: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: const TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          color: textColor,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: textColor,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textColor,
          height: 1.3,
        ),
        bodyLarge: TextStyle(
          fontSize: 17,
          color: textColor,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          color: subColor,
          height: 1.42,
        ),
      ),
    );
  }
}
