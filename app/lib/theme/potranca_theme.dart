import 'package:flutter/material.dart';

/// Paño verde de mesa. Los tokens salen de `_config/ui.md`.
abstract final class P {
  static const pano = Color(0xFF0E3B2E);
  static const panoClaro = Color(0xFF14513D);
  static const panoBorde = Color(0xFF1C6B4F);
  static const marfil = Color(0xFFF3EAD8);
  static const marfilTenue = Color(0xFFA8B8AC);
  static const dorado = Color(0xFFD9A741);
  static const rojo = Color(0xFFB4472F);
}

/// Los números nunca bailan: un total que salta al pasar de 990 a 1.000 se ve mal
/// en una planilla.
const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

TextStyle cifra({
  double size = 32,
  FontWeight weight = FontWeight.w700,
  Color color = P.marfil,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.05,
  fontFeatures: const [FontFeature.tabularFigures()],
);

TextStyle get label => const TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.2,
  color: P.marfilTenue,
);

ThemeData potrancaTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: P.pano,
    colorScheme: const ColorScheme.dark(
      primary: P.dorado,
      onPrimary: Color(0xFF231A05),
      secondary: P.panoBorde,
      surface: P.panoClaro,
      onSurface: P.marfil,
      error: P.rojo,
      onError: P.marfil,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: P.marfil,
      displayColor: P.marfil,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: P.pano,
      foregroundColor: P.marfil,
      elevation: 0,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(color: P.panoBorde, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: P.dorado,
        foregroundColor: const Color(0xFF231A05),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size.fromHeight(56),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: P.marfil),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: P.marfil,
        side: const BorderSide(color: P.panoBorde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size.fromHeight(52),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: P.pano,
      selectedColor: P.dorado,
      checkmarkColor: const Color(0xFF231A05),
      side: const BorderSide(color: P.panoBorde),
      labelStyle: const TextStyle(
        color: P.marfil,
        fontWeight: FontWeight.w600,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
      secondaryLabelStyle: const TextStyle(
        color: Color(0xFF231A05),
        fontWeight: FontWeight.w700,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? P.dorado : P.marfilTenue,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? P.dorado.withValues(alpha: 0.35)
            : P.panoClaro,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(P.panoBorde),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: P.panoClaro,
      hintStyle: const TextStyle(color: P.marfilTenue),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: P.panoBorde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: P.panoBorde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: P.dorado, width: 2),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: P.pano,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: P.panoClaro,
      contentTextStyle: TextStyle(color: P.marfil),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
