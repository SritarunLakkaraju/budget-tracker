import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../models/month_summary.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_model.dart';
import '../utils/date_utils.dart';
import 'firestore_providers.dart';
import 'month_provider.dart';

/// All transactions that fall within the currently selected month,
/// re-derived automatically whenever the transaction stream or the
/// selected month changes.
final selectedMonthTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final transactions = ref.watch(transactionsStreamProvider).valueOrNull ?? [];
  return transactions.where((t) => AppDateUtils.isInMonth(t.date, month)).toList();
});

/// Income/expense/balance totals for the selected month, used by the
/// animated balance card on Home.
final monthSummaryProvider = Provider<MonthSummary>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final transactions = ref.watch(selectedMonthTransactionsProvider);

  double income = 0;
  double expense = 0;
  for (final t in transactions) {
    if (t.isIncome) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }
  return MonthSummary(month: month, income: income, expense: expense);
});

/// Total expense per category for the selected month, sorted highest
/// first. Powers the category chips row and the analytics donut chart.
final categoryExpenseSummaryProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(selectedMonthTransactionsProvider);
  final totals = <String, double>{};
  for (final t in transactions) {
    if (t.isExpense) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
  }
  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(sorted);
});

/// The most recent transactions in the selected month, for the Home
/// screen's "recent transactions" preview (already newest-first from
/// Firestore's `orderBy(date, descending: true)`).
final recentTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final transactions = ref.watch(selectedMonthTransactionsProvider);
  return transactions.take(5).toList();
});

/// Income vs. expense totals for the selected month and the 5 preceding
/// it (6 months total, oldest first), for the analytics bar chart.
final last6MonthsSummaryProvider = Provider<List<MonthSummary>>((ref) {
  final selected = ref.watch(selectedMonthProvider);
  final allTransactions = ref.watch(transactionsStreamProvider).valueOrNull ?? [];

  final months = List.generate(
    6,
    (i) => AppDateUtils.addMonths(selected, -(5 - i)),
  );

  return months.map((month) {
    double income = 0;
    double expense = 0;
    for (final t in allTransactions) {
      if (AppDateUtils.isInMonth(t.date, month)) {
        if (t.isIncome) {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }
    }
    return MonthSummary(month: month, income: income, expense: expense);
  }).toList();
});

/// Daily expense totals across the selected month, keyed by day-of-month,
/// for the analytics line chart. Days with no spending are included as 0
/// so the line reflects the full month.
final dailySpendingTrendProvider = Provider<Map<int, double>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final transactions = ref.watch(selectedMonthTransactionsProvider);
  final daysInMonth = AppDateUtils.endOfMonth(month).day;

  final totals = {for (var d = 1; d <= daysInMonth; d++) d: 0.0};
  for (final t in transactions) {
    if (t.isExpense) {
      totals[t.date.day] = (totals[t.date.day] ?? 0) + t.amount;
    }
  }
  return totals;
});

/// Current filter state for the Transactions list screen's filter bar.
final transactionFilterProvider =
    StateProvider<TransactionFilter>((ref) => TransactionFilter.empty);

/// All transactions (not restricted to the selected month) with the
/// current filter bar selections applied, newest first, for the full
/// Transactions list screen.
final filteredTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).valueOrNull ?? [];
  final filter = ref.watch(transactionFilterProvider);

  return transactions.where((t) {
    if (filter.category != null && t.category != filter.category) return false;
    if (filter.type != null && t.type != filter.type) return false;
    if (filter.dateRange != null) {
      final start = filter.dateRange!.start;
      final end = filter.dateRange!.end;
      if (t.date.isBefore(start) || t.date.isAfter(end)) return false;
    }
    return true;
  }).toList();
});

/// [filteredTransactionsProvider] grouped by calendar day, preserving the
/// newest-first order, for the sticky-header grouped list.
final groupedFilteredTransactionsProvider =
    Provider<List<MapEntry<DateTime, List<TransactionModel>>>>((ref) {
  final transactions = ref.watch(filteredTransactionsProvider);

  final groups = <DateTime, List<TransactionModel>>{};
  for (final t in transactions) {
    final day = DateTime(t.date.year, t.date.month, t.date.day);
    groups.putIfAbsent(day, () => []).add(t);
  }

  final entries = groups.entries.toList()
    ..sort((a, b) => b.key.compareTo(a.key));
  return entries;
});

/// All categories seen so far (built-in + any custom ones typed by the
/// user), for the filter bar's category chip list.
final allCategoriesProvider = Provider<List<String>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).valueOrNull ?? [];
  final categories = <String>{
    ...AppConstants.expenseCategories,
    ...AppConstants.incomeCategories,
    ...transactions.map((t) => t.category),
  };
  return categories.toList();
});
