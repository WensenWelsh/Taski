import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/auth_input_field.dart';
import '../../widgets/sheet_drag_handle.dart';
import '../../widgets/welcome_banner_dialog.dart';

/// Register screen matching Figma node 69:85 with smooth staggered animations.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const String routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  int _shakeTick = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _shakeTick++);
      return;
    }

    FocusScope.of(context).unfocus();
    final String username = _usernameController.text.trim();
    await showTaskiWelcomeBanner(
      context,
      badgeText: 'ACCOUNT CREATED',
      title: 'Welcome, $username!',
      subtitle: 'Your Taski account is ready. Sign in to get started.',
      buttonLabel: 'Go to Login',
      mascotAsset: AppAssets.mascotRegister,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double sheetTopOffset = (screenHeight * 0.21).clamp(168.0, 200.0);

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
                          padding: const EdgeInsets.fromLTRB(36, 20, 36, 36),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const SheetDragHandle(),
                                const SizedBox(height: 44),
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
                                          'Register',
                                          style: TextStyle(
                                            fontSize: 48,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.black,
                                            height: 1.15,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Please Register to Login.',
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
                                const SizedBox(height: 36),
                                ShakeOnTrigger(
                                  shakeTick: _shakeTick,
                                  child: Column(
                                    children: <Widget>[
                                      FadeSlideEntrance(
                                        delay:
                                            const Duration(milliseconds: 120),
                                        offsetY: 18,
                                        child: AuthInputField(
                                          controller: _emailController,
                                          hintText: 'Email',
                                          icon: Icons.email,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          validator: (String? value) {
                                            final String trimmed =
                                                value?.trim() ?? '';
                                            if (trimmed.isEmpty) {
                                              return 'Please enter your email';
                                            }
                                            if (!trimmed.contains('@') ||
                                                !trimmed.contains('.')) {
                                              return 'Please enter a valid email address';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      FadeSlideEntrance(
                                        delay:
                                            const Duration(milliseconds: 180),
                                        offsetY: 18,
                                        child: AuthInputField(
                                          controller: _usernameController,
                                          hintText: 'Username',
                                          icon: Icons.person,
                                          textInputAction: TextInputAction.next,
                                          validator: (String? value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Please enter a username';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      FadeSlideEntrance(
                                        delay:
                                            const Duration(milliseconds: 240),
                                        offsetY: 18,
                                        child: AuthInputField(
                                          controller: _passwordController,
                                          hintText: 'Password',
                                          icon: Icons.lock,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) =>
                                              _handleSignUp(),
                                          validator: (String? value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Please enter a password';
                                            }
                                            if (value.length < 6) {
                                              return 'Password must be at least 6 characters';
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
                                const SizedBox(height: 44),
                                FadeSlideEntrance(
                                  delay: const Duration(milliseconds: 300),
                                  offsetY: 18,
                                  child: BouncyTapButton(
                                    onPressed: _handleSignUp,
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 60,
                                      child: ElevatedButton(
                                        onPressed: _handleSignUp,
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
                                          'Sign Up',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const FadeSlideEntrance(
                                  delay: Duration(milliseconds: 350),
                                  offsetY: 12,
                                  child: Center(
                                    child: Text.rich(
                                      TextSpan(
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textMuted,
                                          height: 1.4,
                                          fontFamily: 'Inter',
                                        ),
                                        children: <InlineSpan>[
                                          TextSpan(
                                            text:
                                                'Signing up for a Taski account means you\nagree to the ',
                                          ),
                                          TextSpan(
                                            text: 'Privacy Policy',
                                            style: TextStyle(
                                              color: AppColors.black,
                                            ),
                                          ),
                                          TextSpan(text: ' and '),
                                          TextSpan(
                                            text: 'Terms of Service',
                                            style: TextStyle(
                                              color: AppColors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                FadeSlideEntrance(
                                  delay: const Duration(milliseconds: 400),
                                  offsetY: 12,
                                  child: Center(
                                    child: GestureDetector(
                                      onTap: () => Navigator.of(context).pop(),
                                      child: const Text.rich(
                                        TextSpan(
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.black,
                                            fontFamily: 'Inter',
                                          ),
                                          children: <InlineSpan>[
                                            TextSpan(text: 'Have an Account? '),
                                            TextSpan(
                                              text: 'Sign In',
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
                    top: sheetTopOffset - 143,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: FloatingMascot(
                          floatAmplitude: 4.0,
                          tiltAngle: 0.016,
                          entranceDelay: const Duration(milliseconds: 100),
                          child: Image.asset(
                            AppAssets.mascotRegister,
                            width: 174,
                            height: 174,
                            fit: BoxFit.contain,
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
