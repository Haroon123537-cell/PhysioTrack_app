import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

// =====================================================
// PRIVATE TEXT STYLE FACTORY
// =====================================================

class _TextStyleFactory {
  _TextStyleFactory._();

  // Poppins for headings and titles
  static TextStyle poppins({
    required double size,
    required FontWeight weight,
    double height = 1.3,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: AppColors.textColor,
      letterSpacing: 0,
      height: height,
    );
  }

  // Primary button text
  // Primary button text

  // Inter for normal application text
  static TextStyle inter({
    required double size,
    required FontWeight weight,
    double letterSpacing = 0.1,
    double height = 1.5,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: AppColors.textColor,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}

// =====================================================
// COMMON TEXT STYLES
// Same size across Mobile, Tablet and Web
// =====================================================

class CommonTextStyles {
  CommonTextStyles._();

  // Normal paragraphs and instructions
  static final TextStyle body = _TextStyleFactory.inter(
    size: 16,
    weight: FontWeight.w400,
  );

  // Primary button text (Create Account, Login, Submit)
  static final TextStyle primaryButton = _TextStyleFactory.poppins(
    size: 14,
    weight: FontWeight.w700,
    height: 1.1,
  ).copyWith(color: AppColors.buttonTextColor);

  // Supporting descriptions
  static final TextStyle smallBody = _TextStyleFactory.inter(
    size: 14,
    weight: FontWeight.w400,
    height: 1.45,
  );

  // Form labels and field labels
  static final TextStyle label = _TextStyleFactory.inter(
    size: 14,
    weight: FontWeight.w500,
    height: 1.4,
  );

  // Dates, chart labels and secondary information
  static final TextStyle caption = _TextStyleFactory.inter(
    size: 12,
    weight: FontWeight.w400,
    height: 1.35,
  );

  // Button text
  static final TextStyle button = _TextStyleFactory.inter(
    size: 14,
    weight: FontWeight.w600,
    height: 1.1,
  );

  // Bottom navigation labels
  static final TextStyle navigation = _TextStyleFactory.inter(
    size: 14,
    weight: FontWeight.w500,
    height: 1.3,
  );
}

// =====================================================
// MOBILE TYPOGRAPHY
// Width: Below 600px
// =====================================================

class MobileTextStyles {
  MobileTextStyles._();

  static final TextStyle mainHeading = _TextStyleFactory.poppins(
    size: 20,
    weight: FontWeight.w700,
    height: 1.3,
  );

  static final TextStyle sectionHeading = _TextStyleFactory.poppins(
    size: 16,
    weight: FontWeight.w600,
    height: 1.4,
  );

  static final TextStyle cardTitle = _TextStyleFactory.poppins(
    size: 16,
    weight: FontWeight.w600,
    height: 1.35,
  );

  static final TextStyle body = CommonTextStyles.body;
  static final TextStyle smallBody = CommonTextStyles.smallBody;
  static final TextStyle label = CommonTextStyles.label;
  static final TextStyle caption = CommonTextStyles.caption;
  static final TextStyle button = CommonTextStyles.button;
  static final TextStyle navigation = CommonTextStyles.navigation;

  static final TextStyle status = _TextStyleFactory.inter(
    size: 12,
    weight: FontWeight.w600,
    height: 1.2,
  );

  static final TextStyle statistics = _TextStyleFactory.inter(
    size: 28,
    weight: FontWeight.w700,
    height: 1.15,
  );

  // Backward compatibility with your previous code
  static final TextStyle subHeading = sectionHeading;
}

// =====================================================
// TABLET TYPOGRAPHY
// Width: 600px - 1023px
// =====================================================

class TabletTextStyles {
  TabletTextStyles._();

  static final TextStyle mainHeading = _TextStyleFactory.poppins(
    size: 24,
    weight: FontWeight.w700,
    height: 1.3,
  );

  static final TextStyle sectionHeading = _TextStyleFactory.poppins(
    size: 18,
    weight: FontWeight.w600,
    height: 1.4,
  );

  static final TextStyle cardTitle = _TextStyleFactory.poppins(
    size: 16,
    weight: FontWeight.w600,
    height: 1.35,
  );

  static final TextStyle body = CommonTextStyles.body;
  static final TextStyle smallBody = CommonTextStyles.smallBody;
  static final TextStyle label = CommonTextStyles.label;
  static final TextStyle caption = CommonTextStyles.caption;
  static final TextStyle button = CommonTextStyles.button;
  static final TextStyle navigation = CommonTextStyles.navigation;

  static final TextStyle status = _TextStyleFactory.inter(
    size: 13,
    weight: FontWeight.w600,
    height: 1.2,
  );

  static final TextStyle statistics = _TextStyleFactory.inter(
    size: 30,
    weight: FontWeight.w700,
    height: 1.15,
  );

  // Backward compatibility with your previous code
  static final TextStyle subHeading = sectionHeading;
}

// =====================================================
// WEB TYPOGRAPHY
// Width: 1024px and above
// =====================================================

class WebTextStyles {
  WebTextStyles._();

  static final TextStyle mainHeading = _TextStyleFactory.poppins(
    size: 28,
    weight: FontWeight.w700,
    height: 1.3,
  );

  static final TextStyle sectionHeading = _TextStyleFactory.poppins(
    size: 20,
    weight: FontWeight.w600,
    height: 1.4,
  );

  static final TextStyle cardTitle = _TextStyleFactory.poppins(
    size: 18,
    weight: FontWeight.w600,
    height: 1.35,
  );

  static final TextStyle body = CommonTextStyles.body;
  static final TextStyle smallBody = CommonTextStyles.smallBody;
  static final TextStyle label = CommonTextStyles.label;
  static final TextStyle caption = CommonTextStyles.caption;
  static final TextStyle button = CommonTextStyles.button;
  static final TextStyle navigation = CommonTextStyles.navigation;

  static final TextStyle status = _TextStyleFactory.inter(
    size: 14,
    weight: FontWeight.w600,
    height: 1.2,
  );

  static final TextStyle statistics = _TextStyleFactory.inter(
    size: 32,
    weight: FontWeight.w700,
    height: 1.15,
  );

  // Backward compatibility with your previous code
  static final TextStyle subHeading = sectionHeading;
}
