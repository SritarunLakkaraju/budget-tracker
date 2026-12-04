import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/transaction_filter.dart';
import '../../models/transaction_model.dart';
import '../../providers/firestore_providers.dart';
import '../../providers/transaction_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../utils/delete_transaction_helper.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import '../add_transaction/add_transaction_sheet.dart';
import '../../constants/app_constants.dart';
import '../../widgets/fx/motion.dart';

/// Full transaction history, grouped by day with sticky headers. Each row
/// is wrapped in a [Dismissible] for swipe-to-delete — Dismissible already
/// animates its own removal (a collapsing size + fade), which gives the
/// "smooth animated removal" the list needs without hand-rolling a
/// [SliverAnimatedList] on top of a stream-driven list that Firestore, not
/// this widget, owns the source of truth for.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupedFilteredTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          const _FilterBar(),
          Expanded(
            child: groups.isEmpty
                ? const Center(
                    child: EmptyState(
                      icon: Icons.filter_alt_off_rounded,
                      title: 'No matching transactions',
                      message: 'Try adjusting or clearing your filters.',
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      for (final group in groups) ...[
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _DateHeaderDelegate(date: group.key),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList.builder(
                            itemCount: group.value.length,
                            itemBuilder: (context, index) {
                              final transaction = group.value[index];
                              return _DismissibleTransactionTile(transaction: transaction)
                                  .reveal(index, staggerMs: 40, maxStagger: 8);
                            },
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: AppConstants.navClearance)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DismissibleTransactionTile extends ConsumerWidget {
  const _DismissibleTransactionTile({required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = context.moneyColors;

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: money.expenseContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(Icons.delete_outline_rounded, color: money.expense, size: 26),
      ),
      confirmDismiss: (_) => confirmDeleteTransaction(context, transaction),
      onDismissed: (_) {
        ref.read(firestoreServiceProvider).deleteTransaction(transaction.id);
      },
      child: TransactionTile(
        transaction: transaction,
        onTap: () => showAddTransactionSheet(context, transaction: transaction),
      ),
    );
  }
}

/// Sticky header showing "Today", "Yesterday", or a formatted date above
/// each day's group of transactions.
class _DateHeaderDelegate extends SliverPersistentHeaderDelegate {
  _DateHeaderDelegate({required this.date});

  final DateTime date;

  @override
  double get minExtent => 40;

  @override
  double get maxExtent => 40;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;
    // A pill-shaped sticky header — solid enough to stay readable while
    // rows scroll underneath, without painting a full-width bar over the
    // aurora.
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: money.cardBorder),
        ),
        child: Text(
          AppDateUtils.dayHeader(date),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: scheme.tertiary,
                fontWeight: FontWeight.w800,
              ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _DateHeaderDelegate oldDelegate) => oldDelegate.date != date;
}

/// Filter bar: type chips (All/Income/Expense), a horizontally scrollable
/// category chip row, and a date-range chip. All animate in/out with the
/// chip theme's built-in selection transition plus a fade when the active
/// filter set changes.
class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final categories = ref.watch(allCategoriesProvider);
    final notifier = ref.read(transactionFilterProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _TypeFilterChip(label: 'All', selected: filter.type == null, onSelected: () {
                notifier.state = filter.copyWith(clearType: true);
              }),
              const SizedBox(width: 8),
              _TypeFilterChip(label: 'Income', selected: filter.type == 'income', onSelected: () {
                notifier.state = filter.copyWith(type: 'income');
              }),
              const SizedBox(width: 8),
              _TypeFilterChip(label: 'Expense', selected: filter.type == 'expense', onSelected: () {
                notifier.state = filter.copyWith(type: 'expense');
              }),
              const Spacer(),
              IconButton(
                tooltip: 'Filter by date range',
                onPressed: () async {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDateRange: filter.dateRange,
                  );
                  if (range != null) {
                    notifier.state = filter.copyWith(dateRange: range);
                  }
                },
                icon: Icon(
                  Icons.date_range_rounded,
                  color: filter.dateRange != null ? Theme.of(context).colorScheme.primary : null,
                ),
              ),
              if (filter.isActive)
                IconButton(
                  tooltip: 'Clear filters',
                  onPressed: () => notifier.state = TransactionFilter.empty,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = filter.category == category;
                return FilterChip(
                  label: Text(category, softWrap: false, overflow: TextOverflow.visible),
                  selected: selected,
                  onSelected: (_) {
                    notifier.state = selected
                        ? filter.copyWith(clearCategory: true)
                        : filter.copyWith(category: category);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  const _TypeFilterChip({required this.label, required this.selected, required this.onSelected});

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      // The chip measures its label slightly narrower than the Google Font
      // renders, so the default fade overflow clipped the last letter.
      label: Text(label, softWrap: false, overflow: TextOverflow.visible),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
