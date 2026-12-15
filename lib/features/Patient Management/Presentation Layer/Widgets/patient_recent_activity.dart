import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/recent_activity_card.dart';

class PatientRecentActivity extends StatelessWidget {
  final List<RecentActivityItem> activities;
  final int totalRecords;
  final String planDuration;

  const PatientRecentActivity({
    super.key,
    required this.activities,
    required this.totalRecords,
    required this.planDuration,
  });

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
          child: Column(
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

              SizedBox(height: AppSpacing.mobileSmallSpace),

              // Description
              Align(
                alignment: Alignment.centerLeft,
                child: ResponsiveText(
                  text:
                      'Complete record of exercises performed by the patient.',
                  type: AppTextType.body,
                ),
              ),

              SizedBox(height: AppSpacing.mobileMediumSpace),

              // Summary Card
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
                            value: '$totalRecords Activities',
                          ),
                          SizedBox(height: AppSpacing.mobileSmallSpace),
                          Divider(height: 1, color: AppColors.borderColor),
                          SizedBox(width: AppSpacing.mobileSmallSpace),
                          _summaryItem(
                            icon: Icons.calendar_month_outlined,
                            title: 'Plan Duration',
                            value: planDuration,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.calendar_month_outlined,
                              title: 'Total Records',
                              value: '$totalRecords Activities',
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              height: 55,
                              width: 1,
                              color: AppColors.borderColor,
                            ),
                          ),
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.calendar_month_outlined,
                              title: 'Plan Duration',
                              value: planDuration,
                            ),
                          ),
                        ],
                      ),
              ),

              SizedBox(height: AppSpacing.mobileMediumSpace),

              // Existing Reusable Recent Activity Widget
              Expanded(
                child: activities.isEmpty
                    ? Center(
                        child: ResponsiveText(
                          text: 'No activity records available.',
                          type: AppTextType.body,
                        ),
                      )
                    : SingleChildScrollView(
                        child: RecentActivityCard(activities: activities),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Summary Item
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
