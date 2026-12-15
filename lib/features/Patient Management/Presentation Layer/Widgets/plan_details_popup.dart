import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/plan_summary_card.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/assigned_exercise_tiles.dart';

class PatientPlanDetails extends StatelessWidget {
  const PatientPlanDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;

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
                : AppSpacing.tabletMediumSpace,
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
                  const SizedBox(width: 12),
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
                              text: 'Knee Rehabilitation Plan',
                              type: AppTextType.cardTitle,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE1F6E9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: ResponsiveText(
                                text: 'Active',
                                type: AppTextType.status,
                                customStyle: CommonTextStyles.smallBody
                                    .copyWith(
                                      color: const Color(0xFF087A36),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),

                        ResponsiveText(
                          text: 'Assigned: 10 Oct 2026',
                          type: AppTextType.body,
                        ),
                        ResponsiveGap(
                          mobile: AppSpacing.mobileSmallSpace,
                          tablet: AppSpacing.tabletSmallSpace,
                          web: AppSpacing.webSmallSpace,
                        ),
                      ],
                    );

                    final frequency = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.primaryColor,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ResponsiveText(
                              text: 'Frequency',
                              type: AppTextType.smallBody,
                            ),
                            ResponsiveText(
                              text: '3 Times/Week',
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
                          SizedBox(height: AppSpacing.mobileMediumSpace),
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
                        child: const PlanSummaryCard(
                          icon: Icons.fitness_center,
                          value: '3',
                          label: 'Exercises',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: const PlanSummaryCard(
                          icon: Icons.layers_outlined,
                          value: '3',
                          label: 'Sets',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: const PlanSummaryCard(
                          icon: Icons.autorenew,
                          value: '10',
                          label: 'Reps',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: const PlanSummaryCard(
                          icon: Icons.timer_outlined,
                          value: '15 Sec',
                          label: 'Hold (Default)',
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
                text: 'Assigned Exercises (3)',
                type: AppTextType.sectionHeading,
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              const AssignedExerciseTile(
                title: 'Quadriceps Set',
                description:
                    'Tighten the thigh muscle and hold for the specified time.',
                sets: '3',
                reps: '10',
                holdDuration: '15 Sec',
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              const AssignedExerciseTile(
                title: 'Straight Leg Raise',
                description: 'Keep your knee straight and slowly lift your leg up, then lower it.',
                sets: '3',
                reps: '10',
                holdDuration: '15 Sec',
              ),

              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              const AssignedExerciseTile(
                title: 'Heel Slide',
                description:
                    'Slide your heel toward your buttocks, then slowly return.',
                sets: '3',
                reps: '10',
                holdDuration: '15 Sec',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
