import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Material theme configuration for Taski (Neumorphism • Fresh Canopy + Lime Sprout).
abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.limeSprout,
      brightness: Brightness.dark,
      primary: AppColors.limeSprout,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.freshCanopy,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.freshCanopy,
      fontFamily: 'Inter',
    );
  }
}
