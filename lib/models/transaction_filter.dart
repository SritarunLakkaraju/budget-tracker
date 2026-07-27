import 'package:flutter/material.dart' show DateTimeRange;

/// Filter state for the Transactions list screen's filter bar.
/// `null` fields mean "no filter applied" for that dimension.
class TransactionFilter {
  const TransactionFilter({
    this.category,
    this.type,
    this.dateRange,
  });

  final String? category;
  final String? type; // 'income' | 'expense'
  final DateTimeRange? dateRange;

  bool get isActive => category != null || type != null || dateRange != null;

  TransactionFilter copyWith({
    String? category,
    bool clearCategory = false,
    String? type,
    bool clearType = false,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
  }) {
    return TransactionFilter(
      category: clearCategory ? null : (category ?? this.category),
      type: clearType ? null : (type ?? this.type),
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
    );
  }

  static const empty = TransactionFilter();
}
