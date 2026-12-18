import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const Color royalNavy = Color(0xFF0F2537);
  static const Color academicIndigo = Color(0xFF1D4E6E);
  static const Color warmAmber = Color(0xFFE69F35);
  static const Color careerTeal = Color(0xFF147D58);
  static const Color interviewCoral = Color(0xFFCC6E22);
  static const Color dangerCrimson = Color(0xFFB8323A);

  static const double buttonRadius = 14.0;
  static const double cardRadius = 16.0;

  static ThemeData light() {
    final base = FlexThemeData.light(
      colors: const FlexSchemeColor(
        primary: academicIndigo,
        primaryContainer: Color(0xFFEBF3FA),
        secondary: warmAmber,
        secondaryContainer: Color(0xFFFEF3DF),
        tertiary: careerTeal,
        tertiaryContainer: Color(0xFFE3F6EE),
        error: dangerCrimson,
      ),
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 6,
      scaffoldBackground: const Color(0xFFF2F5F9),
      useMaterial3: true,
    );
    return _customize(base);
  }

  static ThemeData dark() {
    final base = FlexThemeData.dark(
      colors: const FlexSchemeColor(
        primary: Color(0xFF7CC5F0),
        primaryContainer: Color(0xFF153852),
        secondary: warmAmber,
        secondaryContainer: Color(0xFF473517),
        tertiary: Color(0xFF6CE5B6),
        tertiaryContainer: Color(0xFF123D30),
        error: Color(0xFFFF8A92),
      ),
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 10,
      scaffoldBackground: const Color(0xFF0A1520),
      surface: const Color(0xFF132638),
      useMaterial3: true,
    );
    return _customize(base);
  }

  static ThemeData _customize(ThemeData base) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius));
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: royalNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: shape,
          minimumSize: const Size.fromHeight(46),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          minimumSize: const Size.fromHeight(46),
          side: BorderSide(color: base.colorScheme.primary, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: base.colorScheme.outlineVariant.withValues(alpha: 0.55)),
        ),
        margin: const EdgeInsets.only(bottom: 10),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
