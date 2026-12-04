import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../utils/category_utils.dart';
import '../../utils/currency_formatter.dart';

/// Donut chart of expense totals by category for the selected month.
/// [fl_chart]'s [PieChart] animates section size/angle changes on its own
/// via `swapAnimationDuration`, so segments grow in smoothly whenever the
/// underlying data (or the selected month) changes — no manual animation
/// controller needed.
class CategoryDonutChart extends StatefulWidget {
  const CategoryDonutChart({super.key, required this.categoryTotals});

  final Map<String, double> categoryTotals;

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final entries = widget.categoryTotals.entries.toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    if (entries.isEmpty || total == 0) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('No expenses this month yet')),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 64,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      setState(() {
                        _touchedIndex =
                            response?.touchedSection?.touchedSectionIndex;
                      });
                    },
                  ),
                  sections: List.generate(entries.length, (index) {
                    final entry = entries[index];
                    final isTouched = index == _touchedIndex;
                    final color = CategoryUtils.colorFor(entry.key);
                    return PieChartSectionData(
                      value: entry.value,
                      color: color,
                      radius: isTouched ? 34 : 28,
                      showTitle: false,
                    );
                  }),
                ),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
              ),
              // Center label: either the running total, or the touched
              // category's own amount when the user taps a segment.
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _touchedIndex != null ? entries[_touchedIndex!].key : 'Total spent',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatCompact(
                      _touchedIndex != null ? entries[_touchedIndex!].value : total,
                    ),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: entries.map((entry) {
            final color = CategoryUtils.colorFor(entry.key);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(entry.key, style: Theme.of(context).textTheme.labelSmall),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
