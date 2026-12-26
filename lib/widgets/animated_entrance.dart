import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';

/// Smooth cross-fade + vertical glide page transition between screens.
class TaskiPageRoute<T> extends PageRouteBuilder<T> {
  TaskiPageRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 340),
          pageBuilder: (BuildContext context, _, _) => builder(context),
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final Animation<Offset> slide = Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(position: slide, child: child),
            );
          },
        );
}

/// Staggered fade + subtle slide-up entrance animation (auth screens).
class FadeSlideEntrance extends StatefulWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 22,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final Curve curve;

  @override
  State<FadeSlideEntrance> createState() => _FadeSlideEntranceState();
}

class _FadeSlideEntranceState extends State<FadeSlideEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translateY;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _translateY = Tween<double>(begin: widget.offsetY, end: 0).animate(curved);

    if (widget.delay == Duration.zero) {
      _started = true;
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted && !_started) {
          _started = true;
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _translateY.value),
            child: child,
          ),
        );
      },
    );
  }
}

/// Smooth pop-in entrance followed by gentle floating & subtle tilt for mascots.
class FloatingMascot extends StatefulWidget {
  const FloatingMascot({
    super.key,
    required this.child,
    this.floatAmplitude = 6.0,
    this.tiltAngle = 0.022,
    this.floatDuration = const Duration(milliseconds: 2800),
    this.entranceDelay = const Duration(milliseconds: 80),
  });

  final Widget child;
  final double floatAmplitude;
  final double tiltAngle;
  final Duration floatDuration;
  final Duration entranceDelay;

  @override
  State<FloatingMascot> createState() => _FloatingMascotState();
}

class _FloatingMascotState extends State<FloatingMascot>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _floatController;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  late final Animation<double> _dropY;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
    final CurvedAnimation bounceCurve = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutBack,
    );
    _scale = Tween<double>(begin: 0.78, end: 1.0).animate(bounceCurve);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _dropY = Tween<double>(begin: 24.0, end: 0.0).animate(bounceCurve);

    _floatController = AnimationController(
      vsync: this,
      duration: widget.floatDuration,
    )..repeat();

    Future<void>.delayed(widget.entranceDelay, () {
      if (mounted) {
        _entranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _entranceController,
        _floatController,
      ]),
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double phase = _floatController.value * 2 * math.pi;
        final double dy =
            _dropY.value + math.sin(phase) * widget.floatAmplitude;
        final double angle = math.sin(phase) * widget.tiltAngle;

        return Opacity(
          opacity: _opacity.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: angle,
              child: Transform.scale(scale: _scale.value, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// Tactile bouncy press animation for primary pill CTA buttons.
class BouncyTapButton extends StatefulWidget {
  const BouncyTapButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.pressedScale = 0.96,
  });

  final VoidCallback onPressed;
  final Widget child;
  final double pressedScale;

  @override
  State<BouncyTapButton> createState() => _BouncyTapButtonState();
}

class _BouncyTapButtonState extends State<BouncyTapButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Subtle horizontal shake wrapper triggered when form validation fails.
class ShakeOnTrigger extends StatefulWidget {
  const ShakeOnTrigger({
    super.key,
    required this.shakeTick,
    required this.child,
  });

  final int shakeTick;
  final Widget child;

  @override
  State<ShakeOnTrigger> createState() => _ShakeOnTriggerState();
}

class _ShakeOnTriggerState extends State<ShakeOnTrigger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didUpdateWidget(covariant ShakeOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTick != oldWidget.shakeTick && widget.shakeTick > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double progress = _controller.value;
        final double decay = 1.0 - progress;
        final double dx = math.sin(progress * math.pi * 6) * 8.0 * decay;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

/// Staggered fade + slide-in + optional subtle scale entrance used by Main / Statistics / Schedule / Account screens.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 460),
    this.offset = const Offset(0, 16),
    this.beginScale = 0.97,
    this.curve = Curves.easeOutQuart,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double beginScale;
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
      ),
    );
    _slide = Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(
      curved,
    );
    _scale = Tween<double>(begin: widget.beginScale, end: 1.0).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Tactile press scale animation with springy release for cards & buttons.
class BounceTap extends StatefulWidget {
  const BounceTap({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleDown = 0.965,
  });

  final Widget child;
  final VoidCallback onTap;
  final double scaleDown;

  @override
  State<BounceTap> createState() => _BounceTapState();
}

class _BounceTapState extends State<BounceTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: Duration(milliseconds: _pressed ? 110 : 220),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Smooth animated integer counter for metrics and stats cards.
class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 650),
    this.textAlign,
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double animatedValue, _) {
        return Text(
          '$prefix${animatedValue.round()}$suffix',
          textAlign: textAlign,
          style: style,
        );
      },
    );
  }
}

/// Sculpted Neumorphic hero card with subtle Lime Sprout ambient glow
/// (used in Statistics & Account screens).
class AmbientPurpleCard extends StatefulWidget {
  const AmbientPurpleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  State<AmbientPurpleCard> createState() => _AmbientPurpleCardState();
}

class _AmbientPurpleCardState extends State<AmbientPurpleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final AppPalette p = ThemeController.current;
    final BorderRadius radius = BorderRadius.circular(widget.borderRadius);
    return AnimatedBuilder(
      animation: _glowController,
      child: Padding(padding: widget.padding, child: widget.child),
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeInOutSine.transform(_glowController.value);
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                p.surfaceRaisedTop,
                p.surface,
                p.surfaceRaisedBottom,
              ],
            ),
            border: Border.all(
              color: p.accent.withValues(alpha: (p.isDark ? 0.24 : 0.34) + t * 0.14),
              width: 1.1,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: p.shadowLight.withValues(alpha: p.isDark ? 0.86 : 0.95),
                offset: const Offset(-6, -6),
                blurRadius: 15,
              ),
              BoxShadow(
                color: p.shadowDark.withValues(alpha: p.isDark ? 0.92 : 0.82),
                offset: const Offset(7, 7),
                blurRadius: 16,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: <Widget>[
                Positioned(
                  right: -28 + t * 14,
                  top: -32 + t * 8,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.accent.withValues(
                        alpha: (p.isDark ? 0.08 : 0.10) + t * 0.05,
                      ),
                    ),
                  ),
                ),
                ?child,
              ],
            ),
          ),
        );
      },
    );
  }
}
