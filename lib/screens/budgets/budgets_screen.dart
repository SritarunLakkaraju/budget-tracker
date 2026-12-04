import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../../models/budget_model.dart';
import '../../models/budget_progress.dart';
import '../../providers/budget_providers.dart';
import '../../providers/firestore_providers.dart';
import '../../providers/month_provider.dart';
import '../../providers/transaction_providers.dart';
import '../../utils/category_utils.dart';
import '../../utils/date_utils.dart';
import '../../widgets/budget_progress_bar.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/fx/motion.dart';
import '../../widgets/fx/surface_card.dart';
import '../../widgets/fx/soft_icon.dart';

/// Lets the user set a monthly spending limit per category and see live
/// progress against it. Reuses the same [selectedMonthProvider] as Home
/// and Analytics so a limit set for "July 2026" tracks spending from that
/// same month everywhere else in the app.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final budgets = ref.watch(selectedMonthBudgetsProvider);
    final spentByCategory = ref.watch(categoryExpenseSummaryProvider);
    final budgetedCategories = budgets.map((b) => b.category).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, AppConstants.navClearance),
        children: [
          MonthSelector(
            month: month,
            onPrevious: () => ref.read(selectedMonthProvider.notifier).previous(),
            onNext: () => ref.read(selectedMonthProvider.notifier).next(),
          ),
          const SizedBox(height: 24),
          ...List.generate(AppConstants.expenseCategories.length, (index) {
            final category = AppConstants.expenseCategories[index];
            final hasBudget = budgetedCategories.contains(category);
            final budget = budgets.firstWhere(
              (b) => b.category == category,
              orElse: () => BudgetModel(
                id: '',
                category: category,
                monthlyLimit: 0,
                month: AppDateUtils.monthKey(month),
              ),
            );
            final spent = spentByCategory[category] ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _BudgetCategoryCard(
                category: category,
                hasBudget: hasBudget,
                progress: BudgetProgress(category: category, limit: budget.monthlyLimit, spent: spent),
                onEdit: () => _showSetLimitDialog(
                  context,
                  ref,
                  category: category,
                  month: month,
                  currentLimit: hasBudget ? budget.monthlyLimit : null,
                ),
              ),
            ).reveal(index, staggerMs: 45);
          }),
        ],
      ),
    );
  }

  Future<void> _showSetLimitDialog(
    BuildContext context,
    WidgetRef ref, {
    required String category,
    required DateTime month,
    double? currentLimit,
  }) async {
    final controller = TextEditingController(
      text: currentLimit != null && currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
    );

    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$category budget'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixText: '${AppConstants.currencySymbol} ',
            labelText: 'Monthly limit',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              Navigator.pop(ctx, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result > 0) {
      await ref.read(firestoreServiceProvider).setBudget(
            category: category,
            monthlyLimit: result,
            month: AppDateUtils.monthKey(month),
          );
    }
  }
}

class _BudgetCategoryCard extends StatelessWidget {
  const _BudgetCategoryCard({
    required this.category,
    required this.hasBudget,
    required this.progress,
    required this.onEdit,
  });

  final String category;
  final bool hasBudget;
  final BudgetProgress progress;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final color = CategoryUtils.colorFor(category);

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      tint: hasBudget ? color : null,
      child: hasBudget
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: BudgetProgressBar(progress: progress)),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  tooltip: 'Edit limit',
                ),
              ],
            )
          : Row(
              children: [
                SoftIcon(icon: CategoryUtils.iconFor(category), color: color, size: 38),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(category, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                ),
                FilledButton.tonalIcon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Set limit'),
                ),
              ],
            ),
    );
  }
}
