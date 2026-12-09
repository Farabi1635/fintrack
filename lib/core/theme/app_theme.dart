import 'package:flutter/material.dart';

class C {
  // Aksen biru (tombol, chip terpilih, menu, logo)
  static const mint = Color(0xFFDBEAFE);
  static const sage = Color(0xFF93C5FD);
  static const forest = Color(0xFF1D4ED8);
  static const blue = Color(0xFF60A5FA);
  static const amber = Color(0xFFBAE6FD);
  // Latar & teks netral (bukan biru)
  static const cream = Color(0xFFF5F6F8);
  static const charcoal = Color(0xFF111827);
  static const grey = Color(0xFF64748B);
  static const darkBg = Color(0xFF111418);
  static const darkCard = Color(0xFF1B1F26);
  // Angka: hijau = pemasukan, merah = pengeluaran
  static const income = Color(0xFF16A34A);
  static const expense = Color(0xFFDC2626);
}

class AppTheme {
  /// [font] kosong/null = font bawaan sistem.
  static ThemeData light([String? font]) => _build(Brightness.light, font);
  static ThemeData dark([String? font]) => _build(Brightness.dark, font);

  static ThemeData _build(Brightness b, String? font) {
    final d = b == Brightness.dark;
    final scheme = ColorScheme(
      brightness: b,
      primary: d ? C.sage : C.forest,
      onPrimary: d ? C.charcoal : Colors.white,
      primaryContainer: d ? const Color(0xFF1E3A8A) : C.mint,
      onPrimaryContainer: d ? C.mint : const Color(0xFF1E3A8A),
      secondary: d ? C.blue : C.forest,
      onSecondary: d ? C.charcoal : Colors.white,
      secondaryContainer: d ? const Color(0xFF1E3A8A) : C.mint,
      onSecondaryContainer: d ? C.mint : const Color(0xFF1E3A8A),
      tertiary: C.expense,
      onTertiary: Colors.white,
      error: d ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      onError: d ? const Color(0xFF690005) : Colors.white,
      surface: d ? C.darkCard : Colors.white,
      onSurface: d ? const Color(0xFFF3F4F6) : C.charcoal,
      onSurfaceVariant: d ? const Color(0xFFB8C0CC) : const Color(0xFF4B5563),
      surfaceContainerLowest: d ? C.darkBg : Colors.white,
      surfaceContainerLow: d ? const Color(0xFF1B1F26) : const Color(0xFFF8F9FA),
      surfaceContainer: d ? const Color(0xFF20252C) : const Color(0xFFF1F3F5),
      surfaceContainerHigh: d ? const Color(0xFF262C35) : const Color(0xFFE9ECEF),
      surfaceContainerHighest: d ? const Color(0xFF2D343E) : const Color(0xFFE1E5EA),
      outline: d ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
      outlineVariant: d ? const Color(0xFF343B46) : const Color(0xFFE5E7EB),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: d ? const Color(0xFFF3F4F6) : C.charcoal,
      onInverseSurface: d ? C.charcoal : C.cream,
      inversePrimary: d ? C.forest : C.sage,
      surfaceTint: Colors.transparent,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: (font == null || font.isEmpty) ? null : font,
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
        indicatorColor: d ? const Color(0xFF1E3A8A) : C.mint,
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
