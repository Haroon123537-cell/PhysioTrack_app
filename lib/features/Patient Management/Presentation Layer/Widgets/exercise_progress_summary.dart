import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/patient_activity_entity.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';

class ExerciseProgressSummary extends StatelessWidget {
  final String patientId;

  const ExerciseProgressSummary({super.key, required this.patientId});

  int _calculateTotalSessions(RehabPlan plan) {
    final weeks =
        int.tryParse(
          RegExp(r'\d+').firstMatch(plan.duration)?.group(0) ?? '',
        ) ??
        0;

    return plan.exercises.fold<int>(
      0,
      (total, exercise) => total + (exercise.scheduledDays.length * weeks),
    );
  }

  int _calculateCompletedSessions(List<PatientActivityEntity> activities) {
    return activities.where((activity) => activity.isCompleted).length;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<RehabPlanProvider, PatientActivityProvider>(
      builder: (context, planProvider, activityProvider, child) {
        if (planProvider.patientPlansLoading || activityProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (planProvider.patientPlansErrorMessage != null ||
            activityProvider.errorMessage != null) {
          return Center(
            child: ResponsiveText(
              text: 'Unable to load exercise progress.',
              type: AppTextType.body,
            ),
          );
        }

        final activePlans = planProvider.patientPlans
            .where((plan) => plan.status.toLowerCase() == 'active')
            .toList();

        if (activePlans.isEmpty) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: ResponsiveText(
                  text: 'No active rehabilitation plan found.',
                  type: AppTextType.body,
                ),
              ),
            ),
          );
        }

        final plan = activePlans.first;

        final activities = activityProvider.patientActivities
            .where(
              (activity) =>
                  activity.patientId == patientId &&
                  activity.rehabPlanId == plan.id,
            )
            .toList();

        final totalSessions = _calculateTotalSessions(plan);

        final completedSessions = _calculateCompletedSessions(activities);

        final completionRate = totalSessions == 0
            ? 0.0
            : (completedSessions / totalSessions * 100)
                  .clamp(0.0, 100.0)
                  .toDouble();

        return Card(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 12 : 20,
              vertical: MediaQuery.sizeOf(context).width < 600 ? 12 : 16,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: MediaQuery.sizeOf(context).width < 600 ? 60 : 68,
                  width: MediaQuery.sizeOf(context).width < 600 ? 60 : 68,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    color: AppColors.primaryColor,
                    size: 34,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ResponsiveText(
                        text: '$completedSessions / $totalSessions',
                        type: AppTextType.mainHeading,
                      ),
                      ResponsiveText(
                        text: 'Exercises Completed',
                        type: AppTextType.body,
                      ),
                    ],
                  ),
                ),

                Container(height: 52, width: 1, color: AppColors.borderColor),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ResponsiveText(
                        text: '${completionRate.toStringAsFixed(0)}%',
                        type: AppTextType.mainHeading,
                      ),
                      ResponsiveText(
                        text: 'Completion Rate',
                        type: AppTextType.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
