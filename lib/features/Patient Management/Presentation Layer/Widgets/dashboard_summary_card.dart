import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class DashboardSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? description;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final VoidCallback? onTap;

  // Optional progress indicator
  final bool showProgress;
  final double progressValue;

  const DashboardSummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.onTap,
    this.showProgress = false,
    this.progressValue = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width < 600 ? 12.0 : 16.0;
    final iconSize = width < 600 ? 54.0 : 64.0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon
              Container(
                height: iconSize,
                width: iconSize,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: iconSize * 0.48),
              ),

              const SizedBox(width: 12),

              // Card information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ResponsiveText(
                      text: title,
                      type: AppTextType.sectionHeading,
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),

                    ResponsiveText(text: value, type: AppTextType.mainHeading),

                    // Optional description
                    if (description != null) ...[
                      ResponsiveGap(
                        mobile: AppSpacing.mobileVerySmallSpace,
                        tablet: AppSpacing.tabletVerySmallSpace,
                        web: AppSpacing.webVerySmallSpace,
                      ),
                      Text(
                        description!,
                        style: CommonTextStyles.smallBody.copyWith(
                          color: AppColors.textColor,
                        ),
                      ),
                    ],

                    // Optional progress indicator
                    if (showProgress) ...[
                      ResponsiveGap(
                        mobile: AppSpacing.mobileVerySmallSpace,
                        tablet: AppSpacing.tabletVerySmallSpace,
                        web: AppSpacing.webVerySmallSpace,
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progressValue.clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: AppColors.borderColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Icon(Icons.chevron_right, color: AppColors.textColor, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
