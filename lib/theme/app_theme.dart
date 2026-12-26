import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';

/// Dynamic Neumorphism color tokens synced with [ThemeController.current].
class AppColors {
  AppColors._();

  static AppPalette get _p => ThemeController.current;

  static Color get limeSprout => _p.accent;
  static Color get limeSproutSoft => _p.divider;
  static Color get freshCanopy => _p.surface;
  static Color get canopyDeep => _p.surface;
  static Color get canopyInset => _p.insetMid;

  // Dual Neumorphic shadow colors
  static Color get neuLight => _p.shadowLight;
  static Color get neuDark => _p.shadowDark;

  static Color get background => _p.surface;
  static Color get surface => _p.surface;
  static Color get surfaceStrong => _p.surfaceRaisedTop;
  static Color get border => _p.divider;
  static Color get divider => _p.divider;

  static Color get primary => _p.accent;
  static Color get primaryDark => _p.accentDark;
  static Color get primarySoft => _p.divider;
  static Color get onPrimary => _p.onAccent;

  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textMuted => _p.textMuted;
  static const Color cardDarkText = Color(0xFF1B271A);

  static const Color highPriority = Color(0xFFFF7A6B);
  static const Color highPrioritySoft = Color(0xFF3F3831);

  static const Color mediumPriority = Color(0xFFFFD15C);
  static const Color mediumPrioritySoft = Color(0xFF3F402E);

  static const Color lowPriority = Color(0xFF6FD98B);
  static const Color lowPrioritySoft = Color(0xFF2C4430);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => buildTheme(ThemeController.current);

  static ThemeData buildTheme(AppPalette p) {
    final Brightness brightness = p.isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
        primary: p.accent,
        onPrimary: p.onAccent,
        surface: p.surface,
        onSurface: p.textPrimary,
        error: AppColors.highPriority,
      ),
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: p.textPrimary,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: p.insetMid,
        headerForegroundColor: p.accent,
        dayForegroundColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? p.onAccent
              : p.textPrimary,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) =>
              states.contains(WidgetState.selected) ? p.accent : null,
        ),
        todayForegroundColor: WidgetStatePropertyAll<Color>(p.accent),
        todayBorder: BorderSide(color: p.accent),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: p.surface,
        dialBackgroundColor: p.insetMid,
        dialHandColor: p.accent,
        hourMinuteColor: p.insetMid,
        hourMinuteTextColor: p.accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.isDark ? p.surfaceRaisedTop : p.accent,
        contentTextStyle: TextStyle(
          color: p.isDark ? p.textPrimary : p.onAccent,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
