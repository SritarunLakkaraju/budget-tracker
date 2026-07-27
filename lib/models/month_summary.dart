/// Aggregated income/expense totals for a single month. Computed
/// client-side from the transaction stream — not stored in Firestore.
class MonthSummary {
  const MonthSummary({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final double income;
  final double expense;

  double get balance => income - expense;
}
