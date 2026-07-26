import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.expenses,
    this.income,
  });

  final Map<int, double> expenses;
  final Map<int, double>? income;

  @override
  Widget build(BuildContext context) {
    final months = List.generate(12, (i) => i + 1);
    final maxVal = [
      ...expenses.values,
      if (income != null) ...income!.values,
    ].fold(0.0, (a, b) => a > b ? a : b);
    final maxY = maxVal > 0 ? maxVal * 1.2 : 100.0;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const labels = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                  final i = value.toInt() - 1;
                  if (i < 0 || i >= 12) return const SizedBox.shrink();
                  return Text(labels[i], style: const TextStyle(fontSize: 10));
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: months.map((m) {
            return BarChartGroupData(
              x: m,
              barRods: [
                BarChartRodData(
                  toY: expenses[m] ?? 0,
                  color: AppColors.danger,
                  width: 8,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
                if (income != null)
                  BarChartRodData(
                    toY: income![m] ?? 0,
                    color: AppColors.accent,
                    width: 8,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
