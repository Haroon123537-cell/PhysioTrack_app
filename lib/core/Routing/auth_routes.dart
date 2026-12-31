import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

class AppRoutes {
  AppRoutes._();

  // Navigation duration
  static const Duration navigationDuration = Duration(seconds: 2);

  // ==========================================
  // 1. LOGIN TO REGISTRATION
  // ==========================================

  static Future<void> toRegistration(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  // ==========================================
  // 2. LOGIN TO FORGOT PASSWORD
  // ==========================================

  static Future<void> toForgotPassword(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  static Future<void> toNotifications(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  static Future<void> toHome(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  static Future<void> toAssignPlan(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  static Future<void> toPlan(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  // ==========================================
  // 3. REGISTRATION / FORGOT PASSWORD TO LOGIN
  // ==========================================

  static Future<void> toLogin(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder, replaceCurrent: true);
  }

  static Future<void> tonotify(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder, replaceCurrent: true);
  }

  static Future<void> toPatientDetails(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  static Future<void> toAssign(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }

  // ==========================================
  // 4. REUSABLE NAVIGATION WITH LOADING
  // ==========================================

  static Future<void> _navigateWithLoading(
    BuildContext context, {
    required WidgetBuilder builder,
    bool replaceCurrent = false,
  }) async {
    if (!context.mounted) return;

    // Display loading overlay
    showGeneralDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      transitionDuration: const Duration(milliseconds: 250),

      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final width = MediaQuery.sizeOf(dialogContext).width;

        return SafeArea(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width < 600 ? 20 : 32,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: width < 600 ? width * 0.85 : 320,
                    ),
                    child: Card(
                      color: AppColors.surfaceColor,
                      surfaceTintColor: Colors.transparent,
                      shadowColor: const Color(0x1A000000),
                      elevation: 2,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: AppColors.borderColor,
                          width: 0.7,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: EdgeInsets.all(width < 600 ? 20 : 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primaryColor,
                              strokeWidth: 3,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),

                            const ResponsiveText(
                              text: 'Please wait...',
                              type: AppTextType.cardTitle,
                              textAlign: TextAlign.center,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            const ResponsiveText(
                              text: 'Opening your screen',
                              type: AppTextType.smallBody,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },

      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );

    // Keep loading indicator visible for 2 seconds
    await Future.delayed(navigationDuration);

    if (!context.mounted) return;

    // Close loading overlay
    Navigator.of(context, rootNavigator: true).pop();

    if (!context.mounted) return;

    // Navigate to destination
    final navigator = Navigator.of(context);

    final route = MaterialPageRoute(builder: builder);

    if (replaceCurrent) {
      navigator.pushReplacement(route);
    } else {
      navigator.push(route);
    }
  }

  // ==========================================
  // 5. PASSWORD RESET COMPLETION
  // ==========================================

  static Future<void> toPasswordResetCompletion(
    BuildContext context, {
    required WidgetBuilder builder,
  }) async {
    await _navigateWithLoading(context, builder: builder);
  }
}
