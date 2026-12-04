import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/category_utils.dart';
import '../utils/currency_formatter.dart';
import 'fx/soft_icon.dart';

/// Small card in Home's horizontal category row: tinted icon, category
/// name, and the amount spent this month.
class CategorySummaryChip extends StatelessWidget {
  const CategorySummaryChip({super.key, required this.category, required this.amount});

  final String category;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: money.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: money.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftIcon(icon: CategoryUtils.iconFor(category), color: CategoryUtils.colorFor(category), size: 34),
          const Spacer(),
          Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Text(
            CurrencyFormatter.formatCompact(amount),
            maxLines: 1,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
