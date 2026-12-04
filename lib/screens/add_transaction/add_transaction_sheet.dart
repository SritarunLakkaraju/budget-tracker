import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../../models/transaction_model.dart';
import '../../providers/firestore_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../utils/delete_transaction_helper.dart';
import '../../widgets/category_chip.dart';

/// Opens the Add/Edit Transaction sheet with a springy slide-up entrance.
///
/// Pass [transaction] to edit an existing entry; omit it to create a new
/// one. Uses [sheetAnimationStyle] (not a hand-supplied
/// `transitionAnimationController`) to get the bounce — driving the
/// route's controller directly via a raw `SpringSimulation` leaves it in a
/// status the framework doesn't fully recognize as "completed", which
/// silently breaks `Navigator.pop()`'s ability to actually remove the
/// route afterward. `AnimationStyle` gets the same overshoot feel while
/// leaving the controller's lifecycle entirely to the framework.
Future<void> showAddTransactionSheet(
  BuildContext context, {
  TransactionModel? transaction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: const AnimationStyle(
      curve: Curves.easeOutBack,
      duration: Duration(milliseconds: 450),
      reverseCurve: Curves.easeIn,
      reverseDuration: Duration(milliseconds: 220),
    ),
    builder: (_) => AddTransactionSheet(transaction: transaction),
  );
}

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key, this.transaction});

  /// Non-null when editing an existing transaction.
  final TransactionModel? transaction;

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

enum _SaveState { idle, saving, success }

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  late String _type = widget.transaction?.type ?? AppConstants.typeExpense;
  late final _amountController = TextEditingController(
    text: widget.transaction != null ? _stripTrailingZeros(widget.transaction!.amount) : '',
  );
  late final _titleController = TextEditingController(text: widget.transaction?.title ?? '');
  late final _noteController = TextEditingController(text: widget.transaction?.note ?? '');
  late String? _selectedCategory = widget.transaction?.category;
  late DateTime _selectedDate = widget.transaction?.date ?? DateTime.now();

  _SaveState _saveState = _SaveState.idle;

  bool get _isEditing => widget.transaction != null;

  static String _stripTrailingZeros(double value) {
    return value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<String> get _categories =>
      _type == AppConstants.typeIncome ? AppConstants.incomeCategories : AppConstants.expenseCategories;

  bool get _canSave =>
      _amountController.text.isNotEmpty &&
      (double.tryParse(_amountController.text) ?? 0) > 0 &&
      _titleController.text.trim().isNotEmpty &&
      _selectedCategory != null;

  Future<void> _handleSave() async {
    if (!_canSave || _saveState != _SaveState.idle) return;
    setState(() => _saveState = _SaveState.saving);

    final amount = double.parse(_amountController.text);
    final service = ref.read(firestoreServiceProvider);

    // Firestore's write Future only resolves once the server acknowledges
    // the write — with offline persistence enabled, that can hang
    // indefinitely while offline (a well-known cloud_firestore behavior,
    // see flutter/flutter#20871). The write is already applied to the
    // local cache — and picked up by the live stream — the moment it's
    // issued, so the success animation and auto-dismiss don't wait on the
    // network round-trip. A genuine failure (e.g. a permissions error)
    // still surfaces via a snackbar whenever it lands.
    final writeFuture = _isEditing
        ? service.updateTransaction(
            widget.transaction!.copyWith(
              title: _titleController.text.trim(),
              amount: amount,
              type: _type,
              category: _selectedCategory,
              note: _noteController.text.trim(),
              date: _selectedDate,
            ),
          )
        : service.addTransaction(
            TransactionModel(
              id: '',
              title: _titleController.text.trim(),
              amount: amount,
              type: _type,
              category: _selectedCategory!,
              note: _noteController.text.trim(),
              date: _selectedDate,
              createdAt: DateTime.now(),
            ),
          );

    writeFuture.catchError((Object error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $error')),
      );
    });

    setState(() => _saveState = _SaveState.success);
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _handleDeleteTap() async {
    final transaction = widget.transaction!;
    final confirmed = await confirmDeleteTransaction(context, transaction);
    if (!confirmed || !mounted) return;

    // Same reasoning as _handleSave: don't await the write before popping —
    // Firestore's delete() Future only resolves on server acknowledgement,
    // which can hang indefinitely offline. The delete is applied locally
    // the moment it's issued.
    ref.read(firestoreServiceProvider).deleteTransaction(transaction.id).catchError((Object error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete: $error')),
      );
    });
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final accent = _type == AppConstants.typeIncome ? money.income : money.expense;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  _isEditing ? 'Edit transaction' : 'Add transaction',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (_isEditing)
                  Positioned(
                    right: 0,
                    child: IconButton(
                      onPressed: _handleDeleteTap,
                      tooltip: 'Delete transaction',
                      icon: Icon(Icons.delete_outline_rounded, color: money.expense),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _TypeToggle(
              type: _type,
              onChanged: (t) => setState(() {
                _type = t;
                _selectedCategory = null;
              }),
            ),
            const SizedBox(height: 24),
            // Large amount input, colored with the current accent.
            TextField(
              controller: _amountController,
              autofocus: !_isEditing,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: (_) => setState(() {}),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: accent),
              decoration: InputDecoration(
                prefixText: '${AppConstants.currencySymbol} ',
                prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: accent),
                hintText: '0',
                border: InputBorder.none,
                filled: false,
              ),
            ),
            const Divider(height: 32),
            TextField(
              controller: _titleController,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Groceries at the market',
              ),
            ),
            const SizedBox(height: 20),
            Text('Category', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
              children: _categories
                  .map(
                    (category) => CategoryChip(
                      category: category,
                      selected: _selectedCategory == category,
                      onTap: () => setState(() => _selectedCategory = category),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(AppDateUtils.shortDateFormat.format(_selectedDate)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: scheme.outlineVariant),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: _canSave ? scheme.primary : scheme.surfaceContainerHighest,
                boxShadow: _canSave
                    ? [BoxShadow(color: scheme.primary.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 6))]
                    : null,
              ),
              child: ElevatedButton(
                onPressed: _canSave ? _handleSave : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.transparent,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                  child: switch (_saveState) {
                    _SaveState.idle => Text(
                        _isEditing ? 'Save changes' : 'Add transaction',
                        key: const ValueKey('idle'),
                      ),
                    _SaveState.saving => const SizedBox(
                        key: ValueKey('saving'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      ),
                    _SaveState.success => const Icon(
                        Icons.check_rounded,
                        key: ValueKey('success'),
                        color: Colors.white,
                      ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Income/Expense segmented toggle. The highlighted segment slides between
/// the two halves and the accent color cross-fades between green and red.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.type, required this.onChanged});

  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final isExpense = type == AppConstants.typeExpense;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: isExpense ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: money.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: softShadow(context, strength: 1.5),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ToggleLabel(
                  label: 'Expense',
                  selected: isExpense,
                  color: money.expense,
                  onTap: () => onChanged(AppConstants.typeExpense),
                ),
              ),
              Expanded(
                child: _ToggleLabel(
                  label: 'Income',
                  selected: !isExpense,
                  color: money.income,
                  onTap: () => onChanged(AppConstants.typeIncome),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleLabel extends StatelessWidget {
  const _ToggleLabel({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 260),
          style: TextStyle(
            color: selected ? color : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 15,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
