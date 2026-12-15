import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
//import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class PlanSummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const PlanSummaryCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;

    final horizontalPadding = isMobile
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final cardHeight = isMobile ? 76.0 : 88.0;
    final iconSize = isMobile ? 36.0 : 44.0;

    return Container(
      height: cardHeight,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.mobileSmallSpace,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor, width: 0.7),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            height: iconSize,
            width: iconSize,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.primaryColor,
              size: iconSize * 0.55,
            ),
          ),

          SizedBox(width: horizontalPadding),

          // Value and Label
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ResponsiveText(
                  text: value,
                  type: AppTextType.cardTitle,
                  maxLines: 1,
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileVerySmallSpace,
                  tablet: AppSpacing.tabletVerySmallSpace,
                  web: AppSpacing.webVerySmallSpace,
                ),
                Text(
                  label,
                  style: CommonTextStyles.smallBody.copyWith(
                    color: AppColors.textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
