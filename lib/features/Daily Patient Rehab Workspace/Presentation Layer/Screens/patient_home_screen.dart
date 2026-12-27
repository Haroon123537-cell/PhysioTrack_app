import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_card_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_connection_request_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_user_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/connection_request_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/physiotherapist_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physios.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/send_connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Widgets/request_physio_popup.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/get_user_data.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/patient_profile_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/patient_plan_screen.dart';
import 'package:provider/provider.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  static const patientNavItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'Plans', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Progress', icon: Icons.bar_chart_outlined),
    BottomNavItem(label: 'Profile', icon: Icons.person),
  ];
  late final GetPhysiotherapists _getPhysiotherapists;
  String patientName = 'Patient';
  @override
  void initState() {
    super.initState();
    _loadPatientName();

    final dataSource = PhysiotherapistDataSource(
      firestore: FirebaseFirestore.instance,
    );

    final repository = PhysiotherapistRepositoryImpl(
      physiotherapistDataSource: dataSource,
    );

    _getPhysiotherapists = GetPhysiotherapists(repository);
  }

  Future<void> _loadPatientName() async {
    final getCurrentUser = context.read<GetCurrentUser>();

    final user = await getCurrentUser();

    if (!mounted) return;

    if (user != null) {
      setState(() {
        patientName = user.fullName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        centerTitle: true,
        title: Image.asset('assets/images/green_wellness_logo.png', height: 50),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none_outlined,
              size: AppDimensions.dashboardIconSize(width),
            ),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: Scrollbar(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  Row(
                    children: [
                      ResponsiveText(
                        text: 'Welcome, $patientName ',
                        type: AppTextType.mainHeading,
                      ),
                      const SizedBox(width: 8),
                      Image.asset(
                        'assets/images/hand_image.png',
                        width: AppDimensions.dashboardIconSize(
                          MediaQuery.of(context).size.width,
                        ),
                        height: AppDimensions.dashboardIconSize(
                          MediaQuery.of(context).size.width,
                        ),
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: "Let's stay consistent with your recovery",
                    type: AppTextType.body,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      color: AppCardTheme.theme.color,
                      surfaceTintColor: AppCardTheme.theme.surfaceTintColor,
                      elevation: AppCardTheme.theme.elevation,
                      shadowColor: AppCardTheme.theme.shadowColor,
                      margin: AppCardTheme.theme.margin,
                      shape: AppCardTheme.theme.shape,
                      clipBehavior: AppCardTheme.theme.clipBehavior,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                          vertical: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                        ),
                        child: Row(
                          children: [
                            // Physiotherapist Avatar
                            CircleAvatar(
                              radius: width < 600
                                  ? 24
                                  : width < 1024
                                  ? 28
                                  : 30,
                              backgroundColor: AppColors.backgroundColor,
                              child: Icon(
                                Icons.medical_services_outlined,
                                color: AppColors.primaryColor,
                                size: AppDimensions.dashboardIconSize(width),
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                              axis: Axis.horizontal,
                            ),

                            // Text Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ResponsiveText(
                                    text:
                                        'Get Connected with a Physiotherapist',
                                    type: AppTextType.sectionHeading,
                                  ),

                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                  ),
                                  ResponsiveText(
                                    text: 'Send a request to your physiotherapist to\nget a personalized rehabilitation plan.',
                                    type: AppTextType.smallBody,
                                  ),
                                ],
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                              axis: Axis.horizontal,
                            ),

                            // Request Physiotherapist Button
                            ElevatedButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => RequestPhysiotherapistPopup(
                                    getPhysiotherapists: _getPhysiotherapists,
                                    sendConnectionRequest: SendConnectionRequest(
                                      repository: ConnectionRequestRepositoryImpl(
                                        dataSource:
                                            FirestoreConnectionRequestDataSource(),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.person_add_alt_1,
                                size: 18,
                              ),
                              label: ResponsiveText(
                                text: 'Request\nPhysiotherapist',
                                type: AppTextType.button,
                                customStyle: TextStyle(
                                  color: AppColors.surfaceColor,
                                ),
                                textAlign: TextAlign.justify,
                              ),
                              style: AppButtonTheme.primary(
                                height: AppDimensions.mediumButtonHeight,
                                horizontalPadding:
                                    AppButtonTheme.horizontalPaddingForWidth(
                                      width,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: AppButtonTheme.primary(
                        horizontalPadding: buttonPadding,
                      ),
                      onPressed: () {},
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon((Icons.send_outlined)),
                          SizedBox(width: 10),
                          ResponsiveText(
                            text: "Send today's progress",
                            type: AppTextType.button,
                            customStyle: CommonTextStyles.primaryButton,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        items: patientNavItems,
        selectedIndex: 0,
        onItemSelected: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PatientPlanScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PatientProfileScreen(),
              ),
            );
          } else if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PatientHomeScreen(),
              ),
            );
          }
        },
      ),
    );
  }
}
