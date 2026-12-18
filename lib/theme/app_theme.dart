import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF7F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFECEEF4);

  static const Color primary = Color(0xFF6338F5);
  static const Color primaryDark = Color(0xFF5228E0);
  static const Color primarySoft = Color(0xFFEDE8FE);

  static const Color textPrimary = Color(0xFF181A20);
  static const Color textSecondary = Color(0xFF7D8392);
  static const Color textMuted = Color(0xFFB4B9C6);

  static const Color highPriority = Color(0xFFFF6347);
  static const Color highPrioritySoft = Color(0xFFFFEAE6);

  static const Color mediumPriority = Color(0xFFFFC837);
  static const Color mediumPrioritySoft = Color(0xFFFFF5D6);

  static const Color lowPriority = Color(0xFF4EC264);
  static const Color lowPrioritySoft = Color(0xFFE5F8E8);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surface: AppColors.surface,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
