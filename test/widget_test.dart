// Unit tests for the app's pure formatting/date-math helpers.
//
// The app's root widget (BudgetTrackerApp) calls Firebase.initializeApp in
// main(), so a full widget test would need a mocked Firebase platform
// channel to pump it. These tests instead cover the plain-Dart logic that
// doesn't depend on Firebase at all — currency formatting and month math —
// which is where regressions are most likely to slip in unnoticed.

import 'package:budget_tracker/models/transaction_model.dart';
import 'package:budget_tracker/utils/currency_formatter.dart';
import 'package:budget_tracker/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel _txCreatedAgo(Duration age) {
  return TransactionModel(
    id: 't1',
    title: 'Test',
    amount: 100,
    type: 'expense',
    category: 'Other',
    date: DateTime.now(),
    createdAt: DateTime.now().subtract(age),
  );
}

void main() {
  group('CurrencyFormatter', () {
    test('formats positive amounts with the ₹ symbol', () {
      expect(CurrencyFormatter.format(1234.5), contains('₹'));
      expect(CurrencyFormatter.format(1234.5), contains('1,234.50'));
    });

    test('formatSigned prefixes + for income and - for expense', () {
      expect(CurrencyFormatter.formatSigned(500, isIncome: true), startsWith('+'));
      expect(CurrencyFormatter.formatSigned(500, isIncome: false), startsWith('-'));
    });
  });

  group('AppDateUtils', () {
    test('monthKey formats as yyyy-MM', () {
      expect(AppDateUtils.monthKey(DateTime(2026, 7, 25)), '2026-07');
    });

    test('isInMonth matches year and month, ignoring day', () {
      final month = DateTime(2026, 7);
      expect(AppDateUtils.isInMonth(DateTime(2026, 7, 1), month), isTrue);
      expect(AppDateUtils.isInMonth(DateTime(2026, 7, 31), month), isTrue);
      expect(AppDateUtils.isInMonth(DateTime(2026, 8, 1), month), isFalse);
    });

    test('addMonths rolls over year boundaries', () {
      final result = AppDateUtils.addMonths(DateTime(2026, 12, 1), 1);
      expect(result.year, 2027);
      expect(result.month, 1);
    });

    test('endOfMonth returns the last millisecond of the month', () {
      final end = AppDateUtils.endOfMonth(DateTime(2026, 2, 1));
      expect(end.month, 2);
      expect(end.day, 28); // 2026 is not a leap year
    });
  });

  group('TransactionModel.canDelete', () {
    test('is deletable just after creation', () {
      expect(_txCreatedAgo(const Duration(minutes: 1)).canDelete, isTrue);
    });

    test('is deletable right up to the 24-hour boundary', () {
      expect(_txCreatedAgo(const Duration(hours: 23, minutes: 59)).canDelete, isTrue);
    });

    test('is not deletable once past 24 hours', () {
      expect(_txCreatedAgo(const Duration(hours: 24, minutes: 1)).canDelete, isFalse);
    });
  });
}
