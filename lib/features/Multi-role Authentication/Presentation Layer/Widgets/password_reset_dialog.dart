import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
//import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
//import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/login_screen.dart';

class PasswordResetDialog extends StatefulWidget {
  const PasswordResetDialog({super.key});

  @override
  State<PasswordResetDialog> createState() => _PasswordResetDialogState();
}

class _PasswordResetDialogState extends State<PasswordResetDialog> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;

    // Responsive success image size
    final double iconSize = width < 600
        ? 132
        : width < 1024
        ? 150
        : 168;

    // Responsive dialog spacing
    final double inset = width < 600
        ? 16
        : width < 1024
        ? 24
        : 40;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: 24),
      constraints: const BoxConstraints(maxWidth: 680),

      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.85),

        child: ResponsiveFormCard(
          maxWidth: 380,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Success icon
                ResponsiveGap(
                  mobile: AppSpacing.mobileSmallSpace,
                  tablet: AppSpacing.tabletSmallSpace,
                  web: AppSpacing.webSmallSpace,
                ),

                Center(
                  child: Image.asset(
                    'assets/images/success_icon.png',
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                  ),
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileVerySmallSpace,
                  tablet: AppSpacing.tabletVerySmallSpace,
                  web: AppSpacing.webVerySmallSpace,
                ),

                // Heading
                ResponsiveText(
                  text: 'Password Resest\nSuccessful!',
                  type: AppTextType.mainHeading,
                  textAlign: TextAlign.center,
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileSmallSpace,
                  tablet: AppSpacing.tabletSmallSpace,
                  web: AppSpacing.webSmallSpace,
                ),

                // Confirmation message
                ResponsiveText(
                  text: 'Your password has been updated\nsuccessfully. You can log in with\nyour new password',
                  type: AppTextType.smallBody,
                  textAlign: TextAlign.center,
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileLargeSpace,
                  tablet: AppSpacing.tabletLargeSpace,
                  web: AppSpacing.webLargeSpace,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: AppButtonTheme.primary(
                      horizontalPadding: buttonPadding,
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
                    },
                    child: ResponsiveText(
                      text: "Back to login",
                      type: AppTextType.button,
                    ),
                  ),
                ),
                ResponsiveGap(
                  mobile: AppSpacing.mobileMediumSpace,
                  tablet: AppSpacing.tabletMediumSpace,
                  web: AppSpacing.webMediumSpace,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordResetSuccessScreen extends StatefulWidget {
  const PasswordResetSuccessScreen({super.key});

  @override
  State<PasswordResetSuccessScreen> createState() =>
      _PasswordResetSuccessScreenState();
}

class _PasswordResetSuccessScreenState
    extends State<PasswordResetSuccessScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const PasswordResetDialog(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
