import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import 'animated_entrance.dart';
import 'neu_components.dart';

/// Lightweight summary chip item shown on the Welcome Splash.
class WelcomeSummaryItem {
  const WelcomeSummaryItem({
    required this.icon,
    required this.label,
    required this.dotColor,
  });

  final IconData icon;
  final String label;
  final Color dotColor;
}

/// Full-screen tactile Neumorphism Welcome Splash (Fresh Canopy + Lime Sprout).
class WelcomeSplashScreen extends StatefulWidget {
  const WelcomeSplashScreen({
    super.key,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onContinue,
    this.mascotAsset = AppAssets.mascotOpening,
    this.summaryItems = const <WelcomeSummaryItem>[],
    this.autoAdvanceDuration = const Duration(milliseconds: 2600),
    this.showGreeting = true,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String mascotAsset;
  final List<WelcomeSummaryItem> summaryItems;
  final Duration autoAdvanceDuration;
  final bool showGreeting;
  final VoidCallback onContinue;

  @override
  State<WelcomeSplashScreen> createState() => _WelcomeSplashScreenState();
}

class _WelcomeSplashScreenState extends State<WelcomeSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final AnimationController _progressController;
  late final List<_ConfettiParticle> _particles;
  bool _hasContinued = false;

  @override
  void initState() {
    super.initState();
    _particles = _generateParticles(34);

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _progressController = AnimationController(
      vsync: this,
      duration: widget.autoAdvanceDuration,
    );
    _progressController.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _triggerContinue();
      }
    });

    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && !_hasContinued) {
        _progressController.forward();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _triggerContinue() {
    if (_hasContinued || !mounted) return;
    _hasContinued = true;
    _progressController.stop();
    widget.onContinue();
  }

  List<_ConfettiParticle> _generateParticles(int count) {
    final math.Random rng = math.Random(42);
    final List<Color> palette = <Color>[
      AppColors.limeSprout,
      const Color(0xFF6FD98B),
      const Color(0xFFFFD15C),
      const Color(0xFFFF7A6B),
      AppColors.textPrimary,
    ];
    return List<_ConfettiParticle>.generate(count, (int i) {
      final double angle =
          (i / count) * 2 * math.pi + (rng.nextDouble() - 0.5) * 0.35;
      final double distance = 110 + rng.nextDouble() * 170;
      final double size = 5 + rng.nextDouble() * 6;
      return _ConfettiParticle(
        angle: angle,
        distance: distance,
        size: size,
        color: palette[i % palette.length],
        isCircle: i.isEven,
        rotationSpeed: (rng.nextDouble() - 0.5) * 5.0,
        driftY: 36 + rng.nextDouble() * 64,
        delay: rng.nextDouble() * 0.16,
      );
    });
  }

  (String, IconData) _timeGreeting() {
    final int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return ('Good Morning', Icons.wb_sunny_rounded);
    }
    if (hour >= 12 && hour < 17) {
      return ('Good Afternoon', Icons.light_mode_rounded);
    }
    if (hour >= 17 && hour < 21) {
      return ('Good Evening', Icons.wb_twilight_rounded);
    }
    return ('Good Night', Icons.nights_stay_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final (String greetingText, IconData greetingIcon) = _timeGreeting();

    return Scaffold(
      body: NeuBackdrop(
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (BuildContext context, _) {
                    return CustomPaint(
                      painter: _ConfettiPainter(
                        particles: _particles,
                        progress: _confettiController.value,
                      ),
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool isShort = constraints.maxHeight < 680;
                  final bool isVeryShort = constraints.maxHeight < 500;
                  final double mascotSize = isVeryShort
                      ? 120
                      : (isShort ? 156 : 210);
                  final double titleSize = isVeryShort ? 26 : (isShort ? 30 : 34);
                  final double sectionGap = isVeryShort ? 12 : (isShort ? 16 : 26);

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      isVeryShort ? 12 : 24,
                      24,
                      isVeryShort ? 16 : 28,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight -
                                (isVeryShort ? 28 : 52))
                            .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              FadeSlideEntrance(
                                delay: const Duration(milliseconds: 80),
                                offsetY: -12,
                                child: NeuPanel(
                                  shadowOffset: 4,
                                  shadowBlur: 10,
                                  useLimeRim: true,
                                  borderRadius: BorderRadius.circular(24),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: AppColors.limeSprout,
                                      ),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          widget.badgeText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.limeSprout,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: sectionGap),
                              Column(
                                children: <Widget>[
                                  FloatingMascot(
                                    floatAmplitude: isVeryShort ? 4.0 : 8.0,
                                    tiltAngle: 0.032,
                                    entranceDelay:
                                        const Duration(milliseconds: 40),
                                    child: Container(
                                      width: mascotSize,
                                      height: mascotSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: <Color>[
                                            NeuStyle.surfaceRaisedTop,
                                            NeuStyle.surface,
                                            NeuStyle.surfaceRaisedBottom,
                                          ],
                                        ),
                                        boxShadow: NeuStyle.raised(
                                          offset: isVeryShort ? 6 : 9,
                                          blur: isVeryShort ? 14 : 20,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(
                                        isVeryShort ? 10 : 16,
                                      ),
                                      child: Image.asset(
                                        widget.mascotAsset,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: sectionGap),
                                  if (widget.showGreeting) ...<Widget>[
                                    FadeSlideEntrance(
                                      delay: const Duration(milliseconds: 160),
                                      offsetY: 14,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Icon(
                                            greetingIcon,
                                            size: 18,
                                            color: AppColors.limeSprout,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            greetingText,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textSecondary,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                  FadeSlideEntrance(
                                    delay: const Duration(milliseconds: 220),
                                    offsetY: 16,
                                    child: Text(
                                      widget.title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: titleSize,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                        height: 1.18,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  FadeSlideEntrance(
                                    delay: const Duration(milliseconds: 280),
                                    offsetY: 14,
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 320),
                                      child: Text(
                                        widget.subtitle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.summaryItems.isNotEmpty) ...<Widget>[
                                    SizedBox(height: isVeryShort ? 12 : 20),
                                    FadeSlideEntrance(
                                      delay: const Duration(milliseconds: 340),
                                      offsetY: 16,
                                      child: NeuInset(
                                        borderRadius: BorderRadius.circular(20),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 12,
                                        ),
                                        child: Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: 16,
                                          runSpacing: 8,
                                          children: widget.summaryItems.map(
                                            (WelcomeSummaryItem item) {
                                              return Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: item.dotColor,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 7),
                                                  Icon(
                                                    item.icon,
                                                    size: 15,
                                                    color: AppColors.textPrimary,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    item.label,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ).toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(height: sectionGap),
                              FadeSlideEntrance(
                                delay: const Duration(milliseconds: 380),
                                offsetY: 12,
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 320),
                                  child: Column(
                                    children: <Widget>[
                                      NeuInset(
                                        height: 8,
                                        borderRadius: BorderRadius.circular(6),
                                        padding: const EdgeInsets.all(1.5),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: AnimatedBuilder(
                                            animation: _progressController,
                                            builder: (BuildContext context, _) {
                                              return Align(
                                                alignment: Alignment.centerLeft,
                                                child: FractionallySizedBox(
                                                  widthFactor:
                                                      _progressController.value
                                                          .clamp(0.0, 1.0),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColors.limeSprout,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      BouncyTapButton(
                                        onPressed: _triggerContinue,
                                        child: Container(
                                          width: double.infinity,
                                          height: 54,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            boxShadow: NeuStyle.limeGlow(
                                              offset: 4,
                                              blur: 14,
                                            ),
                                          ),
                                          child: ElevatedButton(
                                            onPressed: _triggerContinue,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.limeSprout,
                                              foregroundColor:
                                                  AppColors.onPrimary,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(28),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Flexible(
                                                  child: Text(
                                                    widget.buttonLabel,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.color,
    required this.isCircle,
    required this.rotationSpeed,
    required this.driftY,
    required this.delay,
  });

  final double angle;
  final double distance;
  final double size;
  final Color color;
  final bool isCircle;
  final double rotationSpeed;
  final double driftY;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset origin = Offset(size.width / 2, size.height * 0.36);

    for (final _ConfettiParticle p in particles) {
      final double localT =
          ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (localT <= 0.0 || localT >= 1.0) continue;

      final double burst = Curves.easeOutCubic.transform(localT);
      final double fade = localT < 0.65
          ? 1.0
          : (1.0 - ((localT - 0.65) / 0.35)).clamp(0.0, 1.0);

      final double x = origin.dx + math.cos(p.angle) * p.distance * burst;
      final double y = origin.dy +
          math.sin(p.angle) * p.distance * burst +
          p.driftY * localT * localT;

      final Paint paint = Paint()
        ..color = p.color.withValues(alpha: fade * 0.88)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotationSpeed * localT);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        final RRect rrect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * 1.45,
            height: p.size * 0.65,
          ),
          const Radius.circular(2),
        );
        canvas.drawRRect(rrect, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
