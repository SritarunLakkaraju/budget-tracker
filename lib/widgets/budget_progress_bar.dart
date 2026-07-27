import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/budget_progress.dart';
import '../theme/app_theme.dart';
import '../utils/category_utils.dart';
import '../utils/currency_formatter.dart';

/// A linear budget progress row: category name, spent/limit label, and an
/// animated fill bar that eases to its new width and shifts color from the
/// category's own color, to amber near the limit, to red over budget.
/// Over-budget rows also get a subtle one-shot color pulse to draw the eye.
class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({super.key, required this.progress});

  final BudgetProgress progress;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final scheme = Theme.of(context).colorScheme;
    final baseColor = CategoryUtils.colorFor(progress.category);
    final barColor = progress.isOverBudget
        ? money.expense
        : progress.isNearLimit
            ? money.warning
            : baseColor;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(CategoryUtils.iconFor(progress.category), size: 18, color: baseColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                progress.category,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${CurrencyFormatter.formatCompact(progress.spent)} / ${CurrencyFormatter.formatCompact(progress.limit)}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: progress.isOverBudget ? money.expense : scheme.onSurfaceVariant,
                    fontWeight: progress.isOverBudget ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Container(height: 10, color: scheme.surfaceContainerHighest),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress.clampedFraction),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    child: Container(height: 10, color: barColor),
                  );
                },
              ),
            ],
          ),
        ),
        if (progress.isOverBudget) ...[
          const SizedBox(height: 4),
          Text(
            'Over budget by ${CurrencyFormatter.formatCompact(progress.spent - progress.limit)}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: money.expense),
          ),
        ],
      ],
    );

    if (!progress.isOverBudget) return content;

    // One-shot warning pulse: a gentle horizontal shake plus a color flash,
    // played once when an over-budget row first appears on screen.
    return content
        .animate(onPlay: (c) => c.forward())
        .shake(hz: 3, duration: 500.ms, curve: Curves.easeInOut)
        .custom(
          duration: 900.ms,
          curve: Curves.easeOut,
          builder: (context, value, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: money.expenseContainer.withValues(alpha: (1 - value) * 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: child,
          ),
        );
  }
}
