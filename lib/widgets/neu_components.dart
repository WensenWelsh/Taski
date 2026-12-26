import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';

/// Shared dynamic Neumorphism primitives synced with [ThemeController.current].
abstract final class NeuStyle {
  static AppPalette get _p => ThemeController.current;

  static Color get surface => _p.surface;
  static Color get surfaceRaisedTop => _p.surfaceRaisedTop;
  static Color get surfaceRaisedBottom => _p.surfaceRaisedBottom;
  static Color get insetBg => _p.insetMid;
  static Color get shadowLight => _p.shadowLight;
  static Color get shadowDark => _p.shadowDark;
  static Color get lime => _p.accent;
  static Color get accentLight => _p.accentLight;
  static Color get accentDark => _p.accentDark;

  static List<BoxShadow> raised({
    double offset = 6,
    double blur = 14,
  }) {
    final AppPalette p = _p;
    return <BoxShadow>[
      BoxShadow(
        color: p.shadowLight.withValues(alpha: p.isDark ? 0.90 : 0.95),
        offset: Offset(-offset, -offset),
        blurRadius: blur,
      ),
      BoxShadow(
        color: p.shadowDark.withValues(alpha: p.isDark ? 0.92 : 0.85),
        offset: Offset(offset, offset),
        blurRadius: blur,
      ),
    ];
  }

  static List<BoxShadow> softRaised({
    double offset = 4,
    double blur = 10,
  }) {
    final AppPalette p = _p;
    return <BoxShadow>[
      BoxShadow(
        color: p.shadowLight.withValues(alpha: p.isDark ? 0.78 : 0.90),
        offset: Offset(-offset, -offset),
        blurRadius: blur,
      ),
      BoxShadow(
        color: p.shadowDark.withValues(alpha: p.isDark ? 0.85 : 0.75),
        offset: Offset(offset, offset),
        blurRadius: blur,
      ),
    ];
  }

  static List<BoxShadow> limeGlow({
    double offset = 4,
    double blur = 14,
  }) {
    final AppPalette p = _p;
    return <BoxShadow>[
      BoxShadow(
        color: p.shadowLight.withValues(alpha: p.isDark ? 0.55 : 0.80),
        offset: Offset(-offset, -offset),
        blurRadius: blur * 0.7,
      ),
      BoxShadow(
        color: p.shadowDark.withValues(alpha: p.isDark ? 0.88 : 0.70),
        offset: Offset(offset, offset),
        blurRadius: blur,
      ),
      BoxShadow(
        color: p.accent.withValues(alpha: p.isDark ? 0.24 : 0.20),
        blurRadius: 16,
        offset: const Offset(0, 2),
      ),
    ];
  }
}

/// Matte, continuous backdrop synced to the active [AppPalette].
class NeuBackdrop extends StatelessWidget {
  const NeuBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      color: NeuStyle.surface,
      child: child,
    );
  }
}

/// Sculpted raised Neumorphic card extruded softly from the active surface.
class NeuPanel extends StatelessWidget {
  const NeuPanel({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.shadowOffset = 6,
    this.shadowBlur = 14,
    this.useLimeRim = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius borderRadius;
  final double shadowOffset;
  final double shadowBlur;
  final bool useLimeRim;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette p = ThemeController.current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            p.surfaceRaisedTop,
            p.surface,
            p.surfaceRaisedBottom,
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ),
        border: Border.all(
          color: useLimeRim
              ? p.accent.withValues(alpha: p.isDark ? 0.50 : 0.65)
              : p.shadowLight.withValues(alpha: p.isDark ? 0.24 : 0.55),
          width: useLimeRim ? 1.3 : 0.8,
        ),
        boxShadow: NeuStyle.raised(
          offset: shadowOffset,
          blur: shadowBlur,
        ),
      ),
      child: child,
    );
  }
}

/// Recessed (debossed/carved) Neumorphic surface for inputs, tracks & trays.
class NeuInset extends StatelessWidget {
  const NeuInset({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.height,
    this.width,
    this.isFocused = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius borderRadius;
  final double? height;
  final double? width;
  final bool isFocused;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette p = ThemeController.current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            p.insetTop,
            p.insetMid,
            p.insetBottom,
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: isFocused
              ? p.accent.withValues(alpha: 0.78)
              : p.shadowDark.withValues(alpha: p.isDark ? 0.65 : 0.35),
          width: isFocused ? 1.4 : 1.0,
        ),
        boxShadow: isFocused
            ? <BoxShadow>[
                BoxShadow(
                  color: p.accent.withValues(alpha: 0.16),
                  blurRadius: 12,
                ),
              ]
            : <BoxShadow>[
                BoxShadow(
                  color: p.shadowLight.withValues(alpha: p.isDark ? 0.33 : 0.75),
                  offset: const Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
      ),
      child: child,
    );
  }
}

/// Sculpted circular raised/pressed Neumorphic icon button.
class NeuCircleButton extends StatelessWidget {
  const NeuCircleButton({
    super.key,
    required this.child,
    this.size = 44,
    this.isActive = false,
  });

  final Widget child;
  final double size;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette p = ThemeController.current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? p.accent : p.surface,
        gradient: isActive
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  p.accentLight,
                  p.accent,
                  p.accentDark,
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  p.surfaceRaisedTop,
                  p.surfaceRaisedBottom,
                ],
              ),
        boxShadow: isActive
            ? NeuStyle.limeGlow(offset: 3, blur: 10)
            : NeuStyle.softRaised(offset: 4, blur: 9),
      ),
      child: child,
    );
  }
}
