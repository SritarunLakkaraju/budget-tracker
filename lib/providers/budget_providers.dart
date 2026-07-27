import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/budget_model.dart';
import '../models/budget_progress.dart';
import '../utils/date_utils.dart';
import 'firestore_providers.dart';
import 'month_provider.dart';
import 'transaction_providers.dart';

/// Budget documents belonging to the currently selected month only.
final selectedMonthBudgetsProvider = Provider<List<BudgetModel>>((ref) {
  final monthKey = AppDateUtils.monthKey(ref.watch(selectedMonthProvider));
  final budgets = ref.watch(budgetsStreamProvider).valueOrNull ?? [];
  return budgets.where((b) => b.month == monthKey).toList();
});

/// Joins each of the selected month's budgets with its actual spend
/// (from [categoryExpenseSummaryProvider]), sorted by highest spent
/// fraction first so the categories closest to (or over) their limit
/// float to the top of the Budgets screen.
final budgetProgressListProvider = Provider<List<BudgetProgress>>((ref) {
  final budgets = ref.watch(selectedMonthBudgetsProvider);
  final spentByCategory = ref.watch(categoryExpenseSummaryProvider);

  final progress = budgets
      .map((b) => BudgetProgress(
            category: b.category,
            limit: b.monthlyLimit,
            spent: spentByCategory[b.category] ?? 0,
          ))
      .toList()
    ..sort((a, b) => b.rawFraction.compareTo(a.rawFraction));

  return progress;
});
