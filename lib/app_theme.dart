import 'package:material_ui/material_ui.dart';

/// All colors and text styles of GÖSHT live in this one file,
/// so the look of the whole app can be changed in one place.
class AppColors {
  // Brand colors
  static const Color orange = Color(0xFFE8682A); // Warm primary orange
  static const Color orangeDark = Color(0xFFC24E16); // Pressed / gradients
  static const Color gold = Color(0xFFF2B45A); // Accent (like the logo text)

  // Light mode
  static const Color cream = Color(0xFFFFF8EF); // Page background
  static const Color creamDark = Color(0xFFF6EADB); // Image placeholders
  static const Color white = Color(0xFFFFFFFF); // Cards
  static const Color darkText = Color(0xFF2B1D14); // Headings / body text
  static const Color mutedText = Color(0xFF8A7765); // Secondary text

  // Dark mode
  static const Color darkBackground = Color(0xFF17110D);
  static const Color darkSurface = Color(0xFF251C16);
  static const Color darkSurfaceHigh = Color(0xFF33271F);
  static const Color lightText = Color(0xFFF6EBDD);
  static const Color darkMutedText = Color(0xFFB8A592);
}

class AppTheme {
  /// Elegant serif font for headings (bundled in assets/fonts).
  static const String headingFont = 'PlayfairDisplay';

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color background = isDark
        ? AppColors.darkBackground
        : AppColors.cream;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.white;
    final Color text = isDark ? AppColors.lightText : AppColors.darkText;
    final Color muted = isDark ? AppColors.darkMutedText : AppColors.mutedText;

    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.orange,
          onPrimary: AppColors.white,
          secondary: AppColors.gold,
          surface: surface,
          onSurface: text,
          onSurfaceVariant: muted,
          surfaceContainerHighest: isDark
              ? AppColors.darkSurfaceHigh
              : AppColors.creamDark,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,

      // Serif font for big titles, the default system font for normal text.
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 30,
          height: 1.2,
          color: text,
        ),
        headlineMedium: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 26,
          height: 1.2,
          color: text,
        ),
        headlineSmall: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w600,
          fontSize: 22,
          color: text,
        ),
        titleLarge: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: text,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: text,
        ),
        titleSmall: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          height: 1.25,
          color: text,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.55, color: text),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: text),
        bodySmall: TextStyle(fontSize: 12.5, color: muted),
        labelLarge: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 24,
          color: text,
        ),
      ),

      // Bottom navigation bar: the selected tab gets an orange "pill".
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black26,
        height: 70,
        indicatorColor: AppColors.orange.withValues(alpha: isDark ? 0.3 : 0.15),
        iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.orange : muted,
            size: 26,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          final bool selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.orange : muted,
          );
        }),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surface,
        side: BorderSide(color: muted.withValues(alpha: 0.25)),
        labelStyle: TextStyle(color: text, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkText,
        contentTextStyle: const TextStyle(color: AppColors.white),
        actionTextColor: AppColors.gold,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.orange,
      ),
    );
  }

  /// The soft shadow used under every card.
  static List<BoxShadow> cardShadow(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.35)
            : const Color(0xFF8A5A2B).withValues(alpha: 0.10),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];
  }
}
