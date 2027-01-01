import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/connection_request_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Providers/physio_dashboard_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/notification_screen.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/patient_details_screen.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/dashboard_summary_card.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/patient_list_tiles.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/assign_new_plan_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/plan_screen.dart';
import 'package:provider/provider.dart';

class PhysioDashboardScreen extends StatefulWidget {
  const PhysioDashboardScreen({super.key});

  @override
  State<PhysioDashboardScreen> createState() => _PhysioDashboardScreenState();
}

class _PhysioDashboardScreenState extends State<PhysioDashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  int selectedFilter = 0;
  static const patientNavItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'Plans', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Library', icon: Icons.bar_chart_outlined),
    BottomNavItem(label: 'Profile', icon: Icons.person),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

      if (physiotherapistId != null) {
        context.read<RehabPlanProvider>().listenToPhysiotherapistPlans(
          physiotherapistId,
        );

        context
            .read<PatientActivityProvider>()
            .listenToPhysiotherapistPatientActivities(physiotherapistId);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && mounted) {
        // Listen to this physiotherapist's accepted patients.
        context.read<ConnectionRequestProvider>().listenToAcceptedPatients(
          user.uid,
        );

        // Listen to plans created by this physiotherapist.
        context.read<RehabPlanProvider>().listenToPhysiotherapistPlans(
          user.uid,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int calculateAge(DateTime dob) {
    final today = DateTime.now();

    int age = today.year - dob.year;

    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }

    return age;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final connectionProvider = context.watch<ConnectionRequestProvider>();
    final rehabPlanProvider = context.watch<RehabPlanProvider>();

    final acceptedPatients = connectionProvider.acceptedPatients;
    final totalPatients = acceptedPatients.length;
    final activityProvider = context.watch<PatientActivityProvider>();
    final dashboardProvider = context.watch<PhysioDashboardProvider>();

    // Count only active plans belonging to this physiotherapist.
    final activePlansCount = rehabPlanProvider.physiotherapistPlans
        .where((plan) => plan.status.toLowerCase() == 'active')
        .length;

    final buttonWidth = width < 600
        ? 155.0
        : width < 1024
        ? 200.0
        : 220.0;

    final buttonPadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: Image.asset('assets/images/wellness_logo.png', height: 50),

        actions: [
          IconButton(
            onPressed: () {
              AppRoutes.tonotify(
                context,
                builder: (_) => const NotificationScreen(),
              );
            },
            icon: Icon(Icons.notifications_none),
            color: AppColors.textColor,
            iconSize: AppDimensions.dashboardIconSize(
              MediaQuery.of(context).size.width,
            ),
          ),
          SizedBox(width: 12),

          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.backgroundColor,
            child: Icon(
              Icons.person,
              color: AppColors.primaryColor,
              size: AppDimensions.dashboardIconSize(width),
            ),
          ),
          SizedBox(width: 15),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Scrollbar(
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
                  ResponsiveText(
                    text: "Welcome,",
                    type: AppTextType.sectionHeading,
                    //customStyle: TextStyle(color: AppColors.textColor),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: "Dr. Muhammed Haroon !",
                    type: AppTextType.mainHeading,
                    //customStyle: TextStyle(color: AppColors.textColor),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: "Helping patients recover, one step at a time",
                    type: AppTextType.body,
                    customStyle: TextStyle(color: AppColors.textColor),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Total Patients',
                          value: totalPatients.toString(),
                          description: 'Your accepted patients',
                          icon: Icons.people_outline,
                          iconColor: const Color(0xFF008F70),
                          iconBackgroundColor: AppColors.primaryColor
                              .withValues(alpha: 0.1),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            hoverColor: AppColors.primaryColor.withValues(
                              alpha: 0.08,
                            ),
                            onTap: () {
                              AppRoutes.tonotify(
                                context,
                                builder: (_) => const PlanScreen(),
                              );
                            },
                            child: DashboardSummaryCard(
                              title: 'Active Plans',
                              value:
                                  rehabPlanProvider.physiotherapistPlansLoading
                                  ? '...'
                                  : rehabPlanProvider
                                            .physiotherapistPlansErrorMessage !=
                                        null
                                  ? '—'
                                  : activePlansCount.toString(),
                              description:
                                  'Rehabilitation plans currently in progress',
                              icon: Icons.assignment_outlined,
                              iconColor: AppColors.secondaryColor,
                              iconBackgroundColor: const Color(0xFFE2F2FA),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Card(
                    color: AppColors.surfaceColor,
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.mobileSmallSpace),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 90,

                        leading: Container(
                          height: 56,
                          width: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.monitor_heart_outlined,
                            color: AppColors.primaryColor,
                            size: 30,
                          ),
                        ),

                        title: ResponsiveText(
                          text: 'Overall Exercise Completion',
                          type: AppTextType.sectionHeading,
                        ),

                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ResponsiveText(
                              text:
                                  '${dashboardProvider.overallExerciseCompletion.round()}%',
                              type: AppTextType.mainHeading,
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileVerySmallSpace,
                              tablet: AppSpacing.tabletVerySmallSpace,
                              web: AppSpacing.webVerySmallSpace,
                            ),

                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value:
                                    dashboardProvider
                                        .overallExerciseCompletion /
                                    100,
                                minHeight: 10,
                                backgroundColor: AppColors.borderColor,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ResponsiveText(
                          text: 'Assigned Patients',
                          type: AppTextType.sectionHeading,
                        ),
                      ),
                      SizedBox(
                        width: buttonWidth,
                        child: ElevatedButton(
                          onPressed: () {
                            AppRoutes.tonotify(
                              context,
                              builder: (_) => const AssignNewPlanScreen(),
                            );
                          },
                          style: AppButtonTheme.secondary(
                            horizontalPadding: buttonPadding,
                          ),
                          child: ResponsiveText(
                            text: '+ Assign New plans',
                            type: AppTextType.body,
                            customStyle: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Builder(
                    builder: (context) {
                      final newPatientsCount = acceptedPatients.where((
                        request,
                      ) {
                        final acceptedAt = request.acceptedAt;

                        return acceptedAt == null ||
                            DateTime.now().difference(acceptedAt).inDays < 7;
                      }).length;

                      final existingPatientsCount =
                          acceptedPatients.length - newPatientsCount;

                      final labels = [
                        'All (${acceptedPatients.length})',
                        'Existing ($existingPatientsCount)',
                        'New ($newPatientsCount)',
                      ];

                      return Row(
                        children: List.generate(3, (index) {
                          final isSelected = selectedFilter == index;

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index == 2
                                    ? 0
                                    : AppSpacing.mobileVerySmallSpace,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setState(() {
                                    selectedFilter = index;
                                  });
                                },
                                child: Container(
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.surfaceColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.borderColor,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ResponsiveText(
                                        text: labels[index],
                                        type: AppTextType.body,
                                        customStyle: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (index == 2 &&
                                          newPatientsCount > 0) ...[
                                        const SizedBox(width: 5),
                                        Container(
                                          height: 8,
                                          width: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search patients by name..',
                        hintStyle: TextStyle(),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  if (connectionProvider.acceptedPatientsLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (connectionProvider.acceptedPatientsErrorMessage !=
                      null)
                    Center(
                      child: ResponsiveText(
                        text: connectionProvider.acceptedPatientsErrorMessage!,
                        type: AppTextType.body,
                      ),
                    )
                  else if (acceptedPatients.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: ResponsiveText(
                          text: 'No accepted patients yet.',
                          type: AppTextType.body,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: acceptedPatients.length,
                      itemBuilder: (context, index) {
                        final request = acceptedPatients[index];

                        // Find this patient's active rehabilitation plans.
                        final patientPlans = rehabPlanProvider
                            .physiotherapistPlans
                            .where(
                              (plan) =>
                                  plan.patientId == request.patientId &&
                                  plan.status.toLowerCase() == 'active',
                            )
                            .toList();

                        // Calculate total scheduled sessions.
                        int totalSessions = 0;

                        for (final plan in patientPlans) {
                          final weeks =
                              int.tryParse(
                                RegExp(r'\d+')
                                        .firstMatch(plan.duration)
                                        ?.group(0) ??
                                    '',
                              ) ??
                              1;

                          for (final exercise in plan.exercises) {
                            totalSessions +=
                                exercise.scheduledDays.length * weeks;
                          }
                        }

                        // Count completed sessions for this patient's active plans.
                        final activePlanIds = patientPlans
                            .map((plan) => plan.id)
                            .toSet();

                        final completedSessions = activityProvider
                            .patientActivities
                            .where(
                              (activity) =>
                                  activity.patientId == request.patientId &&
                                  activity.isCompleted &&
                                  activePlanIds.contains(activity.rehabPlanId),
                            )
                            .length;

                        // Calculate completion percentage.
                        final int progress = totalSessions == 0
                            ? 0
                            : ((completedSessions / totalSessions) * 100)
                                  .round()
                                  .clamp(0, 100);

                        // Calculate New / Existing status.
                        final acceptedAt = request.acceptedAt;

                        final bool isNew =
                            acceptedAt == null ||
                            DateTime.now().difference(acceptedAt).inDays < 7;

                        return FutureBuilder<Map<String, dynamic>?>(
                          future: connectionProvider.fetchPatientDetails(
                            request.patientId,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (snapshot.hasError || !snapshot.hasData) {
                              return ListTile(
                                title: ResponsiveText(
                                  text: 'Unable to load patient information',
                                  type: AppTextType.body,
                                ),
                              );
                            }

                            final patient = snapshot.data!;
                            final dobValue = patient['dateofbirth'];

                            if (dobValue is! Timestamp) {
                              return ListTile(
                                title: ResponsiveText(
                                  text: 'Patient date of birth is unavailable',
                                  type: AppTextType.body,
                                ),
                              );
                            }

                            final dob = dobValue.toDate();
                            final age = calculateAge(dob);

                            return MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                hoverColor: AppColors.primaryColor.withValues(
                                  alpha: 0.08,
                                ),
                                onTap: () {
                                  AppRoutes.toPatientDetails(
                                    context,
                                    builder: (context) => PatientDetailsScreen(
                                      patientId: request.patientId,
                                    ),
                                  );
                                },
                                child: PatientListTile(
                                  name:
                                      patient['fullName'] ?? 'Unknown Patient',
                                  gender: patient['gender'] ?? '—',
                                  age: age,
                                  condition: request.condition,
                                  status: isNew ? 'New' : 'Existing',
                                  progress: progress,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVeryLargeSpace,
                    tablet: AppSpacing.tabletVeryLargeSpace,
                    web: AppSpacing.webVeryLargeSpace,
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
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/plan_screen',
              (route) => false,
            );
          } else if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/physio_dashboard',
              (route) => false,
            );
          } else if (index == 3) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/phsio_profile',
              (route) => false,
            );
          }
        },
      ),
    );
  }
}
