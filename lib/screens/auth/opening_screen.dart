import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/sheet_drag_handle.dart';
import 'login_screen.dart';

/// Opening / Splash screen matching Figma node 69:107 with smooth animations
/// and an interactive pull-up bottom sheet.
class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  static const String routeName = '/opening';

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  double _dragPull = 0;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  void _openLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      TaskiPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final double delta = -details.delta.dy;
    setState(() {
      _dragPull = (_dragPull + delta).clamp(0.0, 120.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    if (_dragPull > 52 || velocity < -240) {
      _openLogin();
    } else {
      setState(() => _dragPull = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _openLogin,
        onVerticalDragUpdate: _handleDragUpdate,
        onVerticalDragEnd: _handleDragEnd,
        child: Stack(
          children: <Widget>[
            // Subtle ambient glow + floating sparkles behind mascot
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _ambientController,
                  builder: (BuildContext context, _) {
                    final double pulse = Curves.easeInOutSine.transform(
                      _ambientController.value,
                    );
                    return Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Transform.translate(
                          offset: const Offset(0, -100),
                          child: Container(
                            width: 240 + pulse * 34,
                            height: 240 + pulse * 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: <Color>[
                                  AppColors.surface.withValues(
                                    alpha: 0.14 + pulse * 0.06,
                                  ),
                                  AppColors.surface.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _AmbientSparkle(
                          offset: const Offset(-112, -168),
                          size: 10,
                          phase: pulse,
                        ),
                        _AmbientSparkle(
                          offset: const Offset(118, -142),
                          size: 8,
                          phase: 1.0 - pulse,
                        ),
                        _AmbientSparkle(
                          offset: const Offset(-92, 62),
                          size: 7,
                          phase: (pulse + 0.4) % 1.0,
                        ),
                        _AmbientSparkle(
                          offset: const Offset(104, 48),
                          size: 9,
                          phase: (1.0 - pulse + 0.3) % 1.0,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Column(
              children: <Widget>[
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: SizedBox(
                        width: 341,
                        height: 443,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: <Widget>[
                            Positioned(
                              top: 102,
                              child: FadeSlideEntrance(
                                delay: const Duration(milliseconds: 220),
                                duration: const Duration(milliseconds: 620),
                                offsetY: 20,
                                child: Image.asset(
                                  AppAssets.taskiTextLogo,
                                  width: 341,
                                  height: 341,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              child: FloatingMascot(
                                floatAmplitude: 7.0,
                                tiltAngle: 0.026,
                                entranceDelay: const Duration(milliseconds: 60),
                                child: Image.asset(
                                  AppAssets.mascotOpening,
                                  width: 150,
                                  height: 152,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 280),
                  duration: const Duration(milliseconds: 560),
                  offsetY: 60,
                  child: AnimatedContainer(
                    duration: _dragPull == 0
                        ? const Duration(milliseconds: 260)
                        : Duration.zero,
                    curve: Curves.easeOutBack,
                    width: double.infinity,
                    height: 104 + _dragPull,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.only(top: 21),
                    child: Column(
                      children: <Widget>[
                        AnimatedBuilder(
                          animation: _ambientController,
                          builder: (BuildContext context, Widget? child) {
                            final double nudge =
                                -math.sin(_ambientController.value * math.pi) *
                                    2.5;
                            return Transform.translate(
                              offset: Offset(0, nudge),
                              child: child,
                            );
                          },
                          child: const SheetDragHandle(),
                        ),
                        const SizedBox(height: 18),
                        AnimatedBuilder(
                          animation: _ambientController,
                          builder: (BuildContext context, Widget? child) {
                            return Opacity(
                              opacity: 0.45 + _ambientController.value * 0.4,
                              child: child,
                            );
                          },
                          child: const Text(
                            'Tap or swipe up to get started',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientSparkle extends StatelessWidget {
  const _AmbientSparkle({
    required this.offset,
    required this.size,
    required this.phase,
  });

  final Offset offset;
  final double size;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final double scale = 0.6 + phase * 0.55;
    final double opacity = 0.12 + phase * 0.28;
    return Transform.translate(
      offset: offset,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
