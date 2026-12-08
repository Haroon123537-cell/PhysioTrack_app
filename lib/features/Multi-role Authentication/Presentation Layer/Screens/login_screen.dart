import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/forget_password_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/registration_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/patient_profile_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/physio_profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:physiotrack_app/features/Multi-role Authentication/Presentation Layer/Widgets/password_reset_dialog.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Validators/auth_screen_validation.dart';
//import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/password_reset_dialog.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_home_screen.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/physio_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  bool _showValidationErrors = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
  }

  void _hideValidationErrors() {
    if (!_showValidationErrors) return;

    setState(() {
      _showValidationErrors = false;
    });

    _formKey.currentState?.reset();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;

    setState(() {
      _showValidationErrors = true;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();

      final success = await authProvider.loginUser(
        email: _email.text.trim(),
        password: _pass.text,
      );

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Login failed.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final user = authProvider.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User profile not found.')),
        );
        return;
      }

      // Show password reset success popup when applicable
      if (authProvider.isPasswordResetPending) {
        authProvider.clearPasswordResetPending();
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const PasswordResetDialog(),
        );

        if (!mounted) return;
      }

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      if (user.role == UserRole.patient) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PatientProfileScreen()),
        );
      } else if (user.role == UserRole.physiotherapist) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PhysioProfileScreen()),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final padding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;

    final footerSpacing = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _hideValidationErrors(),
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResponsiveGap(
                      mobile: AppSpacing.mobileLargeSpace,
                      tablet: AppSpacing.tabletLargeSpace,
                      web: AppSpacing.webLargeSpace,
                    ),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;

                        late double logoWidth;
                        late double logoHeight;

                        if (width < 600) {
                          logoWidth = 150;
                          logoHeight = 120;
                        } else if (width < 1024) {
                          logoWidth = 200;
                          logoHeight = 160;
                        } else {
                          logoWidth = 250;
                          logoHeight = 180;
                        }

                        return Center(
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: logoWidth,
                            height: logoHeight,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileLargeSpace,
                      tablet: AppSpacing.tabletLargeSpace,
                      web: AppSpacing.webLargeSpace,
                    ),

                    ResponsiveText(
                      text: "Welcome Back!",
                      type: AppTextType.mainHeading,
                      textAlign: TextAlign.center,
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileMediumSpace,
                      tablet: AppSpacing.tabletMediumSpace,
                      web: AppSpacing.webMediumSpace,
                    ),

                    ResponsiveFormCard(
                      child: Form(
                        autovalidateMode: _showValidationErrors
                            ? AutovalidateMode.always
                            : AutovalidateMode.disabled,
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: "Email Address",
                                hintStyle: CommonTextStyles.smallBody,
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: AuthFormValidators.validateEmail,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            TextFormField(
                              controller: _pass,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                hintText: "Password",
                                hintStyle: CommonTextStyles.smallBody,
                                prefixIcon: const Icon(
                                  Icons.lock_open_outlined,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator:
                                  AuthFormValidators.validateLoginPassword,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            Align(
                              alignment: AlignmentGeometry.centerRight,
                              child: TextButton(
                                style: AppButtonTheme.text(
                                  horizontalPadding: padding,
                                ),

                                onPressed: () {
                                  AppRoutes.toForgotPassword(
                                    context,
                                    builder: (_) =>
                                        const ForgetPasswordScreen(),
                                  );
                                },
                                child: const Text("Forget Password?"),
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: AppButtonTheme.primary(
                                  horizontalPadding: buttonPadding,
                                ),
                                onPressed: _isLoading ? null : _handleLogin,
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : ResponsiveText(
                                        text: "Login",
                                        type: AppTextType.button,
                                        customStyle:
                                            CommonTextStyles.primaryButton,
                                      ),
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),

                            SizedBox(
                              width: double.infinity,
                              child: const Divider(
                                color: AppColors.borderColor,
                                thickness: 1,
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),

                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: footerSpacing,
                                runSpacing: AppSpacing.mobileVerySmallSpace,
                                children: [
                                  ResponsiveText(
                                    text: "Don't have an account?",
                                    type: AppTextType.smallBody,
                                  ),

                                  TextButton(
                                    style: AppButtonTheme.text(
                                      horizontalPadding: 4,
                                    ),
                                    onPressed: () {
                                      AppRoutes.toRegistration(
                                        context,
                                        builder: (_) =>
                                            const RegistrationScreen(),
                                      );
                                    },

                                    //Navigate to Registration Screen
                                    child: ResponsiveText(
                                      text: 'Create Account',
                                      type: AppTextType.smallBody,
                                      customStyle: CommonTextStyles.smallBody
                                          .copyWith(
                                            color: AppColors.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            //Spacer(),
                          ],
                        ),
                      ),
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      //bottomNavigationBar: BottomNavigationBar(items: items),
    );
  }
}
