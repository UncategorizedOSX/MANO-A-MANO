import 'package:material_ui/material_ui.dart';

/// Paleta NEON JACKPOT: negro/azul profundo, dorado y neón violeta.
abstract final class NeonColors {
  static const night = Color(0xFF05060F);
  static const deepBlue = Color(0xFF0A1033);
  static const panel = Color(0xFF111735);
  static const gold = Color(0xFFFFC94D);
  static const goldDeep = Color(0xFFC98A12);
  static const violet = Color(0xFFB04DFF);
  static const magenta = Color(0xFFFF3DCB);
  static const cyan = Color(0xFF3DF2FF);
  static const text = Color(0xFFF3F1FF);
  static const textDim = Color(0xFF9BA0C8);

  static const goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF0B3), gold, goldDeep],
  );
}

abstract final class NeonTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: NeonColors.violet,
      brightness: Brightness.dark,
      primary: NeonColors.gold,
      secondary: NeonColors.violet,
      surface: NeonColors.panel,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: NeonColors.night,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
      ).apply(bodyColor: NeonColors.text, displayColor: NeonColors.text),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
