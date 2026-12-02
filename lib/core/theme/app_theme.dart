import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'app_colors.dart';
import 'app_input_theme.dart';
import 'app_card_theme.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData lightTheme = ThemeData(
    // Main application colours
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.backgroundColor,

    colorScheme: ColorScheme.light(
      primary: AppColors.primaryColor,
      onPrimary: AppColors.surfaceColor,
      secondary: AppColors.secondaryColor,
      surface: AppColors.surfaceColor,
      onSurface: AppColors.textColor,
      error: Colors.red,
    ),

    // Typography
    // Typography
    textTheme: TextTheme(
      headlineLarge: MobileTextStyles.mainHeading,
      titleLarge: MobileTextStyles.subHeading,
      bodyLarge: CommonTextStyles.body,
      bodyMedium: CommonTextStyles.body,
    ),

    // Button styles
    elevatedButtonTheme: ElevatedButtonThemeData(
      //style: AppButtonTheme.primary(),
    ),

    textButtonTheme: TextButtonThemeData(
      style: AppButtonTheme.text(
        horizontalPadding: AppSpacing.mobileLargeSpace,
      ),
    ),

    // Input fields
    inputDecorationTheme: AppInputTheme.theme,

    // Cards
    cardTheme: AppCardTheme.theme,
  );
}
