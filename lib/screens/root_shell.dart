import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/nav_provider.dart';
import '../theme/app_theme.dart';
import 'ai_analytics/ai_analytics_screen.dart';
import 'analytics/analytics_screen.dart';
import 'budgets/budgets_screen.dart';
import 'home/home_screen.dart';
import 'transactions/transactions_screen.dart';

/// The app's single top-level route: a floating nav bar over an
/// [IndexedStack] of the five main tabs. [IndexedStack] keeps every tab's
/// state (scroll position, filters, selected month) alive when switching.
///
/// Switching tabs plays a quiet "fade through": the new tab fades in while
/// easing up from 98.5% scale — applied *around* the IndexedStack, so the
/// transition costs nothing in lost state.
class RootShell extends ConsumerWidget {
  const RootShell({super.key});

  static const _tabs = [
    HomeScreen(),
    TransactionsScreen(),
    AnalyticsScreen(),
    AiAnalyticsScreen(),
    BudgetsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabIndexProvider);

    return Scaffold(
      extendBody: true,
      body: _FadeThrough(
        index: currentIndex,
        // TickerMode pauses every animation in the hidden tabs (IndexedStack
        // keeps them mounted), so off-screen loops never cost frame time,
        // and entrance animations play when a tab is actually shown.
        child: IndexedStack(
          index: currentIndex,
          children: [
            for (var i = 0; i < _tabs.length; i++)
              TickerMode(enabled: i == currentIndex, child: _tabs[i]),
          ],
        ),
      ),
      bottomNavigationBar: _FloatingNavBar(
        selectedIndex: currentIndex,
        onSelected: (index) {
          if (index == currentIndex) return;
          HapticFeedback.selectionClick();
          ref.read(currentTabIndexProvider.notifier).state = index;
        },
      ),
    );
  }
}

class _FadeThrough extends StatefulWidget {
  const _FadeThrough({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_FadeThrough> createState() => _FadeThroughState();
}

class _FadeThroughState extends State<_FadeThrough> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final Animation<double> _scale = Tween(begin: 0.985, end: 1.0).animate(_curve);

  @override
  void didUpdateWidget(covariant _FadeThrough oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _NavItem(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'History'),
    _NavItem(Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded, 'Analytics'),
    _NavItem(Icons.auto_awesome_outlined, Icons.auto_awesome_rounded, 'Insights'),
    _NavItem(Icons.savings_outlined, Icons.savings_rounded, 'Budgets'),
  ];

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: money.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: money.cardBorder),
          boxShadow: softShadow(context, strength: 2),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slot = constraints.maxWidth / _items.length;
            const pillWidth = 56.0;
            return Stack(
              children: [
                // Indicator pill that glides between tabs.
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  left: slot * selectedIndex + (slot - pillWidth) / 2,
                  top: 9,
                  child: Container(
                    width: pillWidth,
                    height: 30,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: _NavButton(
                          item: _items[i],
                          selected: i == selectedIndex,
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(anim), child: child),
              ),
              child: Icon(
                selected ? item.selectedIcon : item.icon,
                key: ValueKey(selected),
                size: 22,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
              child: Text(item.label, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
