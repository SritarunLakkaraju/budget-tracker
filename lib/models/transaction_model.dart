import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';

/// A single income or expense entry.
///
/// Mirrors the `transactions` Firestore document shape exactly:
/// ```
/// { title, amount, type, category, note, date, createdAt }
/// ```
/// [amount] is always stored positive — sign is derived from [type].
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String title;
  final double amount;
  final String type; // AppConstants.typeIncome | AppConstants.typeExpense
  final String category;
  final String note;
  final DateTime date;
  final DateTime createdAt;

  bool get isIncome => type == AppConstants.typeIncome;
  bool get isExpense => type == AppConstants.typeExpense;

  /// Signed amount: positive for income, negative for expense. Handy for
  /// summing totals directly with `fold`.
  double get signedAmount => isIncome ? amount : -amount;

  /// Deletion is only allowed within 24 hours of the entry being created —
  /// based on [createdAt] (when it was entered), not [date] (which the user
  /// can backdate), so the window can't be gamed by picking an old date.
  bool get canDelete => DateTime.now().difference(createdAt) <= const Duration(hours: 24);

  factory TransactionModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return TransactionModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      type: data['type'] as String? ?? AppConstants.typeExpense,
      category: data['category'] as String? ?? 'Other',
      note: data['note'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TransactionModel copyWith({
    String? title,
    double? amount,
    String? type,
    String? category,
    String? note,
    DateTime? date,
  }) {
    return TransactionModel(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }
}
