import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppCardTheme {
  AppCardTheme._();

  static const CardThemeData theme = CardThemeData(
    // Card background
    color: AppColors.surfaceColor,

    // No extra tint
    surfaceTintColor: Colors.transparent,

    // Subtle shadow (approximately 10% opacity)
    shadowColor: Color(0x1A000000),
    elevation: 2,

    // Parent layout controls spacing
    margin: EdgeInsets.zero,

    // Rounded card corners
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),

      // Subtle border
      side: BorderSide(color: AppColors.borderColor, width: 0.7),
    ),

    // Clip child content inside rounded corners
    clipBehavior: Clip.antiAlias,
  );
}
