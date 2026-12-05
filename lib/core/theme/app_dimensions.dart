class AppDimensions {
  // Input Fields
  static const double inputHeight = 52.0;
  static const double inputBorderRadius = 12.0;
  static const double inputBorderWidth = 1.0;
  static const double focusedBorderWidth = 1.5;

  // Button Heights
  static const double largeButtonHeight = 48.0;
  static const double mediumButtonHeight = 44.0;
  static const double smallButtonHeight = 36.0;
  static const double buttonBorderRadius = 12.0;

  // Icon Sizes
  // ================= ICON SIZES =================

  // Bottom Navigation
  static double bottomNavIconSize(double width) {
    if (width < 600) return 22.0;
    if (width < 1024) return 22.0;
    return 24.0;
  }

  // Drawer
  static double drawerIconSize(double width) {
    if (width < 600) return 20.0;
    if (width < 1024) return 20.0;
    return 22.0;
  }

  // Button
  static double buttonIconSize(double width) {
    if (width < 600) return 18.0;
    if (width < 1024) return 18.0;
    return 20.0;
  }

  // Input
  static double inputIconSize(double width) {
    if (width < 600) return 18.0;
    if (width < 1024) return 18.0;
    return 20.0;
  }

  // Dashboard
  static double dashboardIconSize(double width) {
    if (width < 600) return 22.0;
    if (width < 1024) return 22.0;
    return 24.0;
  }

  // Small Action
  static double smallActionIconSize(double width) {
    if (width < 600) return 18.0;
    if (width < 1024) return 18.0;
    return 18.0;
  }

  //For circle avatar
  // Profile Avatar
  static double profileAvatarRadius(double width) {
    if (width < 600) return 36.0;
    if (width < 1024) return 44.0;
    return 52.0;
  }

  static double profileCameraButtonSize(double width) {
    if (width < 600) return 28.0;
    if (width < 1024) return 30.0;
    return 32.0;
  }

  static double profileCameraIconSize(double width) {
    if (width < 600) return 15.0;
    if (width < 1024) return 16.0;
    return 17.0;
  }
}
