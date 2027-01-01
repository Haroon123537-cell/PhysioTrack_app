//import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/connection_request_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/PatientProgressSummary.dart';
//import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/exercise_progress_summary.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/pain_progression_chart.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/patient_recent_activity.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/plan_details_popup.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/recent_activity_card.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/assign_new_plan_screen.dart';
import 'package:provider/provider.dart';

class PatientDetailsScreen extends StatefulWidget {
  final String patientId;

  const PatientDetailsScreen({super.key, required this.patientId});
  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  final ScrollController _scrollController = ScrollController();

  late Future<Map<String, dynamic>?> _patientDetailsFuture;

  int calculateAge(DateTime dateOfBirth) {
    final today = DateTime.now();

    int age = today.year - dateOfBirth.year;

    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }

    return age;
  }

  @override
  void initState() {
    super.initState();

    _patientDetailsFuture = context
        .read<ConnectionRequestProvider>()
        .fetchPatientDetails(widget.patientId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

      if (physiotherapistId != null) {
        context.read<RehabPlanProvider>().listenToPatientPlans(
          patientId: widget.patientId,
          physiotherapistId: physiotherapistId,
        );
      }

      context.read<PatientActivityProvider>().listenToPatientActivities(
        widget.patientId,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;

    final horizontalPadding = isMobile
        ? AppSpacing.mobileMediumSpace
        : isTablet
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: ResponsiveText(
          text: "Patient Details",
          type: AppTextType.sectionHeading,
        ),
      ),

      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: false,
          child: SingleChildScrollView(
            controller: _scrollController,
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
                  FutureBuilder<Map<String, dynamic>?>(
                    future: _patientDetailsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError || snapshot.data == null) {
                        return const Center(
                          child: Text('Unable to load patient details'),
                        );
                      }

                      final patient = snapshot.data!;

                      final dateOfBirth = patient['dateofbirth'];
                      final age = dateOfBirth is Timestamp
                          ? calculateAge(dateOfBirth.toDate())
                          : null;

                      return Card(
                        color: AppColors.surfaceColor,
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.mobileSmallSpace),
                          child: Row(
                            children: [
                              // Patient Avatar
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: AppColors.backgroundColor,
                                child: Icon(
                                  Icons.person,
                                  size: 45,
                                  color: AppColors.primaryColor,
                                ),
                              ),

                              SizedBox(width: horizontalPadding),

                              // Patient Information
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ResponsiveText(
                                      text:
                                          patient['fullName'] ??
                                          'Unknown Patient',
                                      type: AppTextType.sectionHeading,
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.phone,
                                          color: AppColors.secondaryColor,
                                          size: AppDimensions.inputIconSize(
                                            width,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: ResponsiveText(
                                            text:
                                                patient['phoneNumber'] ??
                                                'Not available',
                                            type: AppTextType.smallBody,
                                          ),
                                        ),
                                      ],
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.email_outlined,
                                          color: AppColors.secondaryColor,
                                          size: AppDimensions.inputIconSize(
                                            width,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: ResponsiveText(
                                            text:
                                                patient['email'] ??
                                                'Not available',
                                            type: AppTextType.smallBody,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Divider and additional details
                              Container(
                                height: 85,
                                width: 1,
                                color: AppColors.borderColor,
                              ),

                              SizedBox(width: horizontalPadding),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileSmallSpace,
                                      tablet: AppSpacing.tabletSmallSpace,
                                      web: AppSpacing.webSmallSpace,
                                    ),

                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppSpacing.mobileSmallSpace,
                                        vertical: AppSpacing.mobileSmallSpace,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: ResponsiveText(
                                        text: 'Existing',
                                        type: AppTextType.status,
                                        customStyle: TextStyle(
                                          color: AppColors.primaryColor,
                                          //fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    ResponsiveText(
                                      text:
                                          'Age: ${age != null ? '$age years' : 'Not available'}',
                                      type: AppTextType.smallBody,
                                    ),

                                    ResponsiveGap(
                                      mobile: AppSpacing.mobileVerySmallSpace,
                                      tablet: AppSpacing.tabletVerySmallSpace,
                                      web: AppSpacing.webVerySmallSpace,
                                    ),

                                    ResponsiveText(
                                      text:
                                          'Gender: ${patient['gender'] ?? 'Not available'}',
                                      type: AppTextType.smallBody,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Progress Overview',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  PatientProgressSummary(patientId: widget.patientId),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Exercise Progress',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  // Exercise Progress Card
                  ExerciseProgressSummary(patientId: widget.patientId),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Pain Progression (Last 7-days)',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  // Pain Progression Chart
                  PainProgressionChart(patientId: widget.patientId),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ResponsiveText(
                        text: 'Assigned Rehabilition Plan',
                        type: AppTextType.sectionHeading,
                      ),
                      TextButton(
                        onPressed: () {
                          final plans = context
                              .read<RehabPlanProvider>()
                              .patientPlans;

                          if (plans.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.secondaryColor,
                                content: ResponsiveText(
                                  text: 'No rehabilitation plan available.',
                                  type: AppTextType.body,
                                  customStyle: TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                            return;
                          }

                          // Use exactly the same selection logic as the plan card.
                          final sortedPlans = [...plans]
                            ..sort((a, b) {
                              final aActive =
                                  a.status.toLowerCase() == 'active';
                              final bActive =
                                  b.status.toLowerCase() == 'active';

                              return (bActive ? 1 : 0).compareTo(
                                aActive ? 1 : 0,
                              );
                            });

                          final selectedPlan = sortedPlans.first;

                          debugPrint(
                            'SELECTED PLAN NAME: ${selectedPlan.planName}',
                          );
                          debugPrint('SELECTED PLAN ID: ${selectedPlan.id}');

                          if (selectedPlan.id.isEmpty) {
                            debugPrint(
                              'ERROR: Selected rehabilitation plan ID is empty.',
                            );
                            return;
                          }

                          showDialog(
                            context: context,
                            builder: (dialogContext) =>
                                PatientPlanDetails(planId: selectedPlan.id),
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ResponsiveText(
                              text: 'View Plan',
                              type: AppTextType.button,
                              customStyle: TextStyle(
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.textColor,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  Consumer<RehabPlanProvider>(
                    builder: (context, planProvider, child) {
                      if (planProvider.patientPlansLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (planProvider.patientPlansErrorMessage != null) {
                        return const ResponsiveText(
                          text: 'Unable to load rehabilitation plan.',
                          type: AppTextType.body,
                        );
                      }

                      final plans = planProvider.patientPlans;

                      if (plans.isEmpty) {
                        return Card(
                          child: ListTile(
                            title: ResponsiveText(
                              text: 'No rehabilitation plan assigned',
                              type: AppTextType.body,
                            ),
                          ),
                        );
                      }

                      // Display the active plan first, otherwise the latest available plan.
                      final sortedPlans = [...plans]
                        ..sort((a, b) {
                          final aActive = a.status.toLowerCase() == 'active';
                          final bActive = b.status.toLowerCase() == 'active';

                          return (bActive ? 1 : 0).compareTo(aActive ? 1 : 0);
                        });

                      final plan = sortedPlans.first;
                      final isActive = plan.status.toLowerCase() == 'active';

                      return SizedBox(
                        width: double.infinity,
                        child: Card(
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.mobileMediumSpace,
                              vertical: AppSpacing.mobileSmallSpace,
                            ),
                            leading: Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.calendar_month_outlined,
                                color: AppColors.primaryColor,
                                size: 24,
                              ),
                            ),
                            title: ResponsiveText(
                              text: plan.planName,
                              type: AppTextType.cardTitle,
                              maxLines: 1,
                            ),
                            trailing: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.mobileSmallSpace,
                                vertical: AppSpacing.mobileSmallSpace,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isActive
                                            ? AppColors.primaryColor
                                            : AppColors.borderColor)
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: ResponsiveText(
                                text: plan.status,
                                type: AppTextType.status,
                                customStyle: TextStyle(
                                  color: isActive
                                      ? AppColors.primaryColor
                                      : AppColors.textColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ResponsiveText(
                        text: 'Recent Activity',
                        type: AppTextType.sectionHeading,
                      ),
                      TextButton(
                        onPressed: () {
                          final plans = context
                              .read<RehabPlanProvider>()
                              .patientPlans;

                          final activePlans = plans
                              .where(
                                (plan) => plan.status.toLowerCase() == 'active',
                              )
                              .toList();

                          if (activePlans.isEmpty) {
                            return;
                          }
                          showDialog(
                            context: context,
                            builder: (context) => PatientRecentActivity(
                              patientId: widget.patientId,
                              rehabPlanId: activePlans.first.id,
                            ),
                          );
                        },

                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ResponsiveText(
                              text: 'View All',
                              type: AppTextType.button,
                              customStyle: TextStyle(
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.textColor,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  RecentActivityCard(patientId: widget.patientId),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileLargeSpace,
                    tablet: AppSpacing.tabletLargeSpace,
                    web: AppSpacing.webLargeSpace,
                  ),

                  // Pain Progression Chart
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surfaceColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Export PDF - Secondary Button
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.largeButtonHeight,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.description_outlined),
                      label: ResponsiveText(
                        text: 'Export PDF',
                        type: AppTextType.label,
                        customStyle: TextStyle(color: AppColors.primaryColor),
                      ),
                      style: AppButtonTheme.secondary(
                        horizontalPadding:
                            AppButtonTheme.horizontalPaddingForWidth(
                              MediaQuery.sizeOf(context).width,
                            ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Assign New Plan - Primary Button
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.largeButtonHeight,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        AppRoutes.toAssign(
                          context,
                          builder: (context) => const AssignNewPlanScreen(),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: ResponsiveText(
                        text: 'Assign New Plan',
                        type: AppTextType.label,
                        customStyle: TextStyle(
                          color: AppColors.buttonTextColor,
                        ),
                      ),
                      style: AppButtonTheme.primary(
                        horizontalPadding:
                            AppButtonTheme.horizontalPaddingForWidth(
                              MediaQuery.sizeOf(context).width,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
