import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'fx/soft_illustration.dart';

/// Friendly placeholder shown whenever a list has nothing to display yet:
/// a small calm illustration with the copy fading in underneath.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SoftIllustration(icon: icon, size: 140),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 450.ms, curve: Curves.easeOutCubic)
        .moveY(begin: 12, end: 0, duration: 500.ms, curve: Curves.easeOutCubic);
  }
}
