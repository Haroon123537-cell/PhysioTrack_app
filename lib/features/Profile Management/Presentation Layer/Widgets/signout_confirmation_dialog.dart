import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';

class SignOutConfirmationDialog extends StatelessWidget {
  const SignOutConfirmationDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const SignOutConfirmationDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width < 600
        ? AppSpacing.mobileMediumSpace
        : width < 1024
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    final smallGap = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final mediumGap = width < 600
        ? AppSpacing.mobileMediumSpace
        : width < 1024
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.buttonBorderRadius),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context, false),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.textColor,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.backgroundColor,
                    shape: const CircleBorder(),
                  ),
                ),
              ),

              ResponsiveGap(mobile: smallGap, tablet: smallGap, web: smallGap),

              // Sign out icon
              Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  size: 36,
                  color: AppColors.primaryColor,
                ),
              ),

              ResponsiveGap(
                mobile: mediumGap,
                tablet: mediumGap,
                web: mediumGap,
              ),

              // Heading
              Text(
                'Sign Out',
                textAlign: TextAlign.center,
                style: CommonTextStyles.body.copyWith(
                  fontFamily: 'Poppins',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),

              ResponsiveGap(mobile: smallGap, tablet: smallGap, web: smallGap),

              // Confirmation message
              Text(
                'Are you sure you want to sign out?',
                textAlign: TextAlign.center,
                style: CommonTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),

              ResponsiveGap(mobile: smallGap, tablet: smallGap, web: smallGap),

              // Supporting message
              Text(
                'You will need to log in again to access '
                'your PhysioTrack account.',
                textAlign: TextAlign.center,
                style: CommonTextStyles.smallBody.copyWith(
                  color: AppColors.textColor,
                ),
              ),

              ResponsiveGap(
                mobile: mediumGap,
                tablet: mediumGap,
                web: mediumGap,
              ),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.backgroundColor,
                        foregroundColor: AppColors.primaryColor,
                        side: BorderSide.none,
                        padding: EdgeInsets.symmetric(vertical: mediumGap),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.inputBorderRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: CommonTextStyles.button.copyWith(
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: smallGap),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.buttonTextColor,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: mediumGap),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.inputBorderRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        'Yes, Sign Out',
                        textAlign: TextAlign.center,
                        style: CommonTextStyles.primaryButton,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
