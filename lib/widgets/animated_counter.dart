import 'package:flutter/material.dart';

import '../utils/currency_formatter.dart';

/// Animates a currency value counting up (or down) from its previous value
/// to [value] whenever it changes, using an implicit [TweenAnimationBuilder].
/// Used for the big balance figure on the Home dashboard.
class AnimatedCurrencyCounter extends StatelessWidget {
  const AnimatedCurrencyCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
    this.maxLines,
    this.overflow,
  });

  final double value;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        return Text(
          CurrencyFormatter.format(animatedValue),
          style: style,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}
