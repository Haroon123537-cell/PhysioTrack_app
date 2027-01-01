import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';

import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/dashboard_summary_card.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/patient_activity_entity.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';

class PatientProgressSummary extends StatelessWidget {
  final String patientId;

  const PatientProgressSummary({super.key, required this.patientId});

  // Calculate total scheduled exercise sessions.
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

  // Count completed exercise submissions.
  int _calculateCompletedSessions(List<PatientActivityEntity> activities) {
    return activities.where((activity) => activity.isCompleted).length;
  }

  // Calculate average pain once per day.
  double? _calculateAveragePain(List<PatientActivityEntity> activities) {
    final Map<String, List<int>> dailyPainScores = {};

    for (final activity in activities) {
      if (activity.painScore < 1 || activity.painScore > 10) {
        continue;
      }

      final date = activity.completedAt;

      final dayKey = '${date.year}-${date.month}-${date.day}';

      dailyPainScores.putIfAbsent(dayKey, () => []);
      dailyPainScores[dayKey]!.add(activity.painScore);
    }

    if (dailyPainScores.isEmpty) return null;

    final dailyAverages = dailyPainScores.values.map((scores) {
      return scores.reduce((a, b) => a + b) / scores.length;
    }).toList();

    return dailyAverages.reduce((a, b) => a + b) / dailyAverages.length;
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
              text: 'Unable to load patient progress.',
              type: AppTextType.body,
            ),
          );
        }

        final activePlans = planProvider.patientPlans
            .where((plan) => plan.status.toLowerCase() == 'active')
            .toList();

        if (activePlans.isEmpty) {
          return Center(
            child: ResponsiveText(
              text: 'No active rehabilitation plan found.',
              type: AppTextType.body,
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

        final completionPercentage = totalSessions == 0
            ? 0.0
            : (completedSessions / totalSessions * 100)
                  .clamp(0.0, 100.0)
                  .toDouble();

        final averagePain = _calculateAveragePain(activities);

        return Row(
          children: [
            Expanded(
              child: DashboardSummaryCard(
                title: 'Exercise Completion',
                icon: Icons.fitness_center,
                iconColor: const Color(0xFF008F70),
                iconBackgroundColor: AppColors.primaryColor.withValues(
                  alpha: 0.1,
                ),
                value: '$completedSessions/$totalSessions',
                description:
                    '${completionPercentage.toStringAsFixed(0)}% completed',
                showProgress: true,
                progressValue: completionPercentage / 100,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: DashboardSummaryCard(
                title: 'Average Pain',
                icon: Icons.favorite_outline,
                iconColor: AppColors.secondaryColor,
                iconBackgroundColor: AppColors.secondaryColor.withValues(
                  alpha: 0.1,
                ),
                value: averagePain == null
                    ? '—/10'
                    : '${averagePain.toStringAsFixed(1)}/10',
                description: averagePain == null
                    ? 'No pain scores submitted'
                    : 'Average daily pain score',
              ),
            ),
          ],
        );
      },
    );
  }
}
