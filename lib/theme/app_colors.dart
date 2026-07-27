import 'package:flutter/material.dart';

/// Custom color roles that Material 3's [ColorScheme] doesn't provide out of
/// the box: the income (green) and expense (red/coral) accent families.
///
/// Registered as a [ThemeExtension] so `Theme.of(context).extension<MoneyColors>()`
/// gives the right shade automatically in both light and dark mode.
@immutable
class MoneyColors extends ThemeExtension<MoneyColors> {
  const MoneyColors({
    required this.income,
    required this.incomeContainer,
    required this.onIncomeContainer,
    required this.expense,
    required this.expenseContainer,
    required this.onExpenseContainer,
    required this.warning,
    required this.warningContainer,
  });

  final Color income;
  final Color incomeContainer;
  final Color onIncomeContainer;
  final Color expense;
  final Color expenseContainer;
  final Color onExpenseContainer;
  final Color warning;
  final Color warningContainer;

  static const light = MoneyColors(
    income: Color(0xFF1F9D55),
    incomeContainer: Color(0xFFD6F5E3),
    onIncomeContainer: Color(0xFF0B4A26),
    expense: Color(0xFFE0554E),
    expenseContainer: Color(0xFFFCE0DE),
    onExpenseContainer: Color(0xFF6B120D),
    warning: Color(0xFFE8A317),
    warningContainer: Color(0xFFFCEBC2),
  );

  static const dark = MoneyColors(
    income: Color(0xFF4ADE80),
    incomeContainer: Color(0xFF15422A),
    onIncomeContainer: Color(0xFFB6F2CE),
    expense: Color(0xFFFF6B60),
    expenseContainer: Color(0xFF4A211E),
    onExpenseContainer: Color(0xFFFFD8D4),
    warning: Color(0xFFFBC02D),
    warningContainer: Color(0xFF453510),
  );

  @override
  MoneyColors copyWith({
    Color? income,
    Color? incomeContainer,
    Color? onIncomeContainer,
    Color? expense,
    Color? expenseContainer,
    Color? onExpenseContainer,
    Color? warning,
    Color? warningContainer,
  }) {
    return MoneyColors(
      income: income ?? this.income,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      onIncomeContainer: onIncomeContainer ?? this.onIncomeContainer,
      expense: expense ?? this.expense,
      expenseContainer: expenseContainer ?? this.expenseContainer,
      onExpenseContainer: onExpenseContainer ?? this.onExpenseContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
    );
  }

  @override
  MoneyColors lerp(ThemeExtension<MoneyColors>? other, double t) {
    if (other is! MoneyColors) return this;
    return MoneyColors(
      income: Color.lerp(income, other.income, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      onIncomeContainer:
          Color.lerp(onIncomeContainer, other.onIncomeContainer, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseContainer:
          Color.lerp(expenseContainer, other.expenseContainer, t)!,
      onExpenseContainer:
          Color.lerp(onExpenseContainer, other.onExpenseContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
    );
  }
}

/// Brand seed color used to derive the whole Material 3 palette.
const Color kSeedColor = Color(0xFF4F6BFF);
