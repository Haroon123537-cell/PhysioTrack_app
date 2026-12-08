// ignore: duplicate_ignore
// ignore: file_names
// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_spacing.dart';
import 'app_text_style.dart';

class AppButtonTheme {
  AppButtonTheme._();

  // ============================================
  // RESPONSIVE HORIZONTAL PADDING
  // ============================================

  static double horizontalPaddingForWidth(double width) {
    if (width < 600) {
      return AppSpacing.mobileLargeSpace;
    } else if (width < 1024) {
      return AppSpacing.tabletLargeSpace;
    } else {
      return AppSpacing.webLargeSpace;
    }
  }

  // ============================================
  // COMMON BUTTON SETTINGS
  // ============================================

  static const MaterialTapTargetSize _tapTarget = MaterialTapTargetSize.padded;

  static RoundedRectangleBorder _buttonShape() {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.buttonBorderRadius),
    );
  }

  // ============================================
  // 1. PRIMARY BUTTON
  // Teal background with white text
  // ============================================

  static ButtonStyle primary({
    double height = AppDimensions.largeButtonHeight,
    required double horizontalPadding,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.surfaceColor,

      textStyle: CommonTextStyles.button,

      minimumSize: Size(0, height),

      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),

      shape: _buttonShape(),
      elevation: 0,
      tapTargetSize: _tapTarget,
    );
  }

  // ============================================
  // 2. SECONDARY BUTTON
  // Mint background with teal border
  // ============================================

  static ButtonStyle secondary({
    double height = AppDimensions.mediumButtonHeight,
    required double horizontalPadding,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.backgroundColor,
      foregroundColor: AppColors.primaryColor,

      textStyle: CommonTextStyles.button,

      minimumSize: Size(0, height),

      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),

      side: const BorderSide(color: AppColors.primaryColor, width: 1),

      shape: _buttonShape(),
      elevation: 0,
      tapTargetSize: _tapTarget,
    );
  }

  // ============================================
  // 3. TEXT BUTTON
  // Transparent background with blue text
  // ============================================

  static ButtonStyle text({
    double height = AppDimensions.smallButtonHeight,
    required double horizontalPadding,
  }) {
    return TextButton.styleFrom(
      foregroundColor: AppColors.secondaryColor,

      textStyle: CommonTextStyles.button,

      minimumSize: Size(0, height),

      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),

      shape: _buttonShape(),
      tapTargetSize: _tapTarget,
    );
  }

  // ============================================
  // 4. DESTRUCTIVE BUTTON
  // Red background with white text
  // ============================================

  static ButtonStyle destructive({
    double height = AppDimensions.largeButtonHeight,
    required double horizontalPadding,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
      foregroundColor: AppColors.surfaceColor,

      textStyle: CommonTextStyles.button,

      minimumSize: Size(0, height),

      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),

      shape: _buttonShape(),
      elevation: 0,
      tapTargetSize: _tapTarget,
    );
  }
}
