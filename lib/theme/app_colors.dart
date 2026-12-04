import 'package:flutter/material.dart';

/// Color roles Material 3's [ColorScheme] doesn't provide out of the box:
/// the income (soft mint) and expense (soft rose) families, plus the card
/// and background surfaces of the "Mist Blue" palette.
///
/// Registered as a [ThemeExtension] so `context.moneyColors` gives the right
/// shade automatically in both light and dark mode.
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
    required this.card,
    required this.cardBorder,
    required this.background,
    required this.shadow,
  });

  final Color income;
  final Color incomeContainer;
  final Color onIncomeContainer;
  final Color expense;
  final Color expenseContainer;
  final Color onExpenseContainer;
  final Color warning;
  final Color warningContainer;

  /// Card / panel fill.
  final Color card;

  /// Hairline border around cards.
  final Color cardBorder;

  /// Page background behind everything.
  final Color background;

  /// Tint used for the soft card shadow.
  final Color shadow;

  static const light = MoneyColors(
    income: Color(0xFF4FA88A),
    incomeContainer: Color(0xFFE3F3EC),
    onIncomeContainer: Color(0xFF1F5442),
    expense: Color(0xFFD9787F),
    expenseContainer: Color(0xFFFAE8E9),
    onExpenseContainer: Color(0xFF6E2B31),
    warning: Color(0xFFE0A75E),
    warningContainer: Color(0xFFFBF0DF),
    card: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFE6EAF0),
    background: Color(0xFFF4F6F9),
    shadow: Color(0xFF1E2430),
  );

  static const dark = MoneyColors(
    income: Color(0xFF6CC3A3),
    incomeContainer: Color(0xFF1D3530),
    onIncomeContainer: Color(0xFFC4EADB),
    expense: Color(0xFFE8959B),
    expenseContainer: Color(0xFF3A2427),
    onExpenseContainer: Color(0xFFF6D3D6),
    warning: Color(0xFFE8B979),
    warningContainer: Color(0xFF3A3020),
    card: Color(0xFF1A1F27),
    cardBorder: Color(0xFF262C36),
    background: Color(0xFF12151B),
    shadow: Color(0xFF000000),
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
    Color? card,
    Color? cardBorder,
    Color? background,
    Color? shadow,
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
      card: card ?? this.card,
      cardBorder: cardBorder ?? this.cardBorder,
      background: background ?? this.background,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  MoneyColors lerp(ThemeExtension<MoneyColors>? other, double t) {
    if (other is! MoneyColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return MoneyColors(
      income: l(income, other.income),
      incomeContainer: l(incomeContainer, other.incomeContainer),
      onIncomeContainer: l(onIncomeContainer, other.onIncomeContainer),
      expense: l(expense, other.expense),
      expenseContainer: l(expenseContainer, other.expenseContainer),
      onExpenseContainer: l(onExpenseContainer, other.onExpenseContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      card: l(card, other.card),
      cardBorder: l(cardBorder, other.cardBorder),
      background: l(background, other.background),
      shadow: l(shadow, other.shadow),
    );
  }
}

/// Brand seed color (dusty blue) used to derive the Material 3 palette.
const Color kSeedColor = Color(0xFF5B7DB1);
