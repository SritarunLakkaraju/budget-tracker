import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Central currency formatting helper. Every widget that displays money
/// should go through this class so changing [AppConstants.currencySymbol]
/// updates the whole app in one place.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _format = NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _formatNoDecimals = NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  /// e.g. ₹1,234.56
  static String format(double amount) => _format.format(amount);

  /// e.g. ₹1,234 — used in tight spaces like chips and chart labels.
  static String formatCompact(double amount) => _formatNoDecimals.format(amount);

  /// Signed format for transaction rows: "+₹500.00" or "-₹120.00".
  static String formatSigned(double amount, {required bool isIncome}) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${_format.format(amount.abs())}';
  }
}
