import 'package:flutter/material.dart';

/// Palet warna aplikasi.
///
/// Kedua aplikasi memakai gaya Helios (kanvas gelap pekat + kartu translusen),
/// hanya beda aksen: panel admin [AppColors.applyHelios] (rose/pink) dan
/// aplikasi karyawan [AppColors.applyHeliosBlue] (biru). Semua layar dan
/// widget membaca warna dari sini sehingga ikut berubah tanpa menyentuh
/// satu per satu.
class AppColors {
  AppColors._();

  // -- Tema terang (karyawan) --------------------------------------------
  static Color primary = const Color(0xFF1D4ED8);
  static Color primaryDark = const Color(0xFF172554);
  static Color accent = const Color(0xFF06B6D4);
  static Color navy = const Color(0xFF0F172A);
  static Color background = const Color(0xFFF4F7FB);
  static Color surface = Colors.white;
  static Color textPrimary = const Color(0xFF0F172A);
  static Color textMuted = const Color(0xFF64748B);
  static Color border = const Color(0xFFE2E8F0);
  static Color green = const Color(0xFF16A34A);
  static Color greenSoft = const Color(0xFFDCFCE7);
  static Color amber = const Color(0xFFF59E0B);
  static Color amberSoft = const Color(0xFFFEF3C7);
  static Color red = const Color(0xFFDC2626);
  static Color redSoft = const Color(0xFFFEE2E2);
  static Color blueSoft = const Color(0xFFDBEAFE);
  static Color fieldFill = const Color(0xFFF8FAFC);
  static Color chipFill = const Color(0xFFF1F5F9);

  /// Kembalikan palet ke tema terang default (karyawan).
  static void applyLight() {
    primary = const Color(0xFF1D4ED8);
    primaryDark = const Color(0xFF172554);
    accent = const Color(0xFF06B6D4);
    navy = const Color(0xFF0F172A);
    background = const Color(0xFFF4F7FB);
    surface = Colors.white;
    textPrimary = const Color(0xFF0F172A);
    textMuted = const Color(0xFF64748B);
    border = const Color(0xFFE2E8F0);
    green = const Color(0xFF16A34A);
    greenSoft = const Color(0xFFDCFCE7);
    amber = const Color(0xFFF59E0B);
    amberSoft = const Color(0xFFFEF3C7);
    red = const Color(0xFFDC2626);
    redSoft = const Color(0xFFFEE2E2);
    blueSoft = const Color(0xFFDBEAFE);
    fieldFill = const Color(0xFFF8FAFC);
    chipFill = const Color(0xFFF1F5F9);
  }

  /// Terapkan palet Helios untuk panel admin: kanvas hitam pekat, kartu
  /// gelap translusen, aksen rose/pink — konsisten dengan panel web admin.
  static void applyHelios() {
    primary = const Color(0xFFF43F5E); // rose
    primaryDark = const Color(0xFF9D174D);
    accent = const Color(0xFFEC4899); // pink
    navy = const Color(0xFF3A2431); // abu keunguan (ikon/snackbar)
    background = const Color(0xFF0A0709); // kanvas gelap
    surface = const Color(0xFF171019); // kartu gelap
    textPrimary = const Color(0xFFFFF7F9); // teks putih kemerahan
    textMuted = const Color(0xFFB7A4AD); // abu pink
    border = const Color(0x17FFFFFF); // putih 9%
    green = const Color(0xFF22C55E);
    greenSoft = const Color(0x3322C55E);
    amber = const Color(0xFFFBBF24);
    amberSoft = const Color(0x33F59E0B);
    red = const Color(0xFFF43F5E);
    redSoft = const Color(0x33F43F5E);
    blueSoft = const Color(0x3360A5FA);
    fieldFill = const Color(0x14FFFFFF); // putih 8%
    chipFill = const Color(0x14FFFFFF);
  }

  /// Terapkan palet Helios untuk aplikasi karyawan: kanvas gelap kebiruan,
  /// kartu gelap translusen, aksen biru — gaya sama dengan panel admin,
  /// hanya warna aksen yang berbeda.
  static void applyHeliosBlue() {
    primary = const Color(0xFF3B82F6); // biru
    primaryDark = const Color(0xFF1D4ED8);
    accent = const Color(0xFF38BDF8); // sky
    navy = const Color(0xFF16233B); // abu kebiruan (ikon/snackbar)
    background = const Color(0xFF060A12); // kanvas gelap kebiruan
    surface = const Color(0xFF0F1626); // kartu gelap
    textPrimary = const Color(0xFFF5F9FF); // teks putih kebiruan
    textMuted = const Color(0xFFA3B2C6); // abu biru
    border = const Color(0x17FFFFFF); // putih 9%
    green = const Color(0xFF22C55E);
    greenSoft = const Color(0x3322C55E);
    amber = const Color(0xFFFBBF24);
    amberSoft = const Color(0x33F59E0B);
    red = const Color(0xFFEF4444);
    redSoft = const Color(0x33EF4444);
    blueSoft = const Color(0x3360A5FA);
    fieldFill = const Color(0x14FFFFFF); // putih 8%
    chipFill = const Color(0x14FFFFFF);
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData build({bool admin = false}) {
    // Kedua aplikasi memakai gaya gelap Helios: admin rose, karyawan biru.
    if (admin) {
      AppColors.applyHelios();
    } else {
      AppColors.applyHeliosBlue();
    }

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.red,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
    );

    final textTheme = base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        color: AppColors.textMuted,
        height: 1.4,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.fieldFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: TextStyle(color: AppColors.textMuted),
        prefixIconColor: AppColors.textMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.red, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(0, 52),
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.chipFill,
        side: BorderSide.none,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
