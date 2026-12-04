import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A calm illustration drawn in code for empty states and the login screen:
/// soft concentric rings in the accent tint, a white "card" disc holding
/// the icon, and three small colored dots that drift very slightly — just
/// enough motion to feel alive without drawing attention.
class SoftIllustration extends StatefulWidget {
  const SoftIllustration({super.key, required this.icon, this.size = 160});

  final IconData icon;
  final double size;

  @override
  State<SoftIllustration> createState() => _SoftIllustrationState();
}

class _SoftIllustrationState extends State<SoftIllustration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;
    final dark = context.isDarkMode;
    final ring = scheme.primary;

    final dots = [
      (color: money.income, angle: -0.6, r: 0.43, size: 0.07, phase: 0.0),
      (color: money.expense, angle: 2.4, r: 0.45, size: 0.055, phase: 2.1),
      (color: money.warning, angle: 4.1, r: 0.40, size: 0.05, phase: 4.2),
    ];

    return RepaintBoundary(
      child: SizedBox(
        width: s,
        height: s,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * 2 * math.pi;
            return Stack(
              alignment: Alignment.center,
              children: [
                for (final (i, f) in [1.0, 0.76, 0.54].indexed)
                  Container(
                    width: s * f,
                    height: s * f,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ring.withValues(alpha: (dark ? 0.06 : 0.05) + i * 0.03),
                    ),
                  ),
                // Center disc, floating a couple of pixels.
                Transform.translate(
                  offset: Offset(0, math.sin(t) * 2.5),
                  child: Container(
                    width: s * 0.36,
                    height: s * 0.36,
                    decoration: BoxDecoration(
                      color: money.card,
                      shape: BoxShape.circle,
                      boxShadow: softShadow(context, strength: 1.6),
                    ),
                    child: Icon(widget.icon, size: s * 0.17, color: scheme.primary),
                  ),
                ),
                for (final d in dots)
                  Transform.translate(
                    offset: Offset(
                      math.cos(d.angle) * s * d.r + math.cos(t + d.phase) * 3,
                      math.sin(d.angle) * s * d.r + math.sin(t + d.phase) * 3,
                    ),
                    child: Container(
                      width: s * d.size,
                      height: s * d.size,
                      decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
