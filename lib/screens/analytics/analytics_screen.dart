import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/budget_providers.dart';
import '../../providers/month_provider.dart';
import '../../providers/transaction_providers.dart';
import '../../widgets/budget_progress_bar.dart';
import '../../widgets/charts/category_donut_chart.dart';
import '../../widgets/charts/daily_spending_line_chart.dart';
import '../../widgets/charts/income_expense_bar_chart.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/month_selector.dart';

/// Insights tab: category donut, 6-month income/expense comparison, a
/// daily spending trend line, and per-category budget progress — all for
/// the month picked by the same [MonthSelector] used on Home, so both tabs
/// always agree on which month is being viewed.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final categoryTotals = ref.watch(categoryExpenseSummaryProvider);
    final last6Months = ref.watch(last6MonthsSummaryProvider);
    final dailyTotals = ref.watch(dailySpendingTrendProvider);
    final budgetProgress = ref.watch(budgetProgressListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          MonthSelector(
            month: month,
            onPrevious: () => ref.read(selectedMonthProvider.notifier).previous(),
            onNext: () => ref.read(selectedMonthProvider.notifier).next(),
          ),
          const SizedBox(height: 24),
          _SectionCard(
            title: 'Spending by category',
            child: CategoryDonutChart(categoryTotals: categoryTotals),
          ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Income vs. expense — last 6 months',
            child: IncomeExpenseBarChart(months: last6Months),
          ).animate().fadeIn(delay: 80.ms, duration: 350.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Daily spending trend',
            child: DailySpendingLineChart(dailyTotals: dailyTotals),
          ).animate().fadeIn(delay: 160.ms, duration: 350.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Budget progress',
            child: budgetProgress.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: EmptyState(
                      icon: Icons.pie_chart_outline_rounded,
                      title: 'No budgets set for this month',
                      message: 'Set category limits in the Budgets tab to track progress here.',
                    ),
                  )
                : Column(
                    children: List.generate(budgetProgress.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: BudgetProgressBar(progress: budgetProgress[index])
                            .animate()
                            .fadeIn(delay: (60 * index).ms, duration: 300.ms)
                            .slideX(begin: 0.05, end: 0),
                      );
                    }),
                  ),
          ).animate().fadeIn(delay: 240.ms, duration: 350.ms).slideY(begin: 0.06, end: 0),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
