import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

/// Paleta de MANO A MANO. Ver docs/IDENTIDAD_VISUAL.md.
class AppColors {
  AppColors._();
  static const deepGreen = Color(0xFF1F5A44);
  static const deepGreenDark = Color(0xFF16402F);
  static const softGreen = Color(0xFF8CC7A1);
  static const softGreenBg = Color(0xFFE8F3EC);
  static const warmWhite = Color(0xFFFBF8F3);
  static const beige = Color(0xFFF1E9DD);
  static const sand = Color(0xFFE3CDB0);
  static const ink = Color(0xFF1E2421);
  static const textSecondary = Color(0xFF6B6F6C);
}

class AppTheme {
  AppTheme._();

  static const bodyFont = 'NunitoSans';
  static const displayFont = 'Fraunces';

  /// Estilo de titulares editoriales (Fraunces).
  static TextStyle display(BuildContext context, {double size = 28, Color? color}) => TextStyle(
    fontFamily: displayFont,
    fontSize: size,
    height: 1.15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.deepGreen,
      primary: AppColors.deepGreen,
      onPrimary: Colors.white,
      secondary: AppColors.softGreen,
      onSecondary: AppColors.deepGreenDark,
      secondaryContainer: AppColors.softGreenBg,
      onSecondaryContainer: AppColors.deepGreenDark,
      tertiary: const Color(0xFF9A6B3C),
      tertiaryContainer: AppColors.sand,
      onTertiaryContainer: const Color(0xFF4A3218),
      surface: AppColors.warmWhite,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF7F2EA),
      surfaceContainer: AppColors.beige,
      surfaceContainerHighest: const Color(0xFFEDE4D6),
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.textSecondary,
      outlineVariant: const Color(0xFFE4DCCF),
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.deepGreen,
      brightness: Brightness.dark,
      secondary: AppColors.softGreen,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    final light = scheme.brightness == Brightness.light;
    final cardColor = light ? Colors.white : scheme.surfaceContainer;
    const radius = 22.0;
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      // Transiciones entre pantallas: eje compartido horizontal, suave y consistente.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
        },
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        headlineSmall: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0.5,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        shadowColor: AppColors.deepGreen.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: cardColor,
        selectedColor: scheme.secondaryContainer,
        labelStyle: TextStyle(fontFamily: bodyFont, fontWeight: FontWeight.w600, color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: bodyFont, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: bodyFont, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontFamily: bodyFont, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: bodyFont,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      // Fondo y texto siempre contrastados (en modo oscuro el fondo es claro).
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: light ? AppColors.ink : AppColors.warmWhite,
        contentTextStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 15,
          height: 1.35,
          color: light ? AppColors.warmWhite : AppColors.ink,
        ),
        actionTextColor: light ? AppColors.softGreen : AppColors.deepGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}
