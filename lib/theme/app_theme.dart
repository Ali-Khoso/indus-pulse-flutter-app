import 'package:material_ui/material_ui.dart';

/// Matte grays for everything; colour is kept for flood status only.
abstract final class AppColors {
  static const ground = Color(0xFF121212);
  static const nav = Color(0xFF161617);
  static const card = Color(0xFF1C1C1E);
  static const pressed = Color(0xFF2A2A2C);
  static const border = Color(0xFF3A3A3C);
  static const outline = Color(0xFF6E6E73);
  static const water = Color(0xFF212627);
  static const waterBack = Color(0xFF2B3031);
  static const waterLine = Color(0xFF7B878A);
  static const text = Color(0xFFEDEDED);
  static const quiet = Color(0xFFB4B4B8);
}

/// The bundled fonts are variable, so the weight axis is set by hand.
abstract final class AppText {
  static const _arabic = ['NotoNaskhArabic'];

  static TextStyle serif(
    double size, {
    double weight = 300,
    double height = 1,
  }) => TextStyle(
    fontFamily: 'Newsreader',
    fontFamilyFallback: _arabic,
    fontSize: size,
    height: height,
    color: AppColors.text,
    fontVariations: [FontVariation('wght', weight)],
    fontFeatures: const [FontFeature.liningFigures()],
  );

  static TextStyle sans(
    double size, {
    double weight = 400,
    Color color = AppColors.text,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: 'InstrumentSans',
    fontFamilyFallback: _arabic,
    fontSize: size,
    height: height,
    color: color,
    fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w400,
    fontVariations: [FontVariation('wght', weight)],
  );

  static final body = sans(15);
  static final quiet = sans(15, color: AppColors.quiet);
  static final small = sans(13, color: AppColors.quiet);
  static final strong = sans(15, weight: 600);
}

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.ground,
  fontFamily: 'InstrumentSans',
  fontFamilyFallback: const ['NotoNaskhArabic'],
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  colorScheme: const ColorScheme.dark(
    surface: AppColors.ground,
    primary: AppColors.text,
    onPrimary: AppColors.ground,
    onSurface: AppColors.text,
    outline: AppColors.border,
  ),
);
