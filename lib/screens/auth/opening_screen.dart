import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/sheet_drag_handle.dart';
import 'login_screen.dart';

/// Opening / Splash screen matching Figma node 69:107.
/// Tap anywhere or swipe up on the bottom sheet to continue to Login.
class OpeningScreen extends StatelessWidget {
  const OpeningScreen({super.key});

  static const String routeName = '/opening';

  void _openLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, Animation<double> animation, _, Widget child) {
          final Animation<Offset> offset = Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openLogin(context),
        onVerticalDragEnd: (DragEndDetails details) {
          if ((details.primaryVelocity ?? 0) < -150) {
            _openLogin(context);
          }
        },
        child: Column(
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
                          child: Image.asset(
                            AppAssets.taskiTextLogo,
                            width: 341,
                            height: 341,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          child: Image.asset(
                            AppAssets.mascotOpening,
                            width: 150,
                            height: 152,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              height: 104,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.only(top: 21),
              alignment: Alignment.topCenter,
              child: const SheetDragHandle(),
            ),
          ],
        ),
      ),
    );
  }
}
