import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const SectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // Responsive spacing
    final double cardPadding;
    final double contentGap;
    final double iconPadding;

    if (width < 600) {
      cardPadding = AppSpacing.mobileLargeSpace;
      contentGap = AppSpacing.mobileSmallSpace;
      iconPadding = AppSpacing.mobileSmallSpace;
    } else if (width < 1024) {
      cardPadding = AppSpacing.tabletLargeSpace;
      contentGap = AppSpacing.tabletSmallSpace;
      iconPadding = AppSpacing.tabletSmallSpace;
    } else {
      cardPadding = AppSpacing.webLargeSpace;
      contentGap = AppSpacing.webSmallSpace;
      iconPadding = AppSpacing.webSmallSpace;
    }

    // Responsive section title typography
    final TextStyle titleStyle;

    if (width < 600) {
      titleStyle = MobileTextStyles.cardTitle;
    } else if (width < 1024) {
      titleStyle = TabletTextStyles.cardTitle;
    } else {
      titleStyle = WebTextStyles.cardTitle;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section heading
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(iconPadding),
                  decoration: const BoxDecoration(
                    color: AppColors.backgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryColor,
                    size: AppDimensions.inputIconSize(width),
                  ),
                ),

                SizedBox(width: contentGap),

                Expanded(child: Text(title, style: titleStyle)),

                ?trailing,
              ],
            ),

            SizedBox(height: contentGap),

            // Section content
            child,
          ],
        ),
      ),
    );
  }
}
