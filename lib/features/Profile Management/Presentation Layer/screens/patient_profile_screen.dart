//import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_avatar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/profile_card.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
//import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final ScrollController _scroll = ScrollController();

  static const patientNavItems = [
    BottomNavItem(label: "Home", icon: Icons.home_outlined),
    BottomNavItem(label: "My Plan", icon: Icons.assignment_outlined),
    BottomNavItem(label: "Progress", icon: Icons.bar_chart_outlined),
    BottomNavItem(label: "Profile", icon: Icons.person),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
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
      body: SafeArea(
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

                  // Patient Profile Card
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
                          // Profile Avatar
                          ProfileAvatar(onImageSelected: (imageBytes) {}),

                          // Horizontal spacing
                          ResponsiveGap(
                            mobile: AppSpacing.mobileMediumSpace,
                            tablet: AppSpacing.tabletLargeSpace,
                            web: AppSpacing.webLargeSpace,
                            axis: Axis.horizontal,
                          ),

                          // Patient Information
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Patient Name
                                ResponsiveText(
                                  text: "Ayesha Khan",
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
                                              color: AppColors.secondaryColor,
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
                                      size: AppDimensions.smallActionIconSize(
                                        MediaQuery.sizeOf(context).width,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: ResponsiveText(
                                        text: "Member since Oct 2026",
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

                  ProfileCard(
                    leadingIcon: Icons.person,
                    title: "Personal Information",
                    padding: const EdgeInsets.all(16),
                    trailing: TextButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        Icons.edit,
                        size: AppDimensions.buttonIconSize(
                          MediaQuery.sizeOf(context).width,
                        ),
                      ),
                      label: const Text("Edit"),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondaryColor,
                        backgroundColor: const Color(0xFFDDF7EF),
                        side: const BorderSide(color: AppColors.primaryColor),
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
                    child: Column(
                      children: [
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
                                text: "ayesha.khan@email.com",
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
                                text: "+92 300 1234567",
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
                            color: AppColors.textColor.withValues(alpha: 0.6),
                            size: AppDimensions.dashboardIconSize(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          onTap: () {
                            // Change password functionality will be added later.
                          },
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
                            color: AppColors.textColor.withValues(alpha: 0.6),
                            size: AppDimensions.dashboardIconSize(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          onTap: () {
                            // Download functionality will be added later.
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: AppButtonTheme.primary(
                        horizontalPadding: buttonpadding,
                      ),
                      onPressed: () {},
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
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        items: patientNavItems,
        selectedIndex: 3,
        onItemSelected: (index) {},
      ),
    );
  }
}
