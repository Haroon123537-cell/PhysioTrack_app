import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

class PatientListTile extends StatelessWidget {
  final String name;
  final String gender;
  final int age;
  final String condition;
  // final String description;
  final String status;
  final int? progress;

  const PatientListTile({
    super.key,
    required this.name,
    required this.gender,
    required this.age,
    required this.condition,
    // required this.description,
    required this.status,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;
    final isNew = status == 'New';

    final horizontalPadding = isMobile
        ? AppSpacing.mobileSmallSpace
        : isTablet
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final avatarRadius = isMobile
        ? 22.0
        : isTablet
        ? 26.0
        : 30.0;

    final avatarSize = avatarRadius * 2;

    final horizontalGap = isMobile
        ? AppSpacing.mobileSmallSpace
        : isTablet
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final iconSize = isMobile ? 20.0 : 24.0;

    return Card(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: EdgeInsets.all(horizontalPadding),
        child: Row(
          children: [
            // Patient Avatar
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: AppColors.backgroundColor,
              child: Icon(
                Icons.person,
                color: AppColors.primaryColor,
                size: avatarSize * 0.55,
              ),
            ),

            SizedBox(width: horizontalGap),

            // Patient Information
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ResponsiveText(
                    text: name,
                    type: AppTextType.cardTitle,
                    maxLines: 1,
                    //customStyle: const TextStyle(color: AppColors.textColor),
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  ResponsiveText(
                    text: '$gender • $age years',
                    type: AppTextType.body,
                    maxLines: 1,
                    customStyle: const TextStyle(color: AppColors.textColor),
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  ResponsiveText(
                    text: condition,
                    type: AppTextType.body,
                    maxLines: 1,
                    customStyle: const TextStyle(color: AppColors.textColor),
                  ),
                ],
              ),
            ),

            SizedBox(width: horizontalGap),

            // Patient Status
            Flexible(
              flex: 2,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalGap,
                  vertical: AppSpacing.mobileSmallSpace,
                ),
                decoration: BoxDecoration(
                  color: isNew
                      ? const Color(0xFFFFF0CC)
                      : const Color(0xFFE3F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ResponsiveText(
                  text: status,
                  type: AppTextType.body,
                  maxLines: 1,
                  customStyle: TextStyle(
                    color: isNew
                        ? const Color(0xFFB7791F)
                        : const Color(0xFF18743B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(width: horizontalGap),

            // Exercise Progress
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ResponsiveText(
                    text: progress == null ? '—' : '$progress%',
                    type: AppTextType.sectionHeading,
                    customStyle: const TextStyle(color: AppColors.textColor),
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress == null ? 0 : progress! / 100,
                      minHeight: isMobile ? 7 : 9,
                      backgroundColor: AppColors.borderColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isNew ? AppColors.borderColor : AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: horizontalGap),

            // Navigation Arrow
            Icon(
              Icons.chevron_right,
              color: AppColors.textColor,
              size: iconSize,
            ),
          ],
        ),
      ),
    );
  }
}
