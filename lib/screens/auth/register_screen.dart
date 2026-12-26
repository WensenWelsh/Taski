import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/services/local_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/auth_input_field.dart';
import '../../widgets/neu_components.dart';
import '../../widgets/sheet_drag_handle.dart';
import '../../widgets/welcome_banner_dialog.dart';

/// Register screen styled with tactile Fresh Canopy + Lime Sprout Neumorphism.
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
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _submitting = false;
  String? _authError;
  int _shakeTick = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (_submitting) return;
    setState(() => _authError = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _shakeTick++);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    final AuthResult result = await LocalAuthService.instance.register(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.success) {
      setState(() {
        _authError = result.errorMessage ?? 'Registrasi gagal';
        _shakeTick++;
      });
      return;
    }

    final String username = result.account!.username;
    Navigator.of(context).pushReplacement(
      TaskiPageRoute<void>(
        builder: (BuildContext splashContext) => WelcomeSplashScreen(
          badgeText: 'ACCOUNT CREATED',
          title: 'Welcome, $username!',
          subtitle: 'Your Taski account is ready. Sign in to get started.',
          buttonLabel: 'Go to Login',
          mascotAsset: AppAssets.mascotRegister,
          summaryItems: <WelcomeSummaryItem>[
            WelcomeSummaryItem(
              icon: Icons.workspace_premium_rounded,
              label: 'Workspace ready',
              dotColor: AppColors.limeSprout,
            ),
          ],
          onContinue: () {
            Navigator.of(splashContext).pop();
          },
        ),
      ),
    );
  }

  Widget _buildFormContent({required bool isCompact, required bool isLandscape}) {
    final double titleSize = isCompact || isLandscape ? 30 : 40;
    final double afterTitleGap = isCompact || isLandscape ? 12 : 22;
    final double fieldGap = isCompact || isLandscape ? 10 : 14;
    final double beforeCtaGap = isCompact || isLandscape ? 16 : 24;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!isLandscape) ...<Widget>[
            const SheetDragHandle(),
            SizedBox(height: isCompact ? 14 : 26),
          ],
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 70),
            offsetY: 16,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Register',
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.12,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create your local Taski account.',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: afterTitleGap),
          if (_authError != null) ...<Widget>[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.highPriority.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.highPriority.withValues(alpha: 0.65),
                  width: 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: AppColors.highPriority,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _authError!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          ShakeOnTrigger(
            shakeTick: _shakeTick,
            child: Column(
              children: <Widget>[
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 110),
                  offsetY: 16,
                  child: AuthInputField(
                    controller: _usernameController,
                    hintText: 'Username',
                    icon: Icons.person_rounded,
                    textInputAction: TextInputAction.next,
                    validator: LocalAuthService.validateUsername,
                  ),
                ),
                SizedBox(height: fieldGap),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 160),
                  offsetY: 16,
                  child: AuthInputField(
                    controller: _emailController,
                    hintText: 'Gmail address',
                    icon: Icons.email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: LocalAuthService.validateGmail,
                  ),
                ),
                SizedBox(height: fieldGap),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 210),
                  offsetY: 16,
                  child: AuthInputField(
                    controller: _passwordController,
                    hintText: 'Password',
                    icon: Icons.lock_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    validator: LocalAuthService.validatePassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          key: ValueKey<bool>(_obscurePassword),
                          color: AppColors.textSecondary,
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: fieldGap),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 260),
                  offsetY: 16,
                  child: AuthInputField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    icon: Icons.lock_outline_rounded,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleSignUp(),
                    validator: (String? value) =>
                        LocalAuthService.validateConfirmPassword(
                      value,
                      _passwordController.text,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          key: ValueKey<bool>(_obscureConfirmPassword),
                          color: AppColors.textSecondary,
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: beforeCtaGap),
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 300),
            offsetY: 18,
            child: BouncyTapButton(
              onPressed: _handleSignUp,
              child: Container(
                width: double.infinity,
                height: isCompact || isLandscape ? 50 : 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: NeuStyle.limeGlow(offset: 4, blur: 14),
                ),
                child: ElevatedButton(
                  onPressed: _submitting ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.limeSprout,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: Text(
                    _submitting ? 'Creating...' : 'Sign Up',
                    style: TextStyle(
                      fontSize: isCompact || isLandscape ? 17 : 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: isCompact || isLandscape ? 12 : 16),
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 350),
            offsetY: 12,
            child: Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      fontFamily: 'Inter',
                    ),
                    children: <InlineSpan>[
                      const TextSpan(text: 'Have an Account? '),
                      TextSpan(
                        text: 'Sign In',
                        style: TextStyle(
                          color: AppColors.limeSprout,
                          fontWeight: FontWeight.w700,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      body: NeuBackdrop(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isLandscape =
                constraints.maxWidth > constraints.maxHeight &&
                    constraints.maxHeight < 520;
            final bool isCompact = constraints.maxHeight < 700;
            final double padH = constraints.maxWidth < 360 ? 22 : 32;

            if (isLandscape) {
              return SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 4,
                            child: Center(
                              child: FloatingMascot(
                                floatAmplitude: 4.0,
                                tiltAngle: 0.016,
                                entranceDelay:
                                    const Duration(milliseconds: 100),
                                child: Image.asset(
                                  AppAssets.mascotRegister,
                                  width: 174,
                                  height: 174,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              child: NeuPanel(
                                shadowOffset: 6,
                                shadowBlur: 16,
                                borderRadius: BorderRadius.circular(28),
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  18,
                                  24,
                                  18,
                                ),
                                child: _buildFormContent(
                                  isCompact: true,
                                  isLandscape: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            final double sheetTopOffset = isCompact
                ? (constraints.maxHeight * 0.17).clamp(104.0, 136.0)
                : (constraints.maxHeight * 0.19).clamp(150.0, 184.0);
            final double mascotSize = isCompact ? 112 : 160;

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
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (constraints.maxHeight - sheetTopOffset)
                                  .clamp(0.0, double.infinity),
                            ),
                            child: NeuPanel(
                              shadowOffset: 8,
                              shadowBlur: 20,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(36),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                padH,
                                18,
                                padH,
                                isCompact ? 22 : 34,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 460),
                                  child: _buildFormContent(
                                    isCompact: isCompact,
                                    isLandscape: false,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: (sheetTopOffset - mascotSize + 22)
                          .clamp(MediaQuery.paddingOf(context).top, double.infinity),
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
                              width: mascotSize,
                              height: mascotSize,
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
      ),
    );
  }
}
