import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_avatar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_card.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/physio_dashboard_screen.dart';

//import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Entities/profile_entity.dart';
import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Entities/physio_profile_entity.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/change_pass_popup.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/profile_edit.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/Widgets/signout_confirmation_dialog.dart';
import 'package:physiotrack_app/features/Profile%20Management/State%20Management/profile_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/plan_screen.dart';
import 'package:provider/provider.dart';

class PhysioProfileScreen extends StatefulWidget {
  const PhysioProfileScreen({super.key});

  @override
  State<PhysioProfileScreen> createState() => _PhysioProfileScreenState();
}

class _PhysioProfileScreenState extends State<PhysioProfileScreen> {
  final ScrollController _scrolling = ScrollController();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController qualificationcontroller = TextEditingController();
  final TextEditingController specialcontroller = TextEditingController();

  bool isEditing = false;

  static const patientNavItems = [
    BottomNavItem(label: "Home", icon: Icons.home_outlined),
    BottomNavItem(label: "Plans", icon: Icons.assignment_outlined),
    BottomNavItem(label: "Library", icon: Icons.bar_chart_outlined),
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

  // Start editing profile
  void startEditing(PhysiotherapistProfileEntity profile) {
    nameController.text = profile.fullName;
    emailController.text = profile.email;
    phoneController.text = profile.phoneNumber;
    qualificationcontroller.text = profile.qualifications;
    specialcontroller.text = profile.specialization;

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
    final qualification = qualificationcontroller.text.trim();
    final specialization = specialcontroller.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        qualification.isEmpty ||
        specialization.isEmpty) {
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

    final currentProfile = provider.profile as PhysiotherapistProfileEntity;

    final updatedProfile = PhysiotherapistProfileEntity(
      userId: currentProfile.userId,
      fullName: name,
      email: email,
      phoneNumber: phone,
      profilePicture: currentProfile.profilePicture,
      memberSince: currentProfile.memberSince,
      qualifications: qualification,
      specialization: specialization,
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
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    qualificationcontroller.dispose();
    specialcontroller.dispose();
    _scrolling.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final buttonpadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        title: ResponsiveText(
          text: "PhysioTrack",
          type: AppTextType.sectionHeading,
          customStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.primaryColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: AppColors.textColor,
                  size: AppDimensions.dashboardIconSize(width),
                ),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
      drawer: Drawer(),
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

          final profile = provider.profile as PhysiotherapistProfileEntity;

          return SafeArea(
            child: Scrollbar(
              controller: _scrolling,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrolling,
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
                        text: "View and manage your professional information",
                        type: AppTextType.smallBody,
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileMediumSpace,
                        tablet: AppSpacing.tabletMediumSpace,
                        web: AppSpacing.webMediumSpace,
                      ),

                      // Physiotherapist Profile Card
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
                                    // Physiotherapist Name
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

                                    // Role
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ResponsiveText(
                                          text: "Physiotherapist",
                                          type: AppTextType.label,
                                          customStyle: CommonTextStyles.label
                                              .copyWith(
                                                color: AppColors.textColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    // Active Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffe2fbee),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.circle,
                                            color: AppColors.secondaryColor,
                                            size:
                                                AppDimensions.smallActionIconSize(
                                                  MediaQuery.sizeOf(context)
                                                      .width,
                                                ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: ResponsiveText(
                                              text: "Active",
                                              type: AppTextType.smallBody,
                                              customStyle: const TextStyle(
                                                color: AppColors.secondaryColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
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

                      // Professional Information
                      ProfileCard(
                        child: isEditing
                            ? ProfileEdit(
                                nameController: nameController,
                                emailController: emailController,
                                phoneController: phoneController,
                                qualificationcontroller:
                                    qualificationcontroller,
                                specialcontroller: specialcontroller,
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

                                  const Divider(
                                    color: AppColors.borderColor,
                                    thickness: 0.7,
                                    height: 20,
                                  ),

                                  // Qualification
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.school_outlined,
                                        color: AppColors.secondaryColor,
                                        size: AppDimensions.dashboardIconSize(
                                          width,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 4,
                                        child: ResponsiveText(
                                          text: "Qualification",
                                          type: AppTextType.label,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ResponsiveText(
                                          text: profile.qualifications,
                                          type: AppTextType.smallBody,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Divider(
                                    color: AppColors.borderColor,
                                    thickness: 0.7,
                                    height: 20,
                                  ),

                                  // Specialization
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.layers_outlined,
                                        color: AppColors.secondaryColor,
                                        size: AppDimensions.dashboardIconSize(
                                          width,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 4,
                                        child: ResponsiveText(
                                          text: "Specialization",
                                          type: AppTextType.label,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ResponsiveText(
                                          text: profile.specialization,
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
                        child: Column(
                          children: [
                            // Change Password
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              minLeadingWidth: 0,
                              leading: Icon(
                                Icons.key_outlined,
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

                              // Change password functionality will be added later.
                            ),

                            const Divider(
                              color: AppColors.borderColor,
                              thickness: 0.7,
                              height: 1,
                            ),

                            // Edit Profile
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              minLeadingWidth: 0,
                              leading: Icon(
                                isEditing ? Icons.close : Icons.edit_outlined,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.dashboardIconSize(
                                  MediaQuery.sizeOf(context).width,
                                ),
                              ),
                              title: ResponsiveText(
                                text: isEditing
                                    ? "Cancel Editing"
                                    : "Edit Profile",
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
                              onTap: provider.isUpdating
                                  ? null
                                  : () {
                                      if (isEditing) {
                                        cancelEditing();
                                      } else {
                                        startEditing(profile);
                                      }
                                    },
                            ),
                          ],
                        ),
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileLargeSpace,
                        tablet: AppSpacing.tabletLargeSpace,
                        web: AppSpacing.webLargeSpace,
                      ),

                      // Log Out
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: AppButtonTheme.primary(
                            horizontalPadding: buttonpadding,
                          ),
                          onPressed: signOut,
                          child: Center(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.logout,
                                  color: AppColors.textfieldfilledColor,
                                  size: AppDimensions.dashboardIconSize(
                                    MediaQuery.sizeOf(context).width,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ResponsiveText(
                                  text: "Log Out",
                                  type: AppTextType.button,
                                  customStyle: CommonTextStyles.primaryButton,
                                ),
                              ],
                            ),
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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: ((context) => PlanScreen())),
            );
          } else if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: ((context) => PhysioDashboardScreen()),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: ((context) => PhysioProfileScreen())),
            );
          }
        },
      ),
    );
  }
}
