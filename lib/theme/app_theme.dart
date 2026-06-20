import 'package:flutter/material.dart';

/// Paleta y tema de Valentine.
///
/// Inspirado en el reproductor de macOS: fondo profundo, glassmorphism
/// (vidrio esmerilado translúcido) y brillos neón que se adaptan al color
/// dominante de la carátula que está sonando.
class AppColors {
  AppColors._();

  // Fondo en degradado (de casi negro a un violeta profundo).
  static const Color bgTop = Color(0xFF120C1F);
  static const Color bgMid = Color(0xFF1A1026);
  static const Color bgBottom = Color(0xFF0A0710);

  // Vidrio.
  static const Color glassFill = Color(0x14FFFFFF); // blanco 8%
  static const Color glassStroke = Color(0x26FFFFFF); // blanco 15%

  // Neón por defecto (cuando aún no hay carátula analizada).
  static const Color neon = Color(0xFFFF4D8D); // rosa San Valentín
  static const Color neonAlt = Color(0xFF7C4DFF); // violeta

  // Texto.
  static const Color textPrimary = Color(0xFFF5F3FA);
  static const Color textSecondary = Color(0xFFB7B1C4);
  static const Color textTertiary = Color(0xFF807A8E);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bgBottom,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neon,
        secondary: AppColors.neonAlt,
        surface: AppColors.bgMid,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
        fontFamily: 'Roboto',
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 3,
        overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      splashColor: Colors.white10,
      highlightColor: Colors.white10,
    );
  }

  /// Degradado de fondo de la app.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.bgTop, AppColors.bgMid, AppColors.bgBottom],
    stops: [0.0, 0.55, 1.0],
  );
}
