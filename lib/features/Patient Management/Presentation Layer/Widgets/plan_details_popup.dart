import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
//import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';

import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/plan_summary_card.dart';

import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/assigned_exercise_tiles.dart';

class PatientPlanDetails extends StatelessWidget {
  final String planId;

  const PatientPlanDetails({super.key, required this.planId});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Calculate total sets across all exercises.
  int _calculateTotalSets(List<PlanExercise> exercises) {
    return exercises.fold(0, (total, exercise) => total + exercise.sets);
  }

  // Calculate total repetitions across all exercises.
  int _calculateTotalReps(List<PlanExercise> exercises) {
    return exercises.fold(
      0,
      (total, exercise) => total + (exercise.sets * exercise.reps),
    );
  }

  // Returns a common value when all exercises share it.
  // Otherwise, displays "Varies".
  String _commonValue(
    List<PlanExercise> exercises,
    int Function(PlanExercise) getValue,
  ) {
    if (exercises.isEmpty) return '—';

    final firstValue = getValue(exercises.first);

    final allSame = exercises.every(
      (exercise) => getValue(exercise) == firstValue,
    );

    return allSame ? firstValue.toString() : 'Varies';
  }

  String _getFrequency(List<PlanExercise> exercises) {
    if (exercises.isEmpty) return 'Not available';

    final firstFrequency = exercises.first.frequencyPerWeek;

    final allSame = exercises.every(
      (exercise) => exercise.frequencyPerWeek == firstFrequency,
    );

    return allSame ? '$firstFrequency Times/Week' : 'Varies by Exercise';
  }

  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    String? details,
  }) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.secondaryColor),
            ResponsiveGap(
              mobile: AppSpacing.mobileMediumSpace,
              tablet: AppSpacing.tabletMediumSpace,
              web: AppSpacing.webMediumSpace,
            ),
            ResponsiveText(
              text: message,
              type: AppTextType.body,
              customStyle: TextStyle(color: AppColors.textColor),
              textAlign: TextAlign.center,
            ),
            if (details != null) ...[
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ResponsiveText(
                text: details,
                type: AppTextType.smallBody,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlanDetails(BuildContext context, RehabPlan plan) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenWidth = MediaQuery.sizeOf(context).width;

    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    final exercises = plan.exercises;
    final holdDuration = _commonValue(
      exercises,
      (exercise) => exercise.holdDuration,
    );
    final totalSets = _calculateTotalSets(exercises);
    final totalReps = _calculateTotalReps(exercises);

    double width = MediaQuery.sizeOf(context).width;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      elevation: 2,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 40,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1000,
          maxHeight: screenHeight * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            isMobile
                ? AppSpacing.mobileMediumSpace
                : isTablet
                ? AppSpacing.tabletMediumSpace
                : AppSpacing.webMediumSpace,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primaryColor.withValues(
                      alpha: 0.10,
                    ),
                    child: Icon(
                      Icons.assignment_outlined,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                    axis: Axis.horizontal,
                  ),
                  Expanded(
                    child: ResponsiveText(
                      text: 'Plan Details',
                      type: AppTextType.mainHeading,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColors.textColor),
                  ),
                ],
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileMediumSpace,
                tablet: AppSpacing.tabletMediumSpace,
                web: AppSpacing.webMediumSpace,
              ),

              // Plan Information
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.mobileMediumSpace),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 500;

                    final planInfo = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            ResponsiveText(
                              text: plan.planName,
                              type: AppTextType.cardTitle,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: ResponsiveText(
                                text: plan.status.isNotEmpty
                                    ? '${plan.status[0].toUpperCase()}${plan.status.substring(1)}'
                                    : 'Unknown',
                                type: AppTextType.status,
                                customStyle: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        ResponsiveText(
                          text: 'Assigned: ${_formatDate(plan.assignedAt)}',
                          type: AppTextType.body,
                        ),
                      ],
                    );

                    final frequency = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.primaryColor,
                          size: AppDimensions.dashboardIconSize(width),
                        ),
                        ResponsiveGap(
                          mobile: AppSpacing.mobileSmallSpace,
                          tablet: AppSpacing.tabletSmallSpace,
                          web: AppSpacing.webSmallSpace,
                          axis: Axis.horizontal,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ResponsiveText(
                              text: 'Frequency',
                              type: AppTextType.smallBody,
                            ),
                            ResponsiveText(
                              text: _getFrequency(exercises),
                              type: AppTextType.cardTitle,
                            ),
                          ],
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          planInfo,
                          ResponsiveGap(
                            mobile: AppSpacing.mobileMediumSpace,
                            tablet: AppSpacing.tabletMediumSpace,
                            web: AppSpacing.webMediumSpace,
                          ),
                          frequency,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: planInfo),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            height: 55,
                            width: 1,
                            color: AppColors.borderColor,
                          ),
                        ),
                        frequency,
                      ],
                    );
                  },
                ),
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileMediumSpace,
                tablet: AppSpacing.tabletMediumSpace,
                web: AppSpacing.webMediumSpace,
              ),

              // Plan Summary
              ResponsiveText(
                text: 'Plan Summary',
                type: AppTextType.sectionHeading,
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileMediumSpace,
                tablet: AppSpacing.tabletMediumSpace,
                web: AppSpacing.webMediumSpace,
              ),

              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 600;
                  const gap = 10.0;

                  final cardWidth = compact
                      ? (constraints.maxWidth - gap) / 2
                      : (constraints.maxWidth - gap * 3) / 4;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: PlanSummaryCard(
                          icon: Icons.fitness_center,
                          value: exercises.length.toString(),
                          label: 'Exercises',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: PlanSummaryCard(
                          icon: Icons.layers_outlined,
                          value: totalSets.toString(),
                          label: 'Total Sets',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: PlanSummaryCard(
                          icon: Icons.autorenew,
                          value: totalReps.toString(),
                          label: 'Total Reps',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: PlanSummaryCard(
                          icon: Icons.timer_outlined,
                          value: holdDuration == 'Varies'
                              ? 'Varies'
                              : '$holdDuration Sec',
                          label: 'Hold Duration',
                        ),
                      ),
                    ],
                  );
                },
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileMediumSpace,
                tablet: AppSpacing.tabletMediumSpace,
                web: AppSpacing.webMediumSpace,
              ),

              // Assigned Exercises
              ResponsiveText(
                text: 'Assigned Exercises (${exercises.length})',
                type: AppTextType.sectionHeading,
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),

              if (exercises.isEmpty)
                _buildMessage(
                  icon: Icons.fitness_center_outlined,
                  message: 'No exercises assigned to this plan.',
                )
              else
                ...exercises.map(
                  (exercise) => Padding(
                    padding: EdgeInsets.only(
                      bottom: AppSpacing.mobileSmallSpace,
                    ),
                    child: AssignedExerciseTile(
                      title: exercise.name,
                      description: exercise.instructions,
                      sets: exercise.sets.toString(),
                      reps: exercise.reps.toString(),
                      holdDuration: '${exercise.holdDuration} Sec',
                      videoUrl: exercise.videoUrl,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RehabPlanProvider>(
      builder: (context, planProvider, child) {
        if (planProvider.patientPlansLoading) {
          return Dialog(
            backgroundColor: AppColors.surfaceColor,
            child: SizedBox(height: 200, child: _buildLoading()),
          );
        }

        if (planProvider.patientPlansErrorMessage != null) {
          return Dialog(
            backgroundColor: AppColors.surfaceColor,
            child: _buildMessage(
              icon: Icons.error_outline,
              message: 'Unable to load rehabilitation plan.',
              details: planProvider.patientPlansErrorMessage,
            ),
          );
        }

        RehabPlan? selectedPlan;

        for (final plan in planProvider.patientPlans) {
          if (plan.id == planId) {
            selectedPlan = plan;
            break;
          }
        }

        if (selectedPlan == null) {
          return Dialog(
            backgroundColor: AppColors.surfaceColor,
            child: _buildMessage(
              icon: Icons.info_outline,
              message: 'Rehabilitation plan not found.',
              details: 'The selected plan may no longer be available.',
            ),
          );
        }

        return _buildPlanDetails(context, selectedPlan);
      },
    );
  }
}
