import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../../providers/auth_providers.dart';
import '../../providers/month_provider.dart';
import '../../providers/nav_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transaction_providers.dart';
import '../../widgets/animated_fab.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/category_summary_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fx/motion.dart';
import '../../widgets/fx/surface_card.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/transaction_tile.dart';
import '../add_transaction/add_transaction_sheet.dart';

/// The app's landing tab: this month's balance, a month switcher, a row of
/// category spend chips, and a preview of recent transactions. Pull to
/// refresh triggers a lightweight haptic-style bounce since Firestore
/// streams are already always live — there's no real "refresh" to do, but
/// the gesture still feels responsive.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final summary = ref.watch(monthSummaryProvider);
    final categoryTotals = ref.watch(categoryExpenseSummaryProvider);
    final recentTransactions = ref.watch(recentTransactionsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.watch(authStateProvider).valueOrNull;
    final firstName = (user?.displayName ?? '').trim().split(' ').first;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              firstName.isEmpty ? 'Welcome back 👋' : 'Hey $firstName 👋',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Text(
              'Budget Tracker',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                themeMode == ThemeMode.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                key: ValueKey(themeMode),
              ),
            ),
          ),
          const _AccountMenuButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, AppConstants.navClearance),
          children: [
            BalanceCard(summary: summary),
            const SizedBox(height: 22),
            MonthSelector(
              month: month,
              onPrevious: () => ref.read(selectedMonthProvider.notifier).previous(),
              onNext: () => ref.read(selectedMonthProvider.notifier).next(),
            ),
            const SizedBox(height: 24),
            if (categoryTotals.isNotEmpty) ...[
              const SectionTitle('Spending by category'),
              const SizedBox(height: 12),
              SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryTotals.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final entry = categoryTotals.entries.elementAt(index);
                    return CategorySummaryChip(category: entry.key, amount: entry.value)
                        .animate(delay: (50 * index).ms)
                        .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic)
                        .moveX(begin: 16, end: 0, duration: 450.ms, curve: Curves.easeOutCubic);
                  },
                ),
              ),
              const SizedBox(height: 28),
            ],
            SectionTitle(
              'Recent transactions',
              trailing: TextButton(
                onPressed: () => ref.read(currentTabIndexProvider.notifier).state = 1,
                child: const Text('See all'),
              ),
            ),
            const SizedBox(height: 4),
            if (recentTransactions.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'No transactions yet',
                message: 'Tap the + button to add your first income or expense.',
              )
            else
              ...List.generate(recentTransactions.length, (index) {
                final transaction = recentTransactions[index];
                return TransactionTile(
                  transaction: transaction,
                  onTap: () => showAddTransactionSheet(context, transaction: transaction),
                ).reveal(index + 2);
              }),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: AppConstants.fabNavOffset),
        child: AnimatedFab(onPressed: () => showAddTransactionSheet(context)),
      ),
    );
  }
}

/// Small account avatar in the AppBar — tapping it shows the signed-in
/// user's name/email and a sign-out option (with a confirm dialog, since
/// it's the one action here that removes you from your own data until
/// you sign back in).
class _AccountMenuButton extends ConsumerWidget {
  const _AccountMenuButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox.shrink();

    final label = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!
        : (user.email ?? 'Signed in');
    final initial = label.isNotEmpty ? label[0].toUpperCase() : '?';

    return PopupMenuButton<String>(
      tooltip: 'Account',
      // Avatar inside a glowing gradient ring.
      icon: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        child: CircleAvatar(
          radius: 16,
          backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
          child: user.photoURL == null ? Text(initial) : null,
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(label, overflow: TextOverflow.ellipsis),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'sign_out',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 20),
              SizedBox(width: 10),
              Text('Sign out'),
            ],
          ),
        ),
      ],
      onSelected: (value) async {
        if (value != 'sign_out') return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sign out?'),
            content: const Text('You can sign back in anytime with the same Google account.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
            ],
          ),
        );
        if (confirmed == true) {
          await ref.read(authServiceProvider).signOut();
        }
      },
    );
  }
}
