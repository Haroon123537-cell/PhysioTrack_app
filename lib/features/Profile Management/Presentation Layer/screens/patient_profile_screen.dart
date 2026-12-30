import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_avatar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_card.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_notification_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';
import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Entities/profile_entity.dart';
import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Entities/patient_profile_entity.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/change_pass_popup.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/signout_confirmation_dialog.dart';
import 'package:physiotrack_app/features/Profile%20Management/State%20Management/profile_provider.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/profile_edit.dart';
import 'package:provider/provider.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final ScrollController _scroll = ScrollController();

  // Edit profile controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isEditing = false;

  static const patientNavItems = [
    BottomNavItem(label: "Home", icon: Icons.home_outlined),
    BottomNavItem(label: "My Plan", icon: Icons.assignment_outlined),
    BottomNavItem(label: "Progress", icon: Icons.bar_chart_outlined),
    BottomNavItem(label: "Profile", icon: Icons.person),
  ];
  void openChangePassword() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangePassPopup(
        onUpdate: (currentPassword, newPassword) async {
          final authProvider = context.read<AuthProvider>();

          return await authProvider.changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
        },
      ),
    );
  }

  Future<void> signOut() async {
    // Show confirmation dialog
    final confirmed = await SignOutConfirmationDialog.show(context);

    if (confirmed != true || !mounted) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF00A889)),
      ),
    );

    // Call existing AuthProvider
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.logoutUser();

    if (!mounted) return;

    // Close loading indicator
    Navigator.pop(context);

    if (success) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Sign out failed.'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = FirebaseAuth.instance.currentUser?.uid;

      if (userId != null) {
        context.read<ProfileProvider>().loadProfile(userId);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Start editing profile
  void startEditing(ProfileEntity profile) {
    nameController.text = profile.fullName;
    emailController.text = profile.email;
    phoneController.text = profile.phoneNumber;

    setState(() {
      isEditing = true;
    });
  }

  // Cancel editing
  void cancelEditing() {
    setState(() {
      isEditing = false;
    });
  }

  // Save updated profile
  Future<void> saveProfile(ProfileProvider provider) async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || email.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    final currentProfile = provider.profile!;

    final updatedProfile = PatientProfileEntity(
      userId: currentProfile.userId,
      fullName: name,
      email: email,
      phoneNumber: phone,
      profilePicture: currentProfile.profilePicture,
      memberSince: currentProfile.memberSince,
    );

    final success = await provider.updateProfile(updatedProfile);

    if (!mounted) return;

    if (success) {
      setState(() {
        isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Profile update failed.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        title: Image.asset('assets/images/green_wellness_logo.png', height: 50),
        centerTitle: true,
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: AppColors.textColor,
                  size: AppDimensions.dashboardIconSize(
                    MediaQuery.sizeOf(context).width,
                  ),
                ),
                onPressed: () {
                  AppRoutes.toNotifications(
                    context,
                    builder: (context) => const PatientNotificationScreen(),
                  );
                },
              ),
            ],
          ),
          SizedBox(width: 12),
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(child: Text(provider.errorMessage!));
          }

          if (provider.profile == null) {
            return const Center(child: Text("Information not found"));
          }

          final profile = provider.profile!;

          return SafeArea(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveGap(
                        mobile: AppSpacing.mobileSmallSpace,
                        tablet: AppSpacing.tabletSmallSpace,
                        web: AppSpacing.webSmallSpace,
                      ),

                      ResponsiveText(
                        text: "My Profile",
                        type: AppTextType.sectionHeading,
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileVerySmallSpace,
                        tablet: AppSpacing.tabletVerySmallSpace,
                        web: AppSpacing.webVerySmallSpace,
                      ),

                      ResponsiveText(
                        text: "View and update your personal information",
                        type: AppTextType.smallBody,
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileMediumSpace,
                        tablet: AppSpacing.tabletMediumSpace,
                        web: AppSpacing.webMediumSpace,
                      ),

                      // Patient Profile Header
                      SizedBox(
                        width: double.infinity,
                        child: ProfileCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ProfileAvatar(onImageSelected: (imageBytes) {}),

                              ResponsiveGap(
                                mobile: AppSpacing.mobileMediumSpace,
                                tablet: AppSpacing.tabletLargeSpace,
                                web: AppSpacing.webLargeSpace,
                                axis: Axis.horizontal,
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Patient Name
                                    ResponsiveText(
                                      text: profile.fullName,
                                      type: AppTextType.cardTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    // Patient Role Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDDF7EF),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.person_outline,
                                            color: AppColors.secondaryColor,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          ResponsiveText(
                                            text: "Patient",
                                            type: AppTextType.label,
                                            customStyle: CommonTextStyles.label
                                                .copyWith(
                                                  color:
                                                      AppColors.secondaryColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    // Membership Date
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.calendar_month_outlined,
                                          color: AppColors.textColor,
                                          size:
                                              AppDimensions.smallActionIconSize(
                                                MediaQuery.sizeOf(context)
                                                    .width,
                                              ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: ResponsiveText(
                                            text:
                                                "Member since ${profile.memberSince != null ? '${profile.memberSince!.day}/${profile.memberSince!.month}/${profile.memberSince!.year}' : 'N/A'}",
                                            type: AppTextType.smallBody,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileMediumSpace,
                        tablet: AppSpacing.tabletMediumSpace,
                        web: AppSpacing.webMediumSpace,
                      ),

                      // Personal Information
                      ProfileCard(
                        leadingIcon: Icons.person,
                        title: "Personal Information",
                        padding: const EdgeInsets.all(16),
                        trailing: TextButton.icon(
                          onPressed: provider.isUpdating
                              ? null
                              : () {
                                  if (isEditing) {
                                    cancelEditing();
                                  } else {
                                    startEditing(profile);
                                  }
                                },
                          icon: Icon(
                            isEditing ? Icons.close : Icons.edit,
                            size: AppDimensions.buttonIconSize(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          label: Text(isEditing ? "Cancel" : "Edit"),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondaryColor,
                            backgroundColor: const Color(0xFFDDF7EF),
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 13,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            textStyle: CommonTextStyles.button,
                          ),
                        ),
                        child: isEditing
                            ? ProfileEdit(
                                nameController: nameController,
                                emailController: emailController,
                                phoneController: phoneController,
                                onSave: () => saveProfile(provider),
                                isUpdating: provider.isUpdating,
                              )
                            : Column(
                                children: [
                                  // Email Address
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.email_outlined,
                                        color: AppColors.secondaryColor,
                                        size: AppDimensions.dashboardIconSize(
                                          MediaQuery.sizeOf(context).width,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 4,
                                        child: ResponsiveText(
                                          text: "Email Address",
                                          type: AppTextType.label,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ResponsiveText(
                                          text: profile.email,
                                          type: AppTextType.smallBody,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Divider(
                                    color: AppColors.borderColor,
                                    height: 20,
                                    thickness: 0.7,
                                  ),

                                  // Phone Number
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phone_outlined,
                                        color: AppColors.secondaryColor,
                                        size: AppDimensions.dashboardIconSize(
                                          MediaQuery.sizeOf(context).width,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 4,
                                        child: ResponsiveText(
                                          text: "Phone Number",
                                          type: AppTextType.label,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ResponsiveText(
                                          text: profile.phoneNumber,
                                          type: AppTextType.smallBody,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileMediumSpace,
                        tablet: AppSpacing.tabletMediumSpace,
                        web: AppSpacing.webMediumSpace,
                      ),

                      // Account Settings
                      ProfileCard(
                        leadingIcon: Icons.settings_outlined,
                        title: "Account Settings",
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          children: [
                            // Change Password
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              minLeadingWidth: 0,
                              leading: Icon(
                                Icons.lock_outline,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.dashboardIconSize(
                                  MediaQuery.sizeOf(context).width,
                                ),
                              ),
                              title: ResponsiveText(
                                text: "Change Password",
                                type: AppTextType.label,
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                color: AppColors.textColor.withValues(
                                  alpha: 0.6,
                                ),
                                size: AppDimensions.dashboardIconSize(
                                  MediaQuery.sizeOf(context).width,
                                ),
                              ),
                              onTap: openChangePassword,
                            ),

                            const Divider(
                              color: AppColors.borderColor,
                              thickness: 0.7,
                              height: 1,
                            ),

                            // Download My Data
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              minLeadingWidth: 0,
                              leading: Icon(
                                Icons.download_outlined,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.dashboardIconSize(
                                  MediaQuery.sizeOf(context).width,
                                ),
                              ),
                              title: ResponsiveText(
                                text: "Download My Data",
                                type: AppTextType.label,
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                color: AppColors.textColor.withValues(
                                  alpha: 0.6,
                                ),
                                size: AppDimensions.dashboardIconSize(
                                  MediaQuery.sizeOf(context).width,
                                ),
                              ),

                              // Download functionality will be added later.
                            ),
                          ],
                        ),
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileLargeSpace,
                        tablet: AppSpacing.tabletLargeSpace,
                        web: AppSpacing.webLargeSpace,
                      ),

                      // Sign Out
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: AppButtonTheme.primary(
                            horizontalPadding: buttonPadding,
                          ),
                          onPressed: signOut,
                          child: ResponsiveText(
                            text: "Sign Out",
                            type: AppTextType.button,
                            customStyle: CommonTextStyles.primaryButton,
                          ),
                        ),
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileLargeSpace,
                        tablet: AppSpacing.tabletLargeSpace,
                        web: AppSpacing.webLargeSpace,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        items: patientNavItems,
        selectedIndex: 3,
        onItemSelected: (index) {
          if (index == 1) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_plan_screen',
              (route) => false,
            );
          } else if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_home_screen',
              (route) => false,
            );
          } else if (index == 3) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_profile',
              (route) => false,
            );
          }
        },
      ),
    );
  }
}
