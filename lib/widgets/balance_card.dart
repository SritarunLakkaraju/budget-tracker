import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/month_summary.dart';
import '../theme/app_theme.dart';
import 'animated_counter.dart';

/// The hero card at the top of Home: total balance for the selected month
/// with a count-up animation, plus income/expense sub-totals. Uses a
/// gradient derived from the primary color so it reads as the app's most
/// important surface.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total balance',
            style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.8), fontSize: 14),
          ),
          const SizedBox(height: 6),
          AnimatedCurrencyCounter(
            value: summary.balance,
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _SummaryColumn(
                  icon: Icons.arrow_downward_rounded,
                  iconColor: money.income,
                  label: 'Income',
                  value: summary.income,
                  textColor: scheme.onPrimary,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: scheme.onPrimary.withValues(alpha: 0.24),
              ),
              Expanded(
                child: _SummaryColumn(
                  icon: Icons.arrow_upward_rounded,
                  iconColor: money.expense,
                  label: 'Expense',
                  value: summary.expense,
                  textColor: scheme.onPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }
}

class _SummaryColumn extends StatelessWidget {
  const _SummaryColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final double value;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.24), shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(color: textColor.withValues(alpha: 0.75), fontSize: 12),
                ),
                AnimatedCurrencyCounter(
                  value: value,
                  duration: const Duration(milliseconds: 700),
                  style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
