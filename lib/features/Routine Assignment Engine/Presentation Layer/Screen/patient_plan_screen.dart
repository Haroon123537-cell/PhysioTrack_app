import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/physiotherapist_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_home_screen.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_notification_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/patient_plan_exercise_card.dart';
import 'package:provider/provider.dart';

class PatientPlanScreen extends StatefulWidget {
  const PatientPlanScreen({super.key, this.physiotherapistId});

  final String? physiotherapistId;

  @override
  State<PatientPlanScreen> createState() => _PatientPlanScreenState();
}

class _PatientPlanScreenState extends State<PatientPlanScreen> {
  final ScrollController _patient = ScrollController();

  String? _lastPhysiotherapistId;

  RehabPlanProvider? _rehabPlanProvider;

  static const patientNavItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'My Plan', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Progress', icon: Icons.bar_chart_rounded),
    BottomNavItem(label: 'Profile', icon: Icons.person),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final patientId = FirebaseAuth.instance.currentUser?.uid;

      if (patientId == null) return;

      _rehabPlanProvider = context.read<RehabPlanProvider>();

      _rehabPlanProvider!.addListener(_handlePlanUpdates);

      _rehabPlanProvider!.listenToPatientPlans(patientId: patientId);
    });
  }

  void _handlePlanUpdates() {
    if (!mounted) return;

    final plans = _rehabPlanProvider!.patientPlans;

    if (plans.isEmpty) return;

    final physiotherapistId = plans.first.physiotherapistId;

    if (_lastPhysiotherapistId == physiotherapistId) return;

    _lastPhysiotherapistId = physiotherapistId;

    context.read<PhysiotherapistProvider>().fetchPhysiotherapist(
      physiotherapistId,
    );
  }

  Widget _buildPlanInformation() {
    return Consumer2<RehabPlanProvider, PhysiotherapistProvider>(
      builder: (context, rehabProvider, physioProvider, child) {
        if (rehabProvider.patientPlansLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (rehabProvider.patientPlansErrorMessage != null) {
          return ResponsiveText(
            text: rehabProvider.patientPlansErrorMessage!,
            type: AppTextType.body,
          );
        }

        if (rehabProvider.patientPlans.isEmpty) {
          return ResponsiveText(
            text: 'No rehabilitation plan assigned yet.',
            type: AppTextType.body,
          );
        }

        final plan = rehabProvider.patientPlans.first;

        final physiotherapistName = physioProvider.physiotherapist?.fullName;

        final isActive = plan.status.toLowerCase() == 'active';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD5E2DF), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Plan icon
              Container(
                width: 75,
                height: 95,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.assignment_ind_outlined,
                  size: 42,
                  color: AppColors.primaryColor,
                ),
              ),

              const SizedBox(width: 14),

              // Vertical divider
              Container(width: 1, height: 95, color: const Color(0xFFD5E2DF)),

              const SizedBox(width: 14),

              // Plan information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ResponsiveText(
                          text: plan.planName,
                          type: AppTextType.sectionHeading,
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFE8F7F4)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ResponsiveText(
                            text: plan.status,
                            type: AppTextType.body,
                            customStyle: TextStyle(
                              color: isActive
                                  ? AppColors.primaryColor
                                  : Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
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

                    // Physiotherapist
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: AppColors.primaryColor,
                          size: 21,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ResponsiveText(
                            text: physiotherapistName == null
                                ? 'Assigned by Physiotherapist'
                                : 'Assigned by Dr. $physiotherapistName',
                            type: AppTextType.body,
                          ),
                        ),
                      ],
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),

                    // Assignment date
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.primaryColor,
                          size: 21,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ResponsiveText(
                            text: plan.assignedAt == null
                                ? 'Assignment date unavailable'
                                : 'Assigned on: '
                                      '${plan.assignedAt!.day} '
                                      '${_monthName(plan.assignedAt!.month)} '
                                      '${plan.assignedAt!.year}',
                            type: AppTextType.body,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAssignedExercises() {
    return Consumer<RehabPlanProvider>(
      builder: (context, rehabProvider, child) {
        if (rehabProvider.patientPlansLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (rehabProvider.patientPlansErrorMessage != null) {
          return ResponsiveText(
            text: rehabProvider.patientPlansErrorMessage!,
            type: AppTextType.body,
          );
        }

        if (rehabProvider.patientPlans.isEmpty) {
          return const ResponsiveText(
            text: 'No exercises assigned yet.',
            type: AppTextType.body,
          );
        }

        final plan = rehabProvider.patientPlans.first;

        if (plan.exercises.isEmpty) {
          return const ResponsiveText(
            text: 'No exercises found in this plan.',
            type: AppTextType.body,
          );
        }

        return Column(
          children: plan.exercises.map((exercise) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PatientPlanExerciseCard(exercise: exercise),
            );
          }).toList(),
        );
      },
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  @override
  void dispose() {
    _rehabPlanProvider?.removeListener(_handlePlanUpdates);
    _patient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        centerTitle: true,
        title: Image.asset('assets/images/green_wellness_logo.png', height: 50),
        actions: [
          IconButton(
            onPressed: () {
              AppRoutes.toNotifications(
                context,
                builder: (context) => const PatientNotificationScreen(),
              );
            },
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
          controller: _patient,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _patient,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'My Plan',
                    type: AppTextType.mainHeading,
                    textAlign: TextAlign.justify,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: 'View your assigned rehabilition plan and exercise',
                    type: AppTextType.body,
                    textAlign: TextAlign.justify,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  _buildPlanInformation(),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.layers_outlined,
                                color: AppColors.primaryColor,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Consumer<RehabPlanProvider>(
                                builder: (context, provider, child) {
                                  final count = provider.patientPlans.isEmpty
                                      ? 0
                                      : provider
                                            .patientPlans
                                            .first
                                            .exercises
                                            .length;

                                  return ResponsiveText(
                                    text: 'Assigned Exercises ($count)',
                                    type: AppTextType.cardTitle,
                                  );
                                },
                              ),
                            ],
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ResponsiveText(
                              text: 'Full Plan',
                              type: AppTextType.body,
                              customStyle: TextStyle(
                                color: AppColors.surfaceColor,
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

                      _buildAssignedExercises(),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.secondaryColor),
                      SizedBox(width: 8),
                      ResponsiveText(
                        text: 'This is your complete rehabilition plan. To record todays progress go to ',
                        type: AppTextType.smallBody,
                      ),

                      TextButton(
                        style: TextButton.styleFrom(),
                        onPressed: () {
                          AppRoutes.toHome(
                            context,
                            builder: (context) => const PatientHomeScreen(),
                          );
                        },
                        child: ResponsiveText(
                          text: 'Home.',

                          type: AppTextType.smallBody,
                          customStyle: TextStyle(
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileLargeSpace,
                    tablet: AppSpacing.tabletLargeSpace,
                    web: AppSpacing.webLargeSpace,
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
        selectedIndex: 0,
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
