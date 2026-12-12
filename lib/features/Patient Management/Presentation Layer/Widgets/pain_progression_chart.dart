import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class PainProgressionChart extends StatelessWidget {
  final List<double> painScores;
  final List<String> days;

  const PainProgressionChart({
    super.key,
    required this.painScores,
    this.days = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final chartSpots = List.generate(
      painScores.length,
      (index) => FlSpot(index.toDouble(), painScores[index]),
    );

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
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (days.length - 1).toDouble(),
              minY: 0,
              maxY: 10,

              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 2,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: AppColors.borderColor, strokeWidth: 0.7),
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
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: CommonTextStyles.smallBody.copyWith(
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

                      if (index < 0 || index >= days.length) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          days[index],
                          style: CommonTextStyles.smallBody.copyWith(
                            color: AppColors.textColor,
                          ),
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
                    show: true,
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
        ),
      ),
    );
  }
}
