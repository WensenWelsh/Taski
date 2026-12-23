import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../main.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/auth_input_field.dart';
import '../../widgets/sheet_drag_handle.dart';
import '../../widgets/welcome_banner_dialog.dart';
import 'register_screen.dart';

/// Login screen matching Figma node 69:67 with smooth staggered animations.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  int _shakeTick = 0;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _shakeTick++);
      return;
    }

    FocusScope.of(context).unfocus();
    final String username = _usernameController.text.trim();
    await showTaskiWelcomeBanner(
      context,
      badgeText: 'SIGN IN SUCCESS',
      title: 'Welcome, $username!',
      subtitle: 'Ready to organize your tasks today?',
      buttonLabel: 'Let’s Go',
      mascotAsset: AppAssets.mascotOpening,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      TaskiPageRoute<void>(
        builder: (_) => TaskiHomeShell(userName: username),
      ),
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      TaskiPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double sheetTopOffset = (screenHeight * 0.36).clamp(210.0, 344.0);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      SizedBox(height: sheetTopOffset),
                      FadeSlideEntrance(
                        duration: const Duration(milliseconds: 480),
                        offsetY: 36,
                        child: Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - sheetTopOffset,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(36, 19, 36, 36),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const SheetDragHandle(),
                                const SizedBox(height: 36),
                                const FadeSlideEntrance(
                                  delay: Duration(milliseconds: 70),
                                  offsetY: 16,
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Login',
                                          style: TextStyle(
                                            fontSize: 48,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.black,
                                            height: 1.15,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Please Sign in to continue.',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 44),
                                ShakeOnTrigger(
                                  shakeTick: _shakeTick,
                                  child: Column(
                                    children: <Widget>[
                                      FadeSlideEntrance(
                                        delay:
                                            const Duration(milliseconds: 140),
                                        offsetY: 18,
                                        child: AuthInputField(
                                          controller: _usernameController,
                                          hintText: 'Username',
                                          icon: Icons.person,
                                          textInputAction: TextInputAction.next,
                                          validator: (String? value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Please enter your username';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      FadeSlideEntrance(
                                        delay:
                                            const Duration(milliseconds: 210),
                                        offsetY: 18,
                                        child: AuthInputField(
                                          controller: _passwordController,
                                          hintText: 'Password',
                                          icon: Icons.lock,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) =>
                                              _handleSignIn(),
                                          validator: (String? value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Please enter your password';
                                            }
                                            return null;
                                          },
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                            icon: AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 180,
                                              ),
                                              child: Icon(
                                                _obscurePassword
                                                    ? Icons
                                                        .visibility_off_outlined
                                                    : Icons.visibility_outlined,
                                                key: ValueKey<bool>(
                                                  _obscurePassword,
                                                ),
                                                color: AppColors.textMuted,
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 48),
                                FadeSlideEntrance(
                                  delay: const Duration(milliseconds: 280),
                                  offsetY: 18,
                                  child: BouncyTapButton(
                                    onPressed: _handleSignIn,
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 60,
                                      child: ElevatedButton(
                                        onPressed: _handleSignIn,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: AppColors.surface,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                        ),
                                        child: const Text(
                                          'Sign in',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                FadeSlideEntrance(
                                  delay: const Duration(milliseconds: 340),
                                  offsetY: 14,
                                  child: Center(
                                    child: GestureDetector(
                                      onTap: _openRegister,
                                      child: const Text.rich(
                                        TextSpan(
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.black,
                                            fontFamily: 'Inter',
                                          ),
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: 'Don’t have an Account? ',
                                            ),
                                            TextSpan(
                                              text: 'Sign Up',
                                              style: TextStyle(
                                                color: AppColors.primary,
                                              ),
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
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: sheetTopOffset - 142,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: Transform.translate(
                          offset: const Offset(9, 0),
                          child: FloatingMascot(
                            floatAmplitude: 3.5,
                            tiltAngle: 0.015,
                            entranceDelay: const Duration(milliseconds: 110),
                            child: Image.asset(
                              AppAssets.mascotLogin,
                              width: 175,
                              height: 152,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
