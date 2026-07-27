import 'package:intl/intl.dart';

/// Date helpers shared across screens: month-key formatting (the format
/// stored in the `budgets` collection), display labels, and day grouping
/// for the transactions list.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat monthKeyFormat = DateFormat('yyyy-MM');
  static final DateFormat monthLabelFormat = DateFormat('MMMM yyyy');
  static final DateFormat dayHeaderFormat = DateFormat('EEEE, d MMM');
  static final DateFormat shortDateFormat = DateFormat('d MMM yyyy');
  static final DateFormat monthShortFormat = DateFormat('MMM');

  /// Formats a [DateTime] as "2026-07", matching the `budgets.month` field.
  static String monthKey(DateTime date) => monthKeyFormat.format(date);

  /// "July 2026"
  static String monthLabel(DateTime date) => monthLabelFormat.format(date);

  /// Human-friendly group header used above each day's transactions.
  static String dayHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return dayHeaderFormat.format(date);
  }

  /// True if [date] falls within the given [month] (first day of month).
  static bool isInMonth(DateTime date, DateTime month) {
    return date.year == month.year && date.month == month.month;
  }

  static DateTime startOfMonth(DateTime month) =>
      DateTime(month.year, month.month, 1);

  static DateTime endOfMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 1).subtract(const Duration(milliseconds: 1));

  static DateTime addMonths(DateTime month, int delta) =>
      DateTime(month.year, month.month + delta, 1);

  /// True if [a] and [b] are on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
