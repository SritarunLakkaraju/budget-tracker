import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A category / feature icon on a softly tinted rounded tile — the color
/// shows up as a gentle wash behind a fully-saturated glyph.
class SoftIcon extends StatelessWidget {
  const SoftIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.circle = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final alpha = context.isDarkMode ? 0.18 : 0.13;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: alpha),
        borderRadius: circle ? null : BorderRadius.circular(size * 0.3),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}
