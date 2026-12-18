import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import 'animated_entrance.dart';

/// Shows a rich, animated centered banner modal that unfurls smoothly
/// in the middle of the screen instead of a plain bottom SnackBar.
Future<void> showTaskiWelcomeBanner(
  BuildContext context, {
  required String badgeText,
  required String title,
  required String subtitle,
  String buttonLabel = 'Continue',
  String mascotAsset = AppAssets.mascotOpening,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss welcome banner',
    barrierColor: const Color(0x73140F26),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (BuildContext dialogContext, _, _) {
      return Center(
        child: _WelcomeBannerCard(
          badgeText: badgeText,
          title: title,
          subtitle: subtitle,
          buttonLabel: buttonLabel,
          mascotAsset: mascotAsset,
          onContinue: () => Navigator.of(dialogContext).pop(),
        ),
      );
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final CurvedAnimation openCurve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      final CurvedAnimation fadeCurve = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      );

      // Unfurls like a real banner opening vertically & scaling smoothly from center.
      return FadeTransition(
        opacity: fadeCurve,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(
            0.86 + 0.14 * openCurve.value,
            0.35 + 0.65 * openCurve.value,
            1.0,
          ),
          child: child,
        ),
      );
    },
  );
}

class _WelcomeBannerCard extends StatefulWidget {
  const _WelcomeBannerCard({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.mascotAsset,
    required this.onContinue,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String mascotAsset;
  final VoidCallback onContinue;

  @override
  State<_WelcomeBannerCard> createState() => _WelcomeBannerCardState();
}

class _WelcomeBannerCardState extends State<_WelcomeBannerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 344),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: <Widget>[
              // Main elevated banner card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 56),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 36,
                      offset: const Offset(0, 18),
                    ),
                    const BoxShadow(
                      color: Color(0x26140F26),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Decorative purple gradient banner header with animated sparkles
                    SizedBox(
                      height: 84,
                      width: double.infinity,
                      child: AnimatedBuilder(
                        animation: _shimmerController,
                        builder: (BuildContext context, _) {
                          final double pulse = Curves.easeInOutSine.transform(
                            _shimmerController.value,
                          );
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: <Color>[
                                  Color(0xFF7B5CFA),
                                  AppColors.primary,
                                  Color(0xFF5637D9),
                                ],
                              ),
                            ),
                            child: Stack(
                              children: <Widget>[
                                Positioned(
                                  left: -24,
                                  top: -28,
                                  child: Container(
                                    width: 96,
                                    height: 96,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.surface
                                          .withValues(alpha: 0.12),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: -18,
                                  bottom: -32,
                                  child: Container(
                                    width: 110,
                                    height: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.surface
                                          .withValues(alpha: 0.1),
                                    ),
                                  ),
                                ),
                                _BannerStar(
                                  left: 28,
                                  top: 22,
                                  size: 16,
                                  phase: pulse,
                                ),
                                _BannerStar(
                                  right: 32,
                                  top: 18,
                                  size: 14,
                                  phase: 1.0 - pulse,
                                ),
                                _BannerStar(
                                  right: 60,
                                  bottom: 14,
                                  size: 10,
                                  phase: (pulse + 0.5) % 1.0,
                                ),
                                _BannerStar(
                                  left: 56,
                                  bottom: 16,
                                  size: 10,
                                  phase: (1.0 - pulse + 0.35) % 1.0,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    // Body content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FadeSlideEntrance(
                            delay: const Duration(milliseconds: 110),
                            offsetY: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1EDFF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.badgeText,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          FadeSlideEntrance(
                            delay: const Duration(milliseconds: 170),
                            offsetY: 12,
                            child: Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeSlideEntrance(
                            delay: const Duration(milliseconds: 220),
                            offsetY: 12,
                            child: Text(
                              widget.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF746E82),
                                height: 1.45,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          FadeSlideEntrance(
                            delay: const Duration(milliseconds: 270),
                            offsetY: 12,
                            child: BouncyTapButton(
                              onPressed: widget.onContinue,
                              child: SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: widget.onContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.surface,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        widget.buttonLabel,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Floating Taski mascot popping out above the purple ribbon header
              Positioned(
                top: 0,
                child: FloatingMascot(
                  floatAmplitude: 4.5,
                  tiltAngle: 0.03,
                  entranceDelay: const Duration(milliseconds: 90),
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      border: Border.all(
                        color: AppColors.surface,
                        width: 4,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.28),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      widget.mascotAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerStar extends StatelessWidget {
  const _BannerStar({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.phase,
  });

  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double size;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final double scale = 0.72 + phase * 0.4;
    final double angle = phase * math.pi * 0.25;
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.rotate(
        angle: angle,
        child: Transform.scale(
          scale: scale,
          child: Icon(
            Icons.auto_awesome_rounded,
            size: size,
            color: const Color(0xFFFFD86B).withValues(alpha: 0.65 + phase * 0.35),
          ),
        ),
      ),
    );
  }
}
