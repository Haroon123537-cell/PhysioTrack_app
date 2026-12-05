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

class PhysioProfileScreen extends StatefulWidget {
  const PhysioProfileScreen({super.key});

  @override
  State<PhysioProfileScreen> createState() => _PhysioProfileScreenState();
}

class _PhysioProfileScreenState extends State<PhysioProfileScreen> {
  final ScrollController _scrolling = ScrollController();

  static const patientNavItems = [
    BottomNavItem(label: "Home", icon: Icons.home_outlined),
    BottomNavItem(label: "Plans", icon: Icons.assignment_outlined),
    BottomNavItem(label: "Library", icon: Icons.bar_chart_outlined),
    BottomNavItem(label: "Profile", icon: Icons.person),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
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
      body: SafeArea(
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
                                // Physiotheraphist Name
                                ResponsiveText(
                                  text: "Dr. Haroon Rafi",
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
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ResponsiveText(
                                      text: "Physiotheraphist",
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

                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Color(0xffe2fbee),
                                    borderRadius: BorderRadius.circular(20),
                                  ),

                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        color: AppColors.secondaryColor,
                                        size: AppDimensions.smallActionIconSize(
                                          MediaQuery.sizeOf(context).width,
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

                  ProfileCard(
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
                                text: "haroonrafi@email.com",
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
                                text: "+92 335 0623194",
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
                        Row(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              color: AppColors.secondaryColor,
                              size: AppDimensions.dashboardIconSize(width),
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
                                text: "DPT",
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
                        Row(
                          children: [
                            Icon(
                              Icons.layers_outlined,
                              color: AppColors.secondaryColor,
                              size: AppDimensions.dashboardIconSize(width),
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
                                text: "MusculoSkeletal Rehabilition",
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
                            Icons.edit_outlined,
                            color: AppColors.secondaryColor,
                            size: AppDimensions.dashboardIconSize(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          title: ResponsiveText(
                            text: "Edit Profile",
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
                      child: Row(
                        children: [
                          Icon(
                            Icons.logout,
                            color: AppColors.textfieldfilledColor,
                            size: AppDimensions.dashboardIconSize(
                              MediaQuery.sizeOf(context).width,
                            ),
                          ),
                          SizedBox(width: 8),
                          ResponsiveText(
                            text: "Log Out",
                            type: AppTextType.button,
                            customStyle: CommonTextStyles.primaryButton,
                          ),
                        ],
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
