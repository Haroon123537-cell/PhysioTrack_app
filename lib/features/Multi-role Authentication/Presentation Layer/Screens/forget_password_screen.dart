import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';

import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
//import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/login_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Validators/auth_screen_validation.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _email = TextEditingController();

  bool _showValidationErrors = false;
  bool _isLoading = false;

  final GlobalKey<FormState> _formingKey = GlobalKey<FormState>();

  // Handle password reset logic
  Future<void> _handlePasswordReset() async {
    if (_isLoading) return;

    setState(() {
      _showValidationErrors = true;
    });

    if (!_formingKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();

      final success = await authProvider.sendPasswordReset(_email.text.trim());

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.successMessage ??
                  'Password reset link has been sent to your email address.',
            ),
            backgroundColor: AppColors.primaryColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage ??
                  'Unable to send password reset email.',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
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

  // Hide validation errors when user taps elsewhere
  void _hideValidationErrors() {
    if (!_showValidationErrors) return;

    setState(() {
      _showValidationErrors = false;
    });

    _formingKey.currentState?.validate();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    // Responsive screen padding
    final screenPadding = width < 600
        ? AppSpacing.mobileScreenPadding
        : width < 1024
        ? AppSpacing.tabletScreenPadding
        : AppSpacing.webScreenPadding;

    // Responsive small button padding
    final linkPadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    // Responsive primary button padding
    final buttonPadding = AppButtonTheme.horizontalPaddingForWidth(width);

    // Responsive large spacing
    final largeGap = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: Listener(
        onPointerDown: (_) {
          _hideValidationErrors();
        },
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Scrollbar(
                controller: _scrollController,
                thumbVisibility: width >= 1024,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),

                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ==================================
                        // 1. BACK BUTTON
                        // ==================================

                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenPadding,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () {
                                AppRoutes.toLogin(
                                  context,
                                  builder: (_) => const LoginScreen(),
                                );
                              },
                              icon: const Icon(Icons.arrow_back),
                              iconSize: 24,
                              color: AppColors.textColor,
                              constraints: const BoxConstraints.tightFor(
                                width: 48,
                                height: 48,
                              ),
                            ),
                          ),
                        ),

                        // Space between back button and card
                        SizedBox(height: constraints.maxHeight * 0.12),

                        // ==================================
                        // 2. FORGOT PASSWORD FORM CARD
                        // ==================================
                        Form(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          key: _formingKey,
                          child: ResponsiveFormCard(
                            maxWidth: 560,

                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Forgot Password Heading
                                ResponsiveText(
                                  text: 'Forgot Password?',
                                  type: AppTextType.mainHeading,
                                  textAlign: TextAlign.center,
                                ),

                                ResponsiveGap(
                                  mobile: AppSpacing.mobileMediumSpace,
                                  tablet: AppSpacing.tabletMediumSpace,
                                  web: AppSpacing.webMediumSpace,
                                ),

                                // Instruction
                                ResponsiveText(
                                  text:
                                      'Enter your registered email address '
                                      'and we’ll send you a password reset link.',
                                  type: AppTextType.smallBody,
                                  textAlign: TextAlign.center,
                                  customStyle: CommonTextStyles.smallBody
                                      .copyWith(color: Colors.grey.shade700),
                                ),

                                ResponsiveGap(
                                  mobile: largeGap,
                                  tablet: largeGap,
                                  web: largeGap,
                                ),

                                // ==================================
                                // 3. EMAIL INPUT FIELD
                                // ==================================
                                TextFormField(
                                  validator: (value) {
                                    return _showValidationErrors
                                        ? AuthFormValidators.validateEmail(
                                            value,
                                          )
                                        : null;
                                  },
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    hintText: 'Email Address',
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      size: AppDimensions.inputIconSize(width),
                                    ),
                                  ),
                                ),

                                ResponsiveGap(
                                  mobile: largeGap,
                                  tablet: largeGap,
                                  web: largeGap,
                                ),

                                // ==================================
                                // 4. SEND RESET LINK BUTTON
                                // ==================================
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: AppButtonTheme.primary(
                                      horizontalPadding: buttonPadding,
                                    ),
                                    onPressed: _isLoading
                                        ? null
                                        : _handlePasswordReset,
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : ResponsiveText(
                                            text: 'Send Reset Link',
                                            type: AppTextType.button,
                                            customStyle:
                                                CommonTextStyles.primaryButton,
                                          ),
                                  ),
                                ),

                                ResponsiveGap(
                                  mobile: largeGap,
                                  tablet: largeGap,
                                  web: largeGap,
                                ),

                                // ==================================
                                // 5. REMEMBER PASSWORD FOOTER
                                // ==================================
                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: linkPadding,
                                    runSpacing: AppSpacing.mobileVerySmallSpace,
                                    children: [
                                      ResponsiveText(
                                        text: 'Remember your password?',
                                        type: AppTextType.smallBody,
                                        customStyle: CommonTextStyles.smallBody
                                            .copyWith(
                                              color: Colors.grey.shade700,
                                            ),
                                      ),

                                      TextButton(
                                        style: AppButtonTheme.text(
                                          horizontalPadding: 4,
                                        ),
                                        onPressed: () {
                                          AppRoutes.toLogin(
                                            context,
                                            builder: (_) => const LoginScreen(),
                                          );
                                        },
                                        child: ResponsiveText(
                                          text: 'Login',
                                          type: AppTextType.smallBody,
                                          customStyle: CommonTextStyles
                                              .smallBody
                                              .copyWith(
                                                color: AppColors.primaryColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        ResponsiveGap(
                          mobile: AppSpacing.mobileLargeSpace,
                          tablet: AppSpacing.tabletLargeSpace,
                          web: AppSpacing.webLargeSpace,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
