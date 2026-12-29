import 'package:material_ui/material_ui.dart';

/// Estilo visual oscuro de Melodix: fondo casi negro y verdes del logo.
abstract final class MelodixColors {
  static const Color background = Color(0xFF050805);
  static const Color surface = Color(0xFF0E1612);
  static const Color accent = Color(0xFF3DFF8A);
  static const Color accentBright = Color(0xFF5CFF9A);
  static const Color accentMid = Color(0xFF1ED97A);
  static const Color accentDeep = Color(0xFF0B8F55);
  static const Color onAccent = Color(0xFF04140C);
  static const Color muted = Color(0xFFB7C4BC);
  static const Color tabBar = Color(0xFF080C09);
  static const Color accentWash = Color(0x333DFF8A);
  static const Color glass = Color(0xCC08110C);
  static const Color tabMuted = Color(0xFF8B948E);
  static const Color hairline = Color(0x1AFFFFFF);
  static const Color searchFill = Color(0xFF141C18);
}

/// Títulos grandes y texto de apoyo atenuado para el shell con sesión.
abstract final class MelodixText {
  static const TextStyle largeTitle = TextStyle(
    color: Colors.white,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.15,
    height: 1.02,
  );

  static const TextStyle subtitle = TextStyle(
    color: MelodixColors.muted,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.45,
  );
}

/// Imagen de marca empaquetada que usan el splash y la autenticación.
abstract final class MelodixAssets {
  static const String logo = 'assets/branding/melodix_logo.png';
}

ThemeData buildMelodixTheme() {
  const scheme = ColorScheme.dark(
    primary: MelodixColors.accent,
    onPrimary: MelodixColors.onAccent,
    secondary: MelodixColors.accentMid,
    onSecondary: MelodixColors.onAccent,
    surface: MelodixColors.surface,
    onSurface: Colors.white,
    error: Color(0xFFFF8A80),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: MelodixColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: MelodixColors.background,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: MelodixColors.accent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MelodixColors.surface,
      labelStyle: const TextStyle(color: MelodixColors.muted),
      hintStyle: const TextStyle(color: MelodixColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MelodixColors.accent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFF8A80)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: MelodixColors.accent,
        foregroundColor: MelodixColors.onAccent,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: MelodixColors.accent),
    ),
  );
}
