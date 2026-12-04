import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import 'category_icon_circle.dart';
import 'fx/press_scale.dart';

/// A single transaction row: tinted category icon, title + note, and a
/// signed, color-coded amount, on a card that gently gives under the
/// finger ([PressScale]). Shared by Home and the full history list.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final TransactionModel transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final amountColor = transaction.isIncome ? money.income : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: PressScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          decoration: BoxDecoration(
            color: money.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: money.cardBorder),
          ),
          child: Row(
            children: [
              CategoryIconCircle(category: transaction.category, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaction.note.isNotEmpty ? transaction.note : transaction.category,
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.formatSigned(transaction.amount, isIncome: transaction.isIncome),
                style: textTheme.titleSmall?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
