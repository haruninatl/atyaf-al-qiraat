import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AtyafTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AtyafColors.accentPrimary,
      brightness: Brightness.light,
      surface: AtyafColors.backgroundElevated,
    ).copyWith(
      primary: AtyafColors.accentPrimary,
      onPrimary: Colors.white,
      secondary: AtyafColors.meaningPrimary,
      onSecondary: Colors.white,
      surface: AtyafColors.backgroundElevated,
      onSurface: AtyafColors.textPrimary,
      error: AtyafColors.error,
      outline: AtyafColors.dividerStrong,
      outlineVariant: AtyafColors.dividerSubtle,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AtyafColors.backgroundPrimary,
      visualDensity: VisualDensity.standard,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AtyafColors.textPrimary,
        displayColor: AtyafColors.textPrimary,
      ).copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.25),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
        titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.65, color: AtyafColors.textSecondary),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.55, color: AtyafColors.textSecondary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AtyafColors.backgroundPrimary,
        foregroundColor: AtyafColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AtyafColors.accentPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AtyafColors.accentPrimary,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AtyafColors.dividerStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AtyafColors.backgroundElevated,
        hintStyle: const TextStyle(color: AtyafColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AtyafColors.dividerSubtle)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AtyafColors.dividerSubtle)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AtyafColors.focusRing, width: 1.5)),
      ),
      dividerTheme: const DividerThemeData(color: AtyafColors.dividerSubtle, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: AtyafColors.backgroundElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: AtyafColors.dividerSubtle)),
      ),
    );
  }
}
