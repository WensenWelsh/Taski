import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/services/local_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../main.dart';
import '../../models/task_model.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/auth_input_field.dart';
import '../../widgets/neu_components.dart';
import '../../widgets/sheet_drag_handle.dart';
import '../../widgets/welcome_banner_dialog.dart';
import 'register_screen.dart';

/// Login screen styled with tactile Fresh Canopy + Lime Sprout Neumorphism.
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
  bool _submitting = false;
  String? _authError;
  int _shakeTick = 0;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_submitting) return;
    setState(() => _authError = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _shakeTick++);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    final AuthResult result = await LocalAuthService.instance.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.success) {
      setState(() {
        _authError = result.errorMessage ?? 'Username atau password salah';
        _shakeTick++;
      });
      return;
    }

    final String username = result.account!.username;
    final List<TaskItem> accountTasks = LocalAuthService.instance.currentTasks;
    final int activeCount =
        accountTasks.where((TaskItem t) => t.status != TaskStatus.done).length;
    final int highCount = accountTasks
        .where(
          (TaskItem t) =>
              t.status != TaskStatus.done && t.priority == TaskPriority.high,
        )
        .length;

    Navigator.of(context).pushReplacement(
      TaskiPageRoute<void>(
        builder: (BuildContext splashContext) => WelcomeSplashScreen(
          badgeText: 'SIGN IN SUCCESS',
          title: 'Welcome, $username!',
          subtitle: 'Ready to organize your tasks today?',
          buttonLabel: 'Let’s Go',
          mascotAsset: AppAssets.mascotOpening,
          summaryItems: <WelcomeSummaryItem>[
            WelcomeSummaryItem(
              icon: Icons.check_circle_outline_rounded,
              label: '$activeCount active tasks',
              dotColor: AppColors.lowPriority,
            ),
            if (highCount > 0)
              WelcomeSummaryItem(
                icon: Icons.priority_high_rounded,
                label: '$highCount High priority',
                dotColor: AppColors.highPriority,
              ),
          ],
          onContinue: () {
            Navigator.of(splashContext).pushReplacement(
              TaskiPageRoute<void>(
                builder: (_) => TaskiHomeShell(userName: username),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      TaskiPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  Widget _buildFormContent({required bool isCompact, required bool isLandscape}) {
    final double titleSize = isCompact || isLandscape ? 34 : 44;
    final double afterTitleGap = isCompact || isLandscape ? 20 : 36;
    final double beforeCtaGap = isCompact || isLandscape ? 22 : 40;
    final double afterCtaGap = isCompact || isLandscape ? 16 : 28;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!isLandscape) ...<Widget>[
            const SheetDragHandle(),
            SizedBox(height: isCompact ? 18 : 34),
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
                    'Login',
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.12,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Please Sign in to continue.',
                    style: TextStyle(
                      fontSize: 15,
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
                  delay: const Duration(milliseconds: 140),
                  offsetY: 18,
                  child: AuthInputField(
                    controller: _usernameController,
                    hintText: 'Username',
                    icon: Icons.person_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your username';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: isCompact || isLandscape ? 12 : 16),
                FadeSlideEntrance(
                  delay: const Duration(milliseconds: 210),
                  offsetY: 18,
                  child: AuthInputField(
                    controller: _passwordController,
                    hintText: 'Password',
                    icon: Icons.lock_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleSignIn(),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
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
              ],
            ),
          ),
          SizedBox(height: beforeCtaGap),
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 280),
            offsetY: 18,
            child: BouncyTapButton(
              onPressed: _handleSignIn,
              child: Container(
                width: double.infinity,
                height: isCompact || isLandscape ? 52 : 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: NeuStyle.limeGlow(offset: 4, blur: 14),
                ),
                child: ElevatedButton(
                  onPressed: _submitting ? null : _handleSignIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.limeSprout,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: Text(
                    _submitting ? 'Signing in...' : 'Sign in',
                    style: TextStyle(
                      fontSize: isCompact || isLandscape ? 18 : 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: afterCtaGap),
          FadeSlideEntrance(
            delay: const Duration(milliseconds: 340),
            offsetY: 14,
            child: Center(
              child: GestureDetector(
                onTap: _openRegister,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      fontFamily: 'Inter',
                    ),
                    children: <InlineSpan>[
                      TextSpan(text: 'Don’t have an Account? '),
                      TextSpan(
                        text: 'Sign Up',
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
                        vertical: 16,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 4,
                            child: Center(
                              child: FloatingMascot(
                                floatAmplitude: 3.5,
                                tiltAngle: 0.015,
                                entranceDelay:
                                    const Duration(milliseconds: 110),
                                child: Image.asset(
                                  AppAssets.mascotLogin,
                                  width: 175,
                                  height: 152,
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
                                  20,
                                  24,
                                  20,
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
                ? (constraints.maxHeight * 0.27).clamp(152.0, 210.0)
                : (constraints.maxHeight * 0.32).clamp(200.0, 300.0);
            final double mascotHeight = isCompact ? 132 : 152;
            final double mascotWidth = isCompact ? 152 : 175;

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
                                isCompact ? 24 : 36,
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
                      top: (sheetTopOffset - mascotHeight + 14)
                          .clamp(MediaQuery.paddingOf(context).top, double.infinity),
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
                                width: mascotWidth,
                                height: mascotHeight,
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
      ),
    );
  }
}
