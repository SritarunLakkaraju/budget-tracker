import 'package:flutter/material.dart';

import '../utils/category_utils.dart';
import 'fx/soft_icon.dart';

/// A category icon on a softly tinted tile, used in transaction rows,
/// category chips, and the add-transaction grid. The color is always
/// derived from [CategoryUtils] so it's consistent everywhere.
class CategoryIconCircle extends StatelessWidget {
  const CategoryIconCircle({super.key, required this.category, this.size = 44});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SoftIcon(
      icon: CategoryUtils.iconFor(category),
      color: CategoryUtils.colorFor(category),
      size: size,
    );
  }
}
