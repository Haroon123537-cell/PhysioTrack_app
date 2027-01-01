import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
//import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/recent_activity_card.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';

import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';

class PatientRecentActivity extends StatelessWidget {
  final String patientId;
  final String rehabPlanId;

  const PatientRecentActivity({
    super.key,
    required this.patientId,
    required this.rehabPlanId,
  });

  String _formatDate(DateTime date) {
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

    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;

    return '$day $month $year';
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${_formatDate(date)}, ${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _getPlanDuration(RehabPlan plan) {
    final assignedAt = plan.assignedAt;

    if (assignedAt == null) {
      return plan.duration;
    }

    final weeks =
        int.tryParse(
          RegExp(r'\d+').firstMatch(plan.duration)?.group(0) ?? '',
        ) ??
        0;

    if (weeks <= 0) {
      return _formatDate(assignedAt);
    }

    final endDate = assignedAt.add(Duration(days: weeks * 7));

    return '${_formatDate(assignedAt)} – ${_formatDate(endDate)}';
  }

  String _formatDifficulty(String difficulty) {
    if (difficulty.isEmpty) return 'Unknown';

    return '${difficulty[0].toUpperCase()}${difficulty.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    final isMobile = width < 600;

    final horizontalSpace = isMobile
        ? AppSpacing.mobileMediumSpace
        : width < 1024
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      elevation: 2,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 40,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 900, maxHeight: height * 0.9),
        child: Padding(
          padding: EdgeInsets.all(horizontalSpace),
          child: Consumer2<RehabPlanProvider, PatientActivityProvider>(
            builder: (context, planProvider, activityProvider, child) {
              if (planProvider.patientPlansLoading ||
                  activityProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (planProvider.patientPlansErrorMessage != null ||
                  activityProvider.errorMessage != null) {
                return Center(
                  child: ResponsiveText(
                    text: 'Unable to load activity history.',
                    type: AppTextType.body,
                  ),
                );
              }

              final matchingPlans = planProvider.patientPlans.where(
                (plan) => plan.id == rehabPlanId && plan.patientId == patientId,
              );

              if (matchingPlans.isEmpty) {
                return Center(
                  child: ResponsiveText(
                    text: 'Rehabilitation plan not found.',
                    type: AppTextType.body,
                  ),
                );
              }

              final plan = matchingPlans.first;

              // Get completed activities for this patient and plan.
              final activities =
                  activityProvider.patientActivities
                      .where(
                        (activity) =>
                            activity.patientId == patientId &&
                            activity.rehabPlanId == rehabPlanId &&
                            activity.isCompleted,
                      )
                      .toList()
                    ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

              return Column(
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          color: AppColors.primaryColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ResponsiveText(
                          text: 'All Activity History',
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
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: ResponsiveText(
                      text: 'Complete record of exercises performed by the patient.',
                      type: AppTextType.body,
                    ),
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  // Summary card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(horizontalSpace),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: isMobile
                        ? Column(
                            children: [
                              _summaryItem(
                                icon: Icons.calendar_month_outlined,
                                title: 'Total Records',
                                value: '${activities.length} Activities',
                              ),
                              SizedBox(height: AppSpacing.mobileSmallSpace),
                              Divider(height: 1, color: AppColors.borderColor),
                              SizedBox(height: AppSpacing.mobileSmallSpace),
                              _summaryItem(
                                icon: Icons.event_outlined,
                                title: 'Plan Duration',
                                value: _getPlanDuration(plan),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _summaryItem(
                                  icon: Icons.calendar_month_outlined,
                                  title: 'Total Records',
                                  value: '${activities.length} Activities',
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Container(
                                  height: 55,
                                  width: 1,
                                  color: AppColors.borderColor,
                                ),
                              ),
                              Expanded(
                                child: _summaryItem(
                                  icon: Icons.event_outlined,
                                  title: 'Plan Duration',
                                  value: _getPlanDuration(plan),
                                ),
                              ),
                            ],
                          ),
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),

                  // Complete activity history
                  Expanded(
                    child: activities.isEmpty
                        ? Center(
                            child: ResponsiveText(
                              text: 'No activity records available.',
                              type: AppTextType.body,
                            ),
                          )
                        : SingleChildScrollView(
                            child: RecentActivityCard(
                              patientId: patientId,
                              rehabPlanId: rehabPlanId,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primaryColor, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResponsiveText(text: title, type: AppTextType.body),
              ResponsiveText(
                text: value,
                type: AppTextType.cardTitle,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
