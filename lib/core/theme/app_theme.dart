import 'package:flutter/material.dart';

class C {
  static const mint = Color(0xFFDCEFE5);
  static const sage = Color(0xFFA8C9B5);
  static const forest = Color(0xFF527D68);
  static const cream = Color(0xFFF7F8F4);
  static const charcoal = Color(0xFF293B34);
  static const income = Color(0xFF6BA989);
  static const expense = Color(0xFFE58B83);
  static const blue = Color(0xFF83AFC9);
  static const amber = Color(0xFFE8BE78);
  static const grey = Color(0xFF8C9690);
  static const darkBg = Color(0xFF1B2622);
  static const darkCard = Color(0xFF24332D);
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final d = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: C.forest, brightness: b).copyWith(
      primary: d ? C.sage : C.forest,
      onPrimary: d ? C.charcoal : Colors.white,
      surface: d ? C.darkCard : Colors.white,
      onSurface: d ? C.cream : C.charcoal,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: d ? C.darkBg : C.cream,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: d ? C.darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: d ? C.forest : C.mint,
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
