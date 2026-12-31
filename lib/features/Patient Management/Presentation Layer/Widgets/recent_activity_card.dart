import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/patient_activity_entity.dart';

class RecentActivityCard extends StatelessWidget {
  final String patientId;

  const RecentActivityCard({super.key, required this.patientId});

  String _formatDateTime(DateTime dateTime) {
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

    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;

    final minute = dateTime.minute.toString().padLeft(2, '0');

    final period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '${dateTime.day} ${months[dateTime.month - 1]} '
        '${dateTime.year}, $hour:$minute $period';
  }

  String _formatDifficulty(ExerciseDifficulty difficulty) {
    final value = difficulty.name;
    return value[0].toUpperCase() + value.substring(1);
  }

  Color _difficultyColor(ExerciseDifficulty difficulty) {
    switch (difficulty) {
      case ExerciseDifficulty.easy:
        return AppColors.primaryColor;
      case ExerciseDifficulty.medium:
        return Colors.orange;
      case ExerciseDifficulty.hard:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PatientActivityProvider>(
      builder: (context, activityProvider, child) {
        if (activityProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (activityProvider.errorMessage != null) {
          return Center(
            child: ResponsiveText(
              text: 'Unable to load recent activities.',
              type: AppTextType.body,
            ),
          );
        }

        // Get this patient's completed activities.
        final activities =
            activityProvider.patientActivities
                .where(
                  (activity) =>
                      activity.patientId == patientId && activity.isCompleted,
                )
                .toList()
              ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

        // Display only the two most recent activities.
        final recentActivities = activities.take(2).toList();

        if (recentActivities.isEmpty) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: ResponsiveText(
                  text: 'No recent activities found.',
                  type: AppTextType.body,
                ),
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(recentActivities.length, (index) {
                final activity = recentActivities[index];

                final difficultyColor = _difficultyColor(activity.difficulty);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          // Exercise icon
                          Container(
                            height: 44,
                            width: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.10,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.fitness_center,
                              color: AppColors.primaryColor,
                              size: 23,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Exercise information
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ResponsiveText(
                                  text: activity.exerciseName,
                                  type: AppTextType.cardTitle,
                                  maxLines: 1,
                                ),
                                ResponsiveGap(
                                  mobile: AppSpacing.mobileVerySmallSpace,
                                  tablet: AppSpacing.tabletVerySmallSpace,
                                  web: AppSpacing.webVerySmallSpace,
                                ),
                                ResponsiveText(
                                  text:
                                      'Completed • ${_formatDateTime(activity.completedAt)}',
                                  type: AppTextType.smallBody,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Difficulty
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: difficultyColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _formatDifficulty(activity.difficulty),
                              style: CommonTextStyles.smallBody.copyWith(
                                color: difficultyColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Pain score
                          Text(
                            'Pain: ${activity.painScore}/10',
                            style: CommonTextStyles.smallBody.copyWith(
                              color: AppColors.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (index != recentActivities.length - 1)
                      Divider(
                        height: 1,
                        thickness: 0.7,
                        color: AppColors.borderColor,
                      ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
