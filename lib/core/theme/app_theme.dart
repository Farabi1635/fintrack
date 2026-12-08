import 'package:flutter/material.dart';

class C {
  static const mint = Color(0xFFDBEAFE);
  static const sage = Color(0xFF93C5FD);
  static const forest = Color(0xFF1D4ED8);
  static const cream = Color(0xFFF4F8FF);
  static const charcoal = Color(0xFF0F2347);
  static const income = Color(0xFF2563EB);
  static const expense = Color(0xFF0284C7);
  static const blue = Color(0xFF60A5FA);
  static const amber = Color(0xFFBAE6FD);
  static const grey = Color(0xFF64748B);
  static const darkBg = Color(0xFF0B1630);
  static const darkCard = Color(0xFF14274E);
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final d = b == Brightness.dark;
    final scheme = ColorScheme(
      brightness: b,
      primary: d ? C.sage : C.forest,
      onPrimary: d ? C.charcoal : Colors.white,
      primaryContainer: d ? C.forest : C.mint,
      onPrimaryContainer: d ? C.mint : C.charcoal,
      secondary: d ? C.blue : C.income,
      onSecondary: d ? C.charcoal : Colors.white,
      secondaryContainer: d ? const Color(0xFF1E3A8A) : C.mint,
      onSecondaryContainer: d ? C.mint : C.charcoal,
      tertiary: C.expense,
      onTertiary: Colors.white,
      error: d ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      onError: d ? const Color(0xFF690005) : Colors.white,
      surface: d ? C.darkCard : Colors.white,
      onSurface: d ? C.cream : C.charcoal,
      onSurfaceVariant: d ? const Color(0xFFB6C6E3) : const Color(0xFF475569),
      surfaceContainerLowest: d ? C.darkBg : Colors.white,
      surfaceContainerLow: d ? C.darkCard : const Color(0xFFF8FAFF),
      surfaceContainer: d ? const Color(0xFF1A2F5C) : const Color(0xFFEFF5FF),
      surfaceContainerHigh: d ? const Color(0xFF1E3A66) : const Color(0xFFE5EEFF),
      surfaceContainerHighest: d ? const Color(0xFF254477) : const Color(0xFFDBE7FB),
      outline: d ? C.grey : const Color(0xFF94A3B8),
      outlineVariant: d ? const Color(0xFF2B4373) : const Color(0xFFD5E2F7),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: d ? C.cream : C.charcoal,
      onInverseSurface: d ? C.charcoal : C.cream,
      inversePrimary: d ? C.forest : C.sage,
      surfaceTint: Colors.transparent,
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
        fillColor: scheme.surface,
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
