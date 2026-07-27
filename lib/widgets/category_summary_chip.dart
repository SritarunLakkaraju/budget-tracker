import 'package:flutter/material.dart';

import '../utils/category_utils.dart';
import '../utils/currency_formatter.dart';

/// Read-only pill shown in Home's horizontal category row: icon + category
/// name + amount spent this month. Purely informational (tap does nothing
/// destructive — reserved for a future drill-down).
class CategorySummaryChip extends StatelessWidget {
  const CategorySummaryChip({
    super.key,
    required this.category,
    required this.amount,
  });

  final String category;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final color = CategoryUtils.colorFor(category);
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: color.withValues(alpha: 0.18),
            child: Icon(CategoryUtils.iconFor(category), color: color, size: 15),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category, style: Theme.of(context).textTheme.labelMedium),
              Text(
                CurrencyFormatter.formatCompact(amount),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
