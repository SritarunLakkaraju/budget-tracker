import 'package:flutter/material.dart';

import '../models/transaction_model.dart';

/// Shared confirm-delete flow used by both the Transactions list's
/// swipe-to-delete and the Add/Edit sheet's delete button, so the 24-hour
/// rule and its messaging stay identical everywhere a transaction can be
/// deleted from.
///
/// Returns `true` only if the transaction is within its 24-hour deletion
/// window AND the user confirmed. If the window has passed, shows an
/// explanatory dialog instead of a confirmation and returns `false`.
Future<bool> confirmDeleteTransaction(
  BuildContext context,
  TransactionModel transaction,
) async {
  if (!transaction.canDelete) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Can't delete this transaction"),
        content: const Text(
          'Transactions can only be deleted within 24 hours of being added.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
    return false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete transaction?'),
      content: Text('This will permanently remove "${transaction.title}".'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
      ],
    ),
  );
  return confirmed ?? false;
}
