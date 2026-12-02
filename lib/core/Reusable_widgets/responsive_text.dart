import 'package:flutter/material.dart';

import '../theme/app_text_style.dart';

// All supported text categories
enum AppTextType {
  mainHeading,
  sectionHeading,
  cardTitle,
  body,
  smallBody,
  label,
  caption,
  button,
  navigation,
  status,
  statistics,
}

class ResponsiveText extends StatelessWidget {
  final String text;
  final AppTextType type;

  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextStyle? customStyle;

  const ResponsiveText({
    super.key,
    required this.text,
    required this.type,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.customStyle,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    // Select typography according to screen width
    final TextStyle selectedStyle;

    if (customStyle != null) {
      selectedStyle = customStyle!;
    } else {
      switch (type) {
        case AppTextType.mainHeading:
          if (width < 600) {
            selectedStyle = MobileTextStyles.mainHeading;
          } else if (width < 1024) {
            selectedStyle = TabletTextStyles.mainHeading;
          } else {
            selectedStyle = WebTextStyles.mainHeading;
          }
          break;

        case AppTextType.sectionHeading:
          if (width < 600) {
            selectedStyle = MobileTextStyles.sectionHeading;
          } else if (width < 1024) {
            selectedStyle = TabletTextStyles.sectionHeading;
          } else {
            selectedStyle = WebTextStyles.sectionHeading;
          }
          break;

        case AppTextType.cardTitle:
          if (width < 600) {
            selectedStyle = MobileTextStyles.cardTitle;
          } else if (width < 1024) {
            selectedStyle = TabletTextStyles.cardTitle;
          } else {
            selectedStyle = WebTextStyles.cardTitle;
          }
          break;

        case AppTextType.body:
          selectedStyle = CommonTextStyles.body;
          break;

        case AppTextType.smallBody:
          selectedStyle = CommonTextStyles.smallBody;
          break;

        case AppTextType.label:
          selectedStyle = CommonTextStyles.label;
          break;

        case AppTextType.caption:
          selectedStyle = CommonTextStyles.caption;
          break;

        case AppTextType.button:
          selectedStyle = CommonTextStyles.button;
          break;

        case AppTextType.navigation:
          selectedStyle = CommonTextStyles.navigation;
          break;

        case AppTextType.status:
          if (width < 600) {
            selectedStyle = MobileTextStyles.status;
          } else if (width < 1024) {
            selectedStyle = TabletTextStyles.status;
          } else {
            selectedStyle = WebTextStyles.status;
          }
          break;

        case AppTextType.statistics:
          if (width < 600) {
            selectedStyle = MobileTextStyles.statistics;
          } else if (width < 1024) {
            selectedStyle = TabletTextStyles.statistics;
          } else {
            selectedStyle = WebTextStyles.statistics;
          }
          break;
      }
    }

    return Text(
      text,
      style: selectedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
