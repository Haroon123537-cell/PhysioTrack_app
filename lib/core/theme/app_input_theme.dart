import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

//import 'app_text_style.dart';

class AppInputTheme {
  AppInputTheme._();

  static final InputDecorationThemeData theme = InputDecorationThemeData(
    // Input background
    filled: true,
    fillColor: AppColors.textfieldfilledColor,

    // Input text and hint styles
    hintStyle: CommonTextStyles.body.copyWith(
      color: AppColors.textColor.withValues(alpha: 0.6),
      fontSize: CommonTextStyles.body.fontSize,
      fontFamily: CommonTextStyles.body.fontFamily,
      fontWeight: CommonTextStyles.body.fontWeight,
      letterSpacing: CommonTextStyles.body.letterSpacing,
      height: CommonTextStyles.body.height,
    ),

    labelStyle: CommonTextStyles.body,

    floatingLabelStyle: CommonTextStyles.body.copyWith(
      color: AppColors.primaryColor,
    ),

    // Input content spacing
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

    // Minimum input height
    constraints: const BoxConstraints(minHeight: AppDimensions.inputHeight),

    // Normal border
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: AppColors.borderColor,
        width: AppDimensions.inputBorderWidth,
      ),
    ),

    // Enabled border
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: AppColors.borderColor,
        width: AppDimensions.inputBorderWidth,
      ),
    ),

    // Focused border
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: AppColors.primaryColor,
        width: AppDimensions.focusedBorderWidth,
      ),
    ),

    // Error border
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: Colors.red,
        width: AppDimensions.inputBorderWidth,
      ),
    ),

    // Focused error border
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: Colors.red,
        width: AppDimensions.focusedBorderWidth,
      ),
    ),

    // Disabled border
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.inputBorderRadius),
      borderSide: const BorderSide(
        color: AppColors.borderColor,
        width: AppDimensions.inputBorderWidth,
      ),
    ),

    // Error message style
    errorStyle: const TextStyle(fontSize: 12, color: Colors.red),

    errorMaxLines: 2,
  );
}
