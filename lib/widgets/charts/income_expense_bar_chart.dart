import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/month_summary.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';

/// Grouped bar chart comparing income vs. expense across the selected
/// month and the 5 preceding it. Bars grow in from zero via `BarChart`'s
/// built-in `swapAnimationDuration`.
class IncomeExpenseBarChart extends StatelessWidget {
  const IncomeExpenseBarChart({super.key, required this.months});

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final maxValue = months
        .expand((m) => [m.income, m.expense])
        .fold<double>(0, (max, v) => v > max ? v : max);
    final maxY = maxValue == 0 ? 100.0 : maxValue * 1.25;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= months.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      AppDateUtils.monthShortFormat.format(months[index].month),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(months.length, (index) {
            final m = months[index];
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: m.income,
                  color: money.income,
                  width: 10,
                  borderRadius: BorderRadius.circular(5),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                ),
                BarChartRodData(
                  toY: m.expense,
                  color: money.expense,
                  width: 10,
                  borderRadius: BorderRadius.circular(5),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                ),
              ],
              barsSpace: 6,
            );
          }),
        ),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}
