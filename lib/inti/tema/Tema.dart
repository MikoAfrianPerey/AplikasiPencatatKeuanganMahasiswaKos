import 'package:flutter/material.dart';

class Tema {
  static const Color benihWarna = Color(0xFF0D9488);
  static const Color permukaanTerang = Color(0xFFF8FAFC);
  static const Color permukaanGelap = Color(0xFF0F172A);

  static ThemeData get terang => _bangun(Brightness.light, permukaanTerang);

  static ThemeData get gelap => _bangun(Brightness.dark, permukaanGelap);

  static ThemeData _bangun(Brightness kecerahan, Color permukaan) {
    final skema = ColorScheme.fromSeed(
      seedColor: benihWarna,
      brightness: kecerahan,
    ).copyWith(surface: permukaan);

    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: permukaan,
      cardTheme: CardThemeData(
        elevation: 0,
        color: skema.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 3,
        backgroundColor: skema.surfaceContainerLowest,
        indicatorColor: skema.primaryContainer,
      ),
      textTheme: _angkaSejajar(_dasarTeks(kecerahan)),
    );
  }

  static TextTheme _dasarTeks(Brightness kecerahan) =>
      kecerahan == Brightness.dark
          ? Typography.material2021().white
          : Typography.material2021().black;

  static TextTheme _angkaSejajar(TextTheme teks) => teks.copyWith(
        displayLarge: teks.displayLarge?.copyWith(fontFeatures: _angka),
        displayMedium: teks.displayMedium?.copyWith(fontFeatures: _angka),
        displaySmall: teks.displaySmall?.copyWith(fontFeatures: _angka),
        headlineLarge: teks.headlineLarge?.copyWith(fontFeatures: _angka),
        headlineMedium: teks.headlineMedium?.copyWith(fontFeatures: _angka),
        headlineSmall: teks.headlineSmall?.copyWith(fontFeatures: _angka),
        titleLarge: teks.titleLarge?.copyWith(fontFeatures: _angka),
        titleMedium: teks.titleMedium?.copyWith(fontFeatures: _angka),
        titleSmall: teks.titleSmall?.copyWith(fontFeatures: _angka),
        bodyLarge: teks.bodyLarge?.copyWith(fontFeatures: _angka),
        bodyMedium: teks.bodyMedium?.copyWith(fontFeatures: _angka),
        bodySmall: teks.bodySmall?.copyWith(fontFeatures: _angka),
        labelLarge: teks.labelLarge?.copyWith(fontFeatures: _angka),
        labelMedium: teks.labelMedium?.copyWith(fontFeatures: _angka),
        labelSmall: teks.labelSmall?.copyWith(fontFeatures: _angka),
      );

  static const _angka = [FontFeature.tabularFigures()];
}
