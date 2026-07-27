import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_insights.dart';
import '../services/ai_insights_service.dart';
import 'firestore_providers.dart';

final aiInsightsServiceProvider = Provider<AiInsightsService>((ref) {
  return const AiInsightsService();
});

/// Holds the result of the most recent AI Analytics request. Generation is
/// explicitly triggered (a button press), not automatic — each call spends
/// real API credits, so it shouldn't fire just because the tab was opened
/// or the transaction stream emitted an update.
class AiInsightsNotifier extends StateNotifier<AsyncValue<AiInsights?>> {
  AiInsightsNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> generate() async {
    state = const AsyncValue.loading();
    try {
      final transactions = _ref.read(transactionsStreamProvider).valueOrNull ?? [];
      final budgets = _ref.read(budgetsStreamProvider).valueOrNull ?? [];
      final insights = await _ref.read(aiInsightsServiceProvider).generateInsights(
            transactions: transactions,
            budgets: budgets,
          );
      state = AsyncValue.data(insights);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final aiInsightsProvider =
    StateNotifierProvider<AiInsightsNotifier, AsyncValue<AiInsights?>>((ref) {
  return AiInsightsNotifier(ref);
});
