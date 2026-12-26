import 'package:material_ui/material_ui.dart';

/// Immutable color & Neumorphism token bundle generated from a two-color pair.
class AppPalette {
  const AppPalette._({
    required this.id,
    required this.name,
    required this.surfaceLabel,
    required this.accentLabel,
    required this.surface,
    required this.accent,
    required this.isDark,
    required this.surfaceRaisedTop,
    required this.surfaceRaisedBottom,
    required this.insetTop,
    required this.insetMid,
    required this.insetBottom,
    required this.shadowLight,
    required this.shadowDark,
    required this.accentLight,
    required this.accentDark,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
    required this.dragHandle,
    required this.barrierColor,
    required this.surfaceHex,
    required this.accentHex,
  });

  factory AppPalette.fromPair({
    required String id,
    required String name,
    required String surfaceLabel,
    required String accentLabel,
    required Color surface,
    required Color accent,
    required String surfaceHex,
    required String accentHex,
    bool? forceDark,
  }) {
    final bool isDark =
        forceDark ?? ThemeData.estimateBrightnessForColor(surface) == Brightness.dark;

    if (isDark) {
      final Color surfaceRaisedTop = Color.lerp(surface, Colors.white, 0.065)!;
      final Color surfaceRaisedBottom = Color.lerp(surface, Colors.black, 0.14)!;
      final Color insetTop = Color.lerp(surface, Colors.black, 0.34)!;
      final Color insetMid = Color.lerp(surface, Colors.black, 0.18)!;
      final Color insetBottom = Color.lerp(surface, Colors.white, 0.03)!;
      final Color shadowLight = Color.lerp(surface, Colors.white, 0.14)!;
      final Color shadowDark = Color.lerp(surface, Colors.black, 0.56)!;
      final Color textPrimary = Color.lerp(Colors.white, accent, 0.10)!;
      final Color textSecondary = Color.lerp(surface, Colors.white, 0.62)!;
      final Color textMuted = Color.lerp(surface, Colors.white, 0.38)!;
      final Color divider = Color.lerp(surface, Colors.white, 0.11)!;
      final Color dragHandle = accent.withValues(alpha: 0.38);
      final Color barrierColor = Color.lerp(surface, Colors.black, 0.62)!
          .withValues(alpha: 0.68);
      final Color onAccent =
          ThemeData.estimateBrightnessForColor(accent) == Brightness.light
              ? const Color(0xFF141814)
              : const Color(0xFFFAFCF7);
      final Color accentLight = Color.lerp(accent, Colors.white, 0.20)!;
      final Color accentDark = Color.lerp(accent, Colors.black, 0.14)!;

      return AppPalette._(
        id: id,
        name: name,
        surfaceLabel: surfaceLabel,
        accentLabel: accentLabel,
        surface: surface,
        accent: accent,
        isDark: true,
        surfaceRaisedTop: surfaceRaisedTop,
        surfaceRaisedBottom: surfaceRaisedBottom,
        insetTop: insetTop,
        insetMid: insetMid,
        insetBottom: insetBottom,
        shadowLight: shadowLight,
        shadowDark: shadowDark,
        accentLight: accentLight,
        accentDark: accentDark,
        onAccent: onAccent,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        textMuted: textMuted,
        divider: divider,
        dragHandle: dragHandle,
        barrierColor: barrierColor,
        surfaceHex: surfaceHex,
        accentHex: accentHex,
      );
    } else {
      // Soft light-mode Neumorphism: crisp white highlight + subtle tinted drop shadow.
      final Color surfaceRaisedTop = Color.lerp(surface, Colors.white, 0.65)!;
      final Color surfaceRaisedBottom = Color.lerp(surface, Colors.black, 0.04)!;
      final Color insetTop = Color.lerp(surface, Colors.black, 0.10)!;
      final Color insetMid = Color.lerp(surface, Colors.black, 0.05)!;
      final Color insetBottom = Color.lerp(surface, Colors.white, 0.72)!;
      final Color shadowLight = Colors.white;
      final Color shadowDark = Color.lerp(surface, Colors.black, 0.19)!;
      final Color textPrimary = Color.lerp(const Color(0xFF141619), accent, 0.18)!;
      final Color textSecondary =
          Color.lerp(const Color(0xFF555B62), accent, 0.12)!;
      final Color textMuted = Color.lerp(const Color(0xFF8A8F96), accent, 0.08)!;
      final Color divider = Color.lerp(surface, Colors.black, 0.11)!;
      final Color dragHandle = accent.withValues(alpha: 0.34);
      final Color barrierColor = Colors.black.withValues(alpha: 0.42);
      final Color onAccent =
          ThemeData.estimateBrightnessForColor(accent) == Brightness.light
              ? const Color(0xFF181818)
              : Colors.white;
      final Color accentLight = Color.lerp(accent, Colors.white, 0.16)!;
      final Color accentDark = Color.lerp(accent, Colors.black, 0.14)!;

      return AppPalette._(
        id: id,
        name: name,
        surfaceLabel: surfaceLabel,
        accentLabel: accentLabel,
        surface: surface,
        accent: accent,
        isDark: false,
        surfaceRaisedTop: surfaceRaisedTop,
        surfaceRaisedBottom: surfaceRaisedBottom,
        insetTop: insetTop,
        insetMid: insetMid,
        insetBottom: insetBottom,
        shadowLight: shadowLight,
        shadowDark: shadowDark,
        accentLight: accentLight,
        accentDark: accentDark,
        onAccent: onAccent,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        textMuted: textMuted,
        divider: divider,
        dragHandle: dragHandle,
        barrierColor: barrierColor,
        surfaceHex: surfaceHex,
        accentHex: accentHex,
      );
    }
  }

  final String id;
  final String name;
  final String surfaceLabel;
  final String accentLabel;
  final Color surface;
  final Color accent;
  final bool isDark;
  final Color surfaceRaisedTop;
  final Color surfaceRaisedBottom;
  final Color insetTop;
  final Color insetMid;
  final Color insetBottom;
  final Color shadowLight;
  final Color shadowDark;
  final Color accentLight;
  final Color accentDark;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color divider;
  final Color dragHandle;
  final Color barrierColor;
  final String surfaceHex;
  final String accentHex;

  // Curated default + 9 user-selected palettes.
  static final AppPalette freshCanopy = AppPalette.fromPair(
    id: 'fresh_canopy',
    name: 'Fresh Canopy',
    surfaceLabel: 'Fresh Canopy',
    accentLabel: 'Lime Sprout',
    surface: const Color(0xFF2D3E2C),
    accent: const Color(0xFFE4FD97),
    surfaceHex: '#2D3E2C',
    accentHex: '#E4FD97',
    forceDark: true,
  );

  static final AppPalette tiffany = AppPalette.fromPair(
    id: 'tiffany',
    name: 'Tiffany',
    surfaceLabel: 'Dark Gray',
    accentLabel: 'Tiffany',
    surface: const Color(0xFF171717),
    accent: const Color(0xFF21F1A8),
    surfaceHex: '#171717',
    accentHex: '#21F1A8',
    forceDark: true,
  );

  static final AppPalette truePink = AppPalette.fromPair(
    id: 'true_pink',
    name: 'True Pink',
    surfaceLabel: 'Chill White',
    accentLabel: 'True Pink',
    surface: const Color(0xFFFFF9FA),
    accent: const Color(0xFFFD1843),
    surfaceHex: '#FFF9FA',
    accentHex: '#FD1843',
    forceDark: false,
  );

  static final AppPalette mantis = AppPalette.fromPair(
    id: 'mantis',
    name: 'Mantis',
    surfaceLabel: 'Milky',
    accentLabel: 'Mantis',
    surface: const Color(0xFF141414),
    accent: const Color(0xFF2BEE34),
    surfaceHex: '#141414',
    accentHex: '#2BEE34',
    forceDark: true,
  );

  static final AppPalette turmeric = AppPalette.fromPair(
    id: 'turmeric',
    name: 'Turmeric',
    surfaceLabel: 'Malt',
    accentLabel: 'Turmeric',
    surface: const Color(0xFF2A2312),
    accent: const Color(0xFFFFBE0C),
    surfaceHex: '#2A2312',
    accentHex: '#FFBE0C',
    forceDark: true,
  );

  static final AppPalette cyprus = AppPalette.fromPair(
    id: 'cyprus',
    name: 'Cyprus',
    surfaceLabel: 'Sand',
    accentLabel: 'Cyprus',
    surface: const Color(0xFFF0EDE4),
    accent: const Color(0xFF004741),
    surfaceHex: '#F0EDE4',
    accentHex: '#004741',
    forceDark: false,
  );

  static final AppPalette cyberLine = AppPalette.fromPair(
    id: 'cyber_line',
    name: 'Cyber Line',
    surfaceLabel: 'Charcoal Violet',
    accentLabel: 'Cyber Line',
    surface: const Color(0xFF3C1A47),
    accent: const Color(0xFFB6FF00),
    surfaceHex: '#3C1A47',
    accentHex: '#B6FF00',
    forceDark: true,
  );

  static final AppPalette wineRed = AppPalette.fromPair(
    id: 'wine_red',
    name: 'Wine Red',
    surfaceLabel: 'Cream',
    accentLabel: 'Wine Red',
    surface: const Color(0xFFF5EBD0),
    accent: const Color(0xFF7F011F),
    surfaceHex: '#F5EBD0',
    accentHex: '#7F011F',
    forceDark: false,
  );

  static final AppPalette forest = AppPalette.fromPair(
    id: 'forest',
    name: 'Forest',
    surfaceLabel: 'Forest',
    accentLabel: 'Leaf',
    surface: const Color(0xFF064734),
    accent: const Color(0xFFE0FFC3),
    surfaceHex: '#064734',
    accentHex: '#E0FFC3',
    forceDark: true,
  );

  static final AppPalette orange = AppPalette.fromPair(
    id: 'orange',
    name: 'Orange',
    surfaceLabel: 'Milk',
    accentLabel: 'Orange',
    surface: const Color(0xFFFDFDF1),
    accent: const Color(0xFFEC5E27),
    surfaceHex: '#FDFDF1',
    accentHex: '#EC5E27',
    forceDark: false,
  );

  static final List<AppPalette> presets = <AppPalette>[
    freshCanopy,
    tiffany,
    truePink,
    mantis,
    turmeric,
    cyprus,
    cyberLine,
    wineRed,
    forest,
    orange,
  ];
}

/// Global live theme controller driving instant color changes across all screens.
class ThemeController extends ValueNotifier<AppPalette> {
  ThemeController._() : super(AppPalette.freshCanopy);

  static final ThemeController instance = ThemeController._();

  static AppPalette get current => instance.value;

  static void select(AppPalette palette) {
    if (instance.value.id == palette.id) return;
    instance.value = palette;
  }

  static void reset() {
    select(AppPalette.freshCanopy);
  }
}
