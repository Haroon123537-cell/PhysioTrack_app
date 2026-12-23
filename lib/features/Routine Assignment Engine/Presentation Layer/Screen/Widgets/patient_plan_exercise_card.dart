import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';

class PatientPlanExerciseCard extends StatelessWidget {
  final PlanExercise exercise;

  const PatientPlanExerciseCard({super.key, required this.exercise});

  Future<void> _openVideo() async {
    final videoUrl = exercise.videoUrl.trim();

    if (videoUrl.isEmpty) return;

    final uri = Uri.tryParse(videoUrl);

    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildExerciseDetail({required IconData icon, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryColor),
          const SizedBox(width: 7),
          ResponsiveText(text: value, type: AppTextType.body),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise name
          ResponsiveText(text: exercise.name, type: AppTextType.cardTitle),

          ResponsiveGap(
            mobile: AppSpacing.mobileVerySmallSpace,
            tablet: AppSpacing.tabletVerySmallSpace,
            web: AppSpacing.webVerySmallSpace,
          ),

          // Exercise instructions
          ResponsiveText(text: exercise.instructions, type: AppTextType.body),

          ResponsiveGap(
            mobile: AppSpacing.mobileSmallSpace,
            tablet: AppSpacing.tabletSmallSpace,
            web: AppSpacing.webSmallSpace,
          ),

          // Sets, repetitions and hold duration
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildExerciseDetail(
                icon: Icons.layers_outlined,
                value: '${exercise.sets} Sets',
              ),

              _buildExerciseDetail(
                icon: Icons.repeat_rounded,
                value: '${exercise.reps} Reps',
              ),

              _buildExerciseDetail(
                icon: Icons.timer_outlined,
                value: '${exercise.holdDuration} Sec Hold',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Demonstration video link
          if (exercise.videoUrl.trim().isNotEmpty)
            InkWell(
              onTap: _openVideo,
              child: Row(
                children: [
                  Icon(
                    Icons.play_circle_outline,
                    color: AppColors.primaryColor,
                    size: 23,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: ResponsiveText(
                      text: 'Watch Demonstration Video',
                      type: AppTextType.body,
                      customStyle: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
