import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';

class PainProgressionChart extends StatelessWidget {
  final String patientId;

  const PainProgressionChart({super.key, required this.patientId});

  String _getDayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Consumer<PatientActivityProvider>(
      builder: (context, activityProvider, child) {
        if (activityProvider.isLoading) {
          return const Card(
            child: SizedBox(
              height: 190,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (activityProvider.errorMessage != null) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: ResponsiveText(
                  text: 'Unable to load pain progression.',
                  type: AppTextType.body,
                ),
              ),
            ),
          );
        }

        // Get activities belonging to this patient.
        final activities = activityProvider.patientActivities
            .where(
              (activity) =>
                  activity.patientId == patientId &&
                  activity.painScore >= 1 &&
                  activity.painScore <= 10,
            )
            .toList();

        // Prepare the last seven calendar days.
        final today = DateUtils.dateOnly(DateTime.now());

        final lastSevenDays = List.generate(
          7,
          (index) => today.subtract(Duration(days: 6 - index)),
        );

        // Group pain scores by calendar date.
        final Map<String, List<int>> dailyPainScores = {};

        for (final activity in activities) {
          final date = DateUtils.dateOnly(activity.completedAt);

          final difference = today.difference(date).inDays;

          if (difference < 0 || difference > 6) {
            continue;
          }

          final key = '${date.year}-${date.month}-${date.day}';

          dailyPainScores.putIfAbsent(key, () => []);
          dailyPainScores[key]!.add(activity.painScore);
        }

        // Calculate daily averages and preserve missing days as gaps.
        final List<FlSpot> chartSpots = [];

        for (int index = 0; index < lastSevenDays.length; index++) {
          final date = lastSevenDays[index];

          final key = '${date.year}-${date.month}-${date.day}';

          final scores = dailyPainScores[key];

          if (scores == null || scores.isEmpty) {
            continue;
          }

          final average = scores.reduce((a, b) => a + b) / scores.length;

          chartSpots.add(FlSpot(index.toDouble(), average));
        }

        return Card(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              width < 600 ? 8 : 12,
              16,
              width < 600 ? 10 : 16,
              12,
            ),
            child: SizedBox(
              height: width < 600 ? 190 : 210,
              child: Stack(
                children: [
                  LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 6,
                      minY: 0,
                      maxY: 10,

                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 2,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.borderColor,
                          strokeWidth: 0.7,
                        ),
                      ),

                      borderData: FlBorderData(show: false),

                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 2,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) => ResponsiveText(
                              text: value.toInt().toString(),
                              type: AppTextType.smallBody,
                              customStyle: CommonTextStyles.smallBody.copyWith(
                                color: AppColors.textColor,
                              ),
                            ),
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();

                              if (index < 0 || index >= 7) {
                                return const SizedBox.shrink();
                              }

                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: ResponsiveText(
                                  text: _getDayName(lastSevenDays[index]),
                                  type: AppTextType.smallBody,
                                  customStyle: CommonTextStyles.smallBody
                                      .copyWith(color: AppColors.textColor),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      lineBarsData: [
                        LineChartBarData(
                          spots: chartSpots,
                          isCurved: true,
                          color: AppColors.primaryColor,
                          barWidth: 3,
                          isStrokeCapRound: true,

                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.surfaceColor,
                                strokeWidth: 2.5,
                                strokeColor: AppColors.primaryColor,
                              );
                            },
                          ),

                          belowBarData: BarAreaData(
                            show: chartSpots.isNotEmpty,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.primaryColor.withValues(alpha: 0.18),
                                AppColors.primaryColor.withValues(alpha: 0.02),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (chartSpots.isEmpty)
                    Center(
                      child: ResponsiveText(
                        text: 'No pain scores submitted in the last 7 days.',
                        type: AppTextType.body,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
