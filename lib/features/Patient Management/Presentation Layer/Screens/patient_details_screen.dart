import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/dashboard_summary_card.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Widgets/pain_progression_chart.dart';

class PatientDetailsScreen extends StatefulWidget {
  const PatientDetailsScreen({super.key});

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;

    final horizontalPadding = isMobile
        ? AppSpacing.mobileMediumSpace
        : isTablet
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: ResponsiveText(
          text: "Patient Details",
          type: AppTextType.sectionHeading,
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Scrollbar(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  Card(
                    color: AppColors.surfaceColor,
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.mobileSmallSpace),
                      child: Row(
                        children: [
                          // Patient Avatar
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.backgroundColor,
                            child: Icon(
                              Icons.person,
                              size: 45,
                              color: AppColors.primaryColor,
                            ),
                          ),

                          SizedBox(width: horizontalPadding),

                          // Patient Information
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ResponsiveText(
                                  text: 'Ayesha Khan',
                                  type: AppTextType.sectionHeading,
                                ),

                                ResponsiveGap(
                                  mobile: AppSpacing.mobileVerySmallSpace,
                                  tablet: AppSpacing.tabletVerySmallSpace,
                                  web: AppSpacing.webVerySmallSpace,
                                ),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      color: AppColors.secondaryColor,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: ResponsiveText(
                                        text: '+92 300 1234567',
                                        type: AppTextType.body,
                                      ),
                                    ),
                                  ],
                                ),

                                ResponsiveGap(
                                  mobile: AppSpacing.mobileVerySmallSpace,
                                  tablet: AppSpacing.tabletVerySmallSpace,
                                  web: AppSpacing.webVerySmallSpace,
                                ),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.email_outlined,
                                      color: AppColors.secondaryColor,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: ResponsiveText(
                                        text: 'ayesha.khan@email.com',
                                        type: AppTextType.body,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Divider and additional details
                          Container(
                            height: 85,
                            width: 1,
                            color: AppColors.borderColor,
                          ),

                          SizedBox(width: horizontalPadding),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ResponsiveGap(
                                  mobile: AppSpacing.mobileSmallSpace,
                                  tablet: AppSpacing.tabletSmallSpace,
                                  web: AppSpacing.webSmallSpace,
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.mobileSmallSpace,
                                    vertical: AppSpacing.mobileSmallSpace,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ResponsiveText(
                                    text: 'Existing',
                                    type: AppTextType.status,
                                    customStyle: TextStyle(
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                ResponsiveGap(
                                  mobile: AppSpacing.mobileVerySmallSpace,
                                  tablet: AppSpacing.tabletVerySmallSpace,
                                  web: AppSpacing.webVerySmallSpace,
                                ),

                                ResponsiveText(
                                  text: 'Age: 28 years',
                                  type: AppTextType.body,
                                ),

                                ResponsiveGap(
                                  mobile: AppSpacing.mobileVerySmallSpace,
                                  tablet: AppSpacing.tabletVerySmallSpace,
                                  web: AppSpacing.webVerySmallSpace,
                                ),

                                ResponsiveText(
                                  text: 'Gender: Female',
                                  type: AppTextType.body,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Progress Overview',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Exercise Completion',
                          icon: Icons.fitness_center,
                          iconColor: const Color(0xFF008F70),
                          iconBackgroundColor: AppColors.primaryColor
                              .withValues(alpha: 0.1),
                          value: '17/20',
                          showProgress: true,
                          progressValue: 0.78,
                          //description: 'Exercise completed',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Average Pain',
                          value: '3/10',
                          description: '',
                          icon: Icons.health_and_safety,
                          iconColor: Color(0xFF008F70),
                          iconBackgroundColor: AppColors.primaryColor
                              .withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Exercise Progress',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  // Exercise Progress Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width < 600
                            ? 12
                            : 20,
                        vertical: MediaQuery.sizeOf(context).width < 600
                            ? 12
                            : 16,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Clipboard Icon
                          Container(
                            height: MediaQuery.sizeOf(context).width < 600
                                ? 60
                                : 68,
                            width: MediaQuery.sizeOf(context).width < 600
                                ? 60
                                : 68,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.10,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.assignment_turned_in_outlined,
                              color: AppColors.primaryColor,
                              size: 34,
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Completed Exercises
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ResponsiveText(
                                  text: '17 / 20',
                                  type: AppTextType.mainHeading,
                                ),
                                ResponsiveText(
                                  text: 'Exercises Completed',
                                  type: AppTextType.body,
                                ),
                              ],
                            ),
                          ),

                          // Vertical Divider
                          Container(
                            height: 52,
                            width: 1,
                            color: AppColors.borderColor,
                          ),

                          const SizedBox(width: 14),

                          // Completion Rate
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ResponsiveText(
                                  text: '85%',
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
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Pain Progression (Last 7-days)',
                    type: AppTextType.sectionHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  // Pain Progression Chart
                  PainProgressionChart(
                    painScores: const [6, 5, 5.1, 4, 4.1, 3, 3.1],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Assigned Rehabilition Plan',
                    type: AppTextType.sectionHeading,
                  ),

                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.mobileMediumSpace,
                          vertical: AppSpacing.mobileSmallSpace,
                        ),
                        leading: Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.10,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.calendar_month_outlined,
                            color: AppColors.primaryColor,
                            size: 24,
                          ),
                        ),
                        title: ResponsiveText(
                          text: 'Knee Rehabilitation Plan',
                          type: AppTextType.cardTitle,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: ResponsiveText(
                            text:
                                '3 Exercises • 3 Sets • 10 Reps • 3 Times/Week',
                            type: AppTextType.smallBody,
                            maxLines: 2,
                          ),
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.mobileSmallSpace,
                            vertical: AppSpacing.mobileSmallSpace,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ResponsiveText(
                            text: 'Active',
                            type: AppTextType.status,
                            customStyle: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Recent Activity',
                    type: AppTextType.sectionHeading,
                  ),

                  // Pain Progression Chart
                ],
              ),
            ),
          ),
        ),
      ),
      //bottomNavigationBar: BottomNavigationBar(items: items),
    );
  }
}
