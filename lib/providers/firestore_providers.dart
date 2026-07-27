import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import 'auth_providers.dart';

/// The raw Firestore instance. Overridden in tests with a fake instance if
/// needed; everywhere else in the app depends on [firestoreServiceProvider]
/// instead of this directly.
final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Rebuilds — and therefore reconnects to a different `users/{uid}/...`
/// subtree — whenever the signed-in account changes. Reading this while
/// signed out is a bug: `AuthGate` guarantees `RootShell` (the only thing
/// that reads it) never mounts until `authStateProvider` has a user.
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) {
    throw StateError(
      'firestoreServiceProvider was read while signed out.',
    );
  }
  return FirestoreService(ref.watch(firebaseFirestoreProvider), uid);
});

/// Real-time stream of all transactions. Because Firestore offline
/// persistence is enabled (see `main.dart`), this keeps emitting from the
/// local cache even without a network connection, and reconciles silently
/// once connectivity returns.
final transactionsStreamProvider = StreamProvider<List<TransactionModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchTransactions();
});

/// Real-time stream of all budgets across all months.
final budgetsStreamProvider = StreamProvider<List<BudgetModel>>((ref) {
  return ref.watch(firestoreServiceProvider).watchBudgets();
});
