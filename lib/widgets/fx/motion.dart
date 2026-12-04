import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared, restrained entrance motion so every screen arrives the same way.
///
/// Durations and curves follow one rule: things enter on a decelerating
/// `easeOutCubic` (fast start, gentle landing) over ~400ms, with small
/// distances — content *settles* into place rather than flying in.
extension Reveal on Widget {
  /// Fades in while rising a few pixels, staggered by [index] so lists
  /// cascade softly from top to bottom.
  Widget reveal(int index, {int staggerMs = 45, int maxStagger = 8}) {
    final delay = (staggerMs * index.clamp(0, maxStagger)).ms;
    return animate(delay: delay)
        .fadeIn(duration: 420.ms, curve: Curves.easeOutCubic)
        .moveY(begin: 14, end: 0, duration: 480.ms, curve: Curves.easeOutCubic);
  }

  /// For hero blocks: fade in while easing up from 96% scale.
  Widget revealScale({Duration delay = Duration.zero}) {
    return animate(delay: delay)
        .fadeIn(duration: 450.ms, curve: Curves.easeOutCubic)
        .scale(
          begin: const Offset(0.96, 0.96),
          end: const Offset(1, 1),
          duration: 520.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
