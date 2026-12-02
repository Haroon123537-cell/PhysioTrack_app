import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class EmailVerificationDialogpopup extends StatelessWidget {
  const EmailVerificationDialogpopup({super.key});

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
                  text: 'Email Verified\nSuccessfully!',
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
                  text: 'Your email address has been verified.',
                  type: AppTextType.body,
                  textAlign: TextAlign.center,
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileLargeSpace,
                  tablet: AppSpacing.tabletLargeSpace,
                  web: AppSpacing.webLargeSpace,
                ),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    final double indicatorSize;
                    final double strokeWidth;

                    if (width < 600) {
                      indicatorSize = 30;
                      strokeWidth = 4;
                    } else if (width < 1024) {
                      indicatorSize = 40;
                      strokeWidth = 4.5;
                    } else {
                      indicatorSize = 48;
                      strokeWidth = 5;
                    }
                    return Center(
                      child: SizedBox(
                        width: indicatorSize,
                        height: indicatorSize,
                        child: CircularProgressIndicator(
                          strokeWidth: strokeWidth,
                          color: AppColors.primaryColor,
                          backgroundColor: AppColors.borderColor,
                        ),
                      ),
                    );
                  },
                ),
                // Circular loading indicator

                ResponsiveGap(
                  mobile: AppSpacing.mobileVerySmallSpace,
                  tablet: AppSpacing.tabletVerySmallSpace,
                  web: AppSpacing.webVerySmallSpace,
                ),

                // Dashboard navigation message
                ResponsiveText(
                  text: 'Moving to your dashboard...',
                  type: AppTextType.body,
                  textAlign: TextAlign.center,
                  customStyle: CommonTextStyles.body.copyWith(
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
