import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/date_utils.dart';

/// A monthly spending limit for one category.
///
/// Mirrors the `budgets` Firestore document shape:
/// ```
/// { category, monthlyLimit, month }
/// ```
/// [month] is a "yyyy-MM" string, e.g. "2026-07", so each category can have
/// a different (or absent) limit per month.
class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    required this.month,
  });

  final String id;
  final String category;
  final double monthlyLimit;
  final String month;

  factory BudgetModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return BudgetModel(
      id: doc.id,
      category: data['category'] as String? ?? 'Other',
      monthlyLimit: (data['monthlyLimit'] as num?)?.toDouble() ?? 0,
      month: data['month'] as String? ?? AppDateUtils.monthKey(DateTime.now()),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'category': category,
      'monthlyLimit': monthlyLimit,
      'month': month,
    };
  }

  BudgetModel copyWith({double? monthlyLimit}) {
    return BudgetModel(
      id: id,
      category: category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      month: month,
    );
  }
}
