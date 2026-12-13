import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class RecentActivityItem {
  final String exerciseName;
  final String dateTime;
  final String difficulty;
  final String painScore;

  const RecentActivityItem({
    required this.exerciseName,
    required this.dateTime,
    required this.difficulty,
    required this.painScore,
  });
}

class RecentActivityCard extends StatelessWidget {
  final List<RecentActivityItem> activities;

  const RecentActivityCard({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(activities.length, (index) {
            final activity = activities[index];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      // Exercise Icon
                      Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          color: AppColors.primaryColor,
                          size: 23,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Exercise Information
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
                            const SizedBox(height: 4),
                            ResponsiveText(
                              text: 'Completed • ${activity.dateTime}',
                              type: AppTextType.smallBody,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Difficulty
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          activity.difficulty,
                          style: CommonTextStyles.smallBody.copyWith(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(width: 100),

                      // Pain Score
                      Text(
                        'Pain: ${activity.painScore}',
                        style: CommonTextStyles.smallBody.copyWith(
                          color: AppColors.textColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Divider between activity tiles
                if (index != activities.length - 1)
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
  }
}
