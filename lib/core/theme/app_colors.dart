import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Dynamic Neumorphism color tokens synced with [ThemeController.current].
abstract final class AppColors {
  static AppPalette get _p => ThemeController.current;

  // Core palette
  static Color get limeSprout => _p.accent;
  static Color get limeSproutDeep => _p.accentDark;
  static Color get freshCanopy => _p.surface;
  static Color get canopyDeep => _p.surface;
  static Color get canopyLight => _p.shadowLight;
  static Color get canopyDark => _p.shadowDark;
  static Color get canopyInset => _p.insetMid;

  // Dual Neumorphic shadows
  static Color get neuShadowLight => _p.shadowLight;
  static Color get neuShadowDark => _p.shadowDark;

  // Semantic aliases
  static Color get primary => _p.accent;
  static Color get onPrimary => _p.onAccent;
  static Color get background => _p.surface;
  static Color get surface => _p.surface;
  static Color get inputFill => _p.insetMid;
  static Color get dragHandle => _p.dragHandle;

  // Text
  static const Color black = Color(0xFF141F13);
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textMuted => _p.textMuted;
  static const Color error = Color(0xFFFF7A6B);

  // Priority accents (consistent semantic coding across themes)
  static const Color highPriority = Color(0xFFFF7A6B);
  static const Color mediumPriority = Color(0xFFFFD15C);
  static const Color lowPriority = Color(0xFF6FD98B);
}
