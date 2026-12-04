import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/category_utils.dart';
import 'fx/press_scale.dart';
import 'fx/soft_icon.dart';

/// One tile in the category grid on the Add Transaction sheet. Selecting
/// a tile softly fills it with the category's tint and draws a thin
/// colored outline; the change cross-fades rather than jumping.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final String category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = CategoryUtils.colorFor(category);
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;

    return PressScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(color.withValues(alpha: context.isDarkMode ? 0.16 : 0.10), money.card)
              : money.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : money.cardBorder, width: selected ? 1.6 : 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SoftIcon(icon: CategoryUtils.iconFor(category), color: color, size: 34),
            const SizedBox(height: 6),
            Text(
              category,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
