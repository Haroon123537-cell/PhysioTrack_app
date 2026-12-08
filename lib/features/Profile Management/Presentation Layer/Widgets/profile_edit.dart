import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';

class ProfileEdit extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController? qualificationcontroller;
  final TextEditingController? specialcontroller;

  final VoidCallback onSave;
  final bool isUpdating;

  const ProfileEdit({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    this.qualificationcontroller,
    this.specialcontroller,
    required this.onSave,
    this.isUpdating = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Column(
      children: [
        // Full Name
        TextField(
          controller: nameController,
          keyboardType: TextInputType.name,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(
              Icons.person_outline,
              color: AppColors.secondaryColor,
            ),
          ),
        ),

        ResponsiveGap(
          mobile: AppSpacing.mobileMediumSpace,
          tablet: AppSpacing.tabletMediumSpace,
          web: AppSpacing.webMediumSpace,
        ),

        // Email Address
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            prefixIcon: Icon(
              Icons.email_outlined,
              color: AppColors.secondaryColor,
            ),
          ),
        ),

        ResponsiveGap(
          mobile: AppSpacing.mobileMediumSpace,
          tablet: AppSpacing.tabletMediumSpace,
          web: AppSpacing.webMediumSpace,
        ),

        // Phone Number
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            prefixIcon: Icon(
              Icons.phone_outlined,
              color: AppColors.secondaryColor,
            ),
          ),
        ),

        // Qualification (Optional)
        if (qualificationcontroller != null) ...[
          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),

          TextField(
            controller: qualificationcontroller,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'Qualification',
              prefixIcon: Icon(
                Icons.school_outlined,
                color: AppColors.secondaryColor,
              ),
            ),
          ),
        ],

        // Specialization (Optional)
        if (specialcontroller != null) ...[
          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),

          TextField(
            controller: specialcontroller,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'Specialization',
              prefixIcon: Icon(
                Icons.layers_outlined,
                color: AppColors.secondaryColor,
              ),
            ),
          ),
        ],

        ResponsiveGap(
          mobile: AppSpacing.mobileLargeSpace,
          tablet: AppSpacing.tabletLargeSpace,
          web: AppSpacing.webLargeSpace,
        ),

        // Save Changes
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: AppButtonTheme.primary(horizontalPadding: buttonPadding),
            onPressed: isUpdating ? null : onSave,
            child: isUpdating
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : ResponsiveText(
                    text: 'Save Changes',
                    type: AppTextType.button,
                    customStyle: CommonTextStyles.primaryButton,
                  ),
          ),
        ),
      ],
    );
  }
}
