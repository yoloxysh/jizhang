import 'package:material_ui/material_ui.dart';

class LedgerColors {
  const LedgerColors._();

  static const paper = Color(0xFFF3EEE4);
  static const card = Color(0xFFFFFBF5);
  static const ink = Color(0xFF1E1A15);
  static const muted = Color(0xFF6E665C);
  static const line = Color(0xFFE4DCCB);
  static const green = Color(0xFF146B52);
  static const greenDark = Color(0xFF0C3D30);
  static const danger = Color(0xFFA33B32);
}

ThemeData buildLedgerTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: LedgerColors.green,
        brightness: Brightness.light,
      ).copyWith(
        primary: LedgerColors.green,
        onPrimary: Colors.white,
        surface: LedgerColors.card,
        onSurface: LedgerColors.ink,
        error: LedgerColors.danger,
        onError: Colors.white,
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: LedgerColors.paper,
    dividerColor: LedgerColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: LedgerColors.paper,
      foregroundColor: LedgerColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: LedgerColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LedgerColors.card,
      indicatorColor: LedgerColors.green.withValues(alpha: 0.16),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: LedgerColors.green,
        foregroundColor: Colors.white,
        disabledBackgroundColor: LedgerColors.line,
        disabledForegroundColor: LedgerColors.muted,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: LedgerColors.ink,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: LedgerColors.ink, fontSize: 15, height: 1.3),
    ),
  );
}
