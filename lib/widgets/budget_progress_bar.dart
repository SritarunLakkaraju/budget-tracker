import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'fx/soft_icon.dart';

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
            SoftIcon(icon: CategoryUtils.iconFor(progress.category), color: baseColor, size: 30),
            const SizedBox(width: 10),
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
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress.clampedFraction),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              );
            },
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

    // Over budget: a single soft rose wash fades in behind the row.
    return content.animate().custom(
          duration: 700.ms,
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: money.expenseContainer.withValues(alpha: value * 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(padding: const EdgeInsets.all(2), child: child),
          ),
        );
  }
}
