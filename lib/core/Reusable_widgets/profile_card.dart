import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

class ProfileCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final IconData? leadingIcon;

  const ProfileCard({
    super.key,
    this.title = "",
    required this.child,
    this.leadingIcon,
    this.trailing,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final double cardPadding = width < 600
        ? 12
        : width < 1024
        ? 16
        : 20;

    final bool showHeader =
        title.isNotEmpty || trailing != null || leadingIcon != null;

    return Card(
      child: Padding(
        padding: padding ?? EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Show heading only when required
            if (showHeader) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    Icon(
                      leadingIcon,
                      color: AppColors.secondaryColor,
                      size: AppDimensions.dashboardIconSize(width),
                    ),
                    SizedBox(width: 8),
                  ],
                  if (title.isNotEmpty)
                    Expanded(
                      child: ResponsiveText(
                        text: title,
                        type: AppTextType.cardTitle,
                      ),
                    ),

                  ?trailing,
                ],
              ),

              SizedBox(
                height: width < 600
                    ? AppSpacing.mobileMediumSpace
                    : width < 1024
                    ? AppSpacing.tabletMediumSpace
                    : AppSpacing.webMediumSpace,
              ),
            ],

            // Card content
            child,
          ],
        ),
      ),
    );
  }
}
