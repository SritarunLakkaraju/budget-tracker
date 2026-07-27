import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';

/// Single place that talks to Firestore. Nothing else in the app should
/// import `cloud_firestore` directly — screens and providers go through
/// here so the storage layer can be swapped or mocked without touching UI
/// code.
///
/// Multi-user: every read and write is scoped under `users/{uid}/...`, so
/// each signed-in Google account only ever sees its own data. [uid] comes
/// from `authStateProvider` (see `firestoreServiceProvider`) — this class
/// is reconstructed whenever the signed-in user changes.
class FirestoreService {
  FirestoreService(this._firestore, this._uid);

  final FirebaseFirestore _firestore;
  final String _uid;

  DocumentReference<Map<String, dynamic>> get _currentUserDoc =>
      _firestore.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _transactions =>
      _currentUserDoc.collection(AppConstants.transactionsCollection);

  CollectionReference<Map<String, dynamic>> get _budgets =>
      _currentUserDoc.collection(AppConstants.budgetsCollection);

  // ---------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------

  /// Live stream of every transaction, newest first. Screens filter this
  /// down by month/category client-side via Riverpod `select`/derived
  /// providers, which keeps this method simple and reusable.
  Stream<List<TransactionModel>> watchTransactions() {
    return _transactions
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(TransactionModel.fromFirestore).toList());
  }

  Future<void> addTransaction(TransactionModel transaction) {
    return _transactions.add(transaction.toFirestore());
  }

  Future<void> updateTransaction(TransactionModel transaction) {
    return _transactions.doc(transaction.id).update(transaction.toFirestore());
  }

  Future<void> deleteTransaction(String id) {
    return _transactions.doc(id).delete();
  }

  // ---------------------------------------------------------------------
  // Budgets
  // ---------------------------------------------------------------------

  /// Live stream of every budget document across all months. Kept
  /// unfiltered (the collection stays small — one doc per category per
  /// month) so the analytics screen can show trends across months too.
  Stream<List<BudgetModel>> watchBudgets() {
    return _budgets
        .snapshots()
        .map((snap) => snap.docs.map(BudgetModel.fromFirestore).toList());
  }

  /// Creates or updates the limit for [category] in [month]. Budgets are
  /// keyed by `category_month` so setting a limit twice for the same
  /// category/month overwrites rather than duplicating.
  Future<void> setBudget({
    required String category,
    required double monthlyLimit,
    required String month,
  }) {
    final docId = '${category}_$month';
    return _budgets.doc(docId).set(
      BudgetModel(
        id: docId,
        category: category,
        monthlyLimit: monthlyLimit,
        month: month,
      ).toFirestore(),
    );
  }

  Future<void> deleteBudget(String id) {
    return _budgets.doc(id).delete();
  }
}
