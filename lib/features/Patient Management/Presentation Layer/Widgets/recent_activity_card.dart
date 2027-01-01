import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/patient_activity_entity.dart';

class RecentActivityCard extends StatelessWidget {
  final String patientId;
  final String? rehabPlanId;

  const RecentActivityCard({
    super.key,
    required this.patientId,
    this.rehabPlanId,
  });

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

  Widget _buildDifficultyBadge(ExerciseDifficulty difficulty) {
    final color = _difficultyColor(difficulty);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ResponsiveText(
        text: _formatDifficulty(difficulty),
        type: AppTextType.smallBody,
        customStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
        maxLines: 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 600;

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

        final activities =
            activityProvider.patientActivities
                .where(
                  (activity) =>
                      activity.patientId == patientId &&
                      activity.isCompleted &&
                      (rehabPlanId == null ||
                          activity.rehabPlanId == rehabPlanId),
                )
                .toList()
              ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

        final recentActivities = activities;

        if (recentActivities.isEmpty) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.mobileMediumSpace),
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
            padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? AppSpacing.mobileSmallSpace
                  : AppSpacing.tabletSmallSpace,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(recentActivities.length, (index) {
                final activity = recentActivities[index];

                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppSpacing.mobileMediumSpace,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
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
                              size: AppDimensions.dashboardIconSize(width),
                            ),
                          ),

                          ResponsiveGap(
                            mobile: AppSpacing.mobileSmallSpace,
                            tablet: AppSpacing.tabletSmallSpace,
                            web: AppSpacing.webSmallSpace,
                          ),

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

                          SizedBox(width: AppSpacing.mobileSmallSpace),

                          // Difficulty badge
                          _buildDifficultyBadge(activity.difficulty),

                          ResponsiveGap(
                            mobile: AppSpacing.mobileVeryLargeSpace,
                            tablet: AppSpacing.tabletVeryLargeSpace,
                            web: AppSpacing.webVeryLargeSpace,
                            axis: Axis.horizontal,
                          ),

                          // Pain score
                          ResponsiveText(
                            text: 'Pain: ${activity.painScore}/10',
                            type: AppTextType.smallBody,
                            maxLines: 1,
                            //customStyle: TextStyle(color: AppColors.textColor),
                          ),
                          SizedBox(width: 10),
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
