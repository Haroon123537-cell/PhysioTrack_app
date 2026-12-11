import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Validators/auth_screen_validation.dart';

class ChangePassPopup extends StatefulWidget {
  final Future<bool> Function(String currentPassword, String newPassword)
  onUpdate;

  const ChangePassPopup({super.key, required this.onUpdate});

  @override
  State<ChangePassPopup> createState() => _ChangePassPopupState();
}

class _ChangePassPopupState extends State<ChangePassPopup> {
  final TextEditingController currentpass = TextEditingController();
  final TextEditingController newpass = TextEditingController();
  final TextEditingController renamenewpass = TextEditingController();

  final GlobalKey<FormState> _globalKey = GlobalKey<FormState>();

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;
  bool isUpdating = false;

  @override
  void dispose() {
    currentpass.dispose();
    newpass.dispose();
    renamenewpass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width < 600
        ? AppSpacing.mobileMediumSpace
        : width < 1024
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    final smallGap = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    final verySmallGap = width < 600
        ? AppSpacing.mobileVerySmallSpace
        : width < 1024
        ? AppSpacing.tabletVerySmallSpace
        : AppSpacing.webVerySmallSpace;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Form(
            key: _globalKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dialog heading
                  Center(
                    child: ResponsiveText(
                      text: 'Change Password',
                      type: AppTextType.sectionHeading,
                    ),
                  ),

                  ResponsiveGap(
                    mobile: smallGap,
                    tablet: smallGap,
                    web: smallGap,
                  ),

                  // Current Password
                  ResponsiveText(
                    text: 'Current Password',
                    type: AppTextType.sectionHeading,
                  ),

                  ResponsiveGap(
                    mobile: verySmallGap,
                    tablet: verySmallGap,
                    web: verySmallGap,
                  ),

                  TextFormField(
                    controller: currentpass,
                    obscureText: obscureCurrent,
                    decoration: InputDecoration(
                      hintText: 'Current Password',
                      hintStyle: CommonTextStyles.smallBody,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureCurrent = !obscureCurrent;
                          });
                        },
                        icon: Icon(
                          obscureCurrent
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: AuthFormValidators.validateLoginPassword,
                  ),

                  ResponsiveGap(
                    mobile: smallGap,
                    tablet: smallGap,
                    web: smallGap,
                  ),

                  // New Password
                  ResponsiveText(
                    text: 'New Password',
                    type: AppTextType.sectionHeading,
                  ),

                  ResponsiveGap(
                    mobile: verySmallGap,
                    tablet: verySmallGap,
                    web: verySmallGap,
                  ),

                  TextFormField(
                    controller: newpass,
                    obscureText: obscureNew,
                    decoration: InputDecoration(
                      hintText: 'New Password',
                      hintStyle: CommonTextStyles.smallBody,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureNew = !obscureNew;
                          });
                        },
                        icon: Icon(
                          obscureNew
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: AuthFormValidators.validateLoginPassword,
                  ),

                  ResponsiveGap(
                    mobile: smallGap,
                    tablet: smallGap,
                    web: smallGap,
                  ),

                  // Confirm New Password
                  ResponsiveText(
                    text: 'Confirm New Password',
                    type: AppTextType.sectionHeading,
                  ),

                  ResponsiveGap(
                    mobile: verySmallGap,
                    tablet: verySmallGap,
                    web: verySmallGap,
                  ),

                  TextFormField(
                    controller: renamenewpass,
                    obscureText: obscureConfirm,
                    decoration: InputDecoration(
                      hintText: 'Confirm New Password',
                      hintStyle: CommonTextStyles.smallBody,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureConfirm = !obscureConfirm;
                          });
                        },
                        icon: Icon(
                          obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your new password.';
                      }

                      if (value != newpass.text) {
                        return 'Passwords do not match.';
                      }

                      return null;
                    },
                  ),

                  ResponsiveGap(
                    mobile: smallGap,
                    tablet: smallGap,
                    web: smallGap,
                  ),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isUpdating
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.backgroundColor,
                            foregroundColor: AppColors.primaryColor,
                            side: BorderSide.none,
                            padding: EdgeInsets.symmetric(vertical: smallGap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: CommonTextStyles.button.copyWith(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: smallGap),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: isUpdating ? null : updatePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: smallGap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isUpdating
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Update Password',
                                  textAlign: TextAlign.center,
                                  style: CommonTextStyles.primaryButton,
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> updatePassword() async {
    if (!_globalKey.currentState!.validate()) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final success = await widget.onUpdate(
        currentpass.text.trim(),
        newpass.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully.')),
        );
      } else {
        setState(() {
          isUpdating = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to change password. Please try again.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }
}
