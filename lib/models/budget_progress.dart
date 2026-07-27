/// Combines a category's budget limit with its actual spend for a month —
/// computed client-side by joining [BudgetModel] with the transaction
/// totals, never stored directly in Firestore.
class BudgetProgress {
  const BudgetProgress({
    required this.category,
    required this.limit,
    required this.spent,
  });

  final String category;
  final double limit;
  final double spent;

  /// 0.0–1.0+, uncapped so callers can tell over-budget apart from exactly-at-limit.
  double get rawFraction => limit <= 0 ? 0 : spent / limit;

  /// Clamped 0.0–1.0 for progress bar widths/fills.
  double get clampedFraction => rawFraction.clamp(0.0, 1.0);

  bool get isOverBudget => limit > 0 && spent > limit;

  /// Within 80% of the limit but not yet over — shown amber.
  bool get isNearLimit => !isOverBudget && rawFraction >= 0.8;

  double get remaining => limit - spent;
}
