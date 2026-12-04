/// Single source of truth for app-wide constants.
///
/// Change [currencySymbol] and [currencyLocale] here to switch currencies —
/// every screen formats money through [AppConstants], never hardcoded.
class AppConstants {
  AppConstants._();

  /// Symbol shown before every amount in the app.
  static const String currencySymbol = '₹';

  /// Locale used for [intl] number/date formatting.
  static const String currencyLocale = 'en_IN';

  /// Firestore collection names.
  static const String transactionsCollection = 'transactions';
  static const String budgetsCollection = 'budgets';

  /// Transaction types.
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';

  /// Categories available across the app, in display order.
  /// Each category maps to an icon + color in `utils/category_utils.dart`.
  static const List<String> expenseCategories = [
    'Food',
    'Groceries',
    'Rent',
    'Transport',
    'Shopping',
    'Entertainment',
    'Health',
    'Utilities',
    'Education',
    'Travel',
    'Other',
  ];

  static const List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Refund',
    'Other',
  ];

  /// App-wide corner radius used across cards, sheets, and chips.
  static const double radiusLarge = 24;
  static const double radiusMedium = 16;
  static const double radiusSmall = 12;

  /// Bottom space every tab leaves so content (and FABs) clear the
  /// floating glass nav bar.
  static const double navClearance = 120;
  static const double fabNavOffset = 92;
}
