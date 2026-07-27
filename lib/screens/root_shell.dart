import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/nav_provider.dart';
import 'ai_analytics/ai_analytics_screen.dart';
import 'analytics/analytics_screen.dart';
import 'budgets/budgets_screen.dart';
import 'home/home_screen.dart';
import 'transactions/transactions_screen.dart';

/// The app's single top-level route: a bottom [NavigationBar] over an
/// [IndexedStack] of the five main tabs. [IndexedStack] keeps every tab's
/// state (scroll position, filters, selected month) alive when switching,
/// so this is deliberately not a `PageView`/`Navigator`-per-tab setup —
/// simpler, and avoids state loss on every tab switch.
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
      body: IndexedStack(index: currentIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) =>
            ref.read(currentTabIndexProvider.notifier).state = index,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings_rounded),
            label: 'Budgets',
          ),
        ],
      ),
    );
  }
}
