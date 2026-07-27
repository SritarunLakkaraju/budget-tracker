import 'package:flutter/material.dart';

import '../utils/category_utils.dart';

/// A colored circle with a category icon inside, used in transaction rows,
/// category chips, and the add-transaction category grid. The color is
/// always derived from [CategoryUtils] so it's consistent everywhere.
class CategoryIconCircle extends StatelessWidget {
  const CategoryIconCircle({
    super.key,
    required this.category,
    this.size = 44,
    this.iconScale = 0.5,
  });

  final String category;
  final double size;
  final double iconScale;

  @override
  Widget build(BuildContext context) {
    final color = CategoryUtils.colorFor(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(
        CategoryUtils.iconFor(category),
        color: color,
        size: size * iconScale,
      ),
    );
  }
}
