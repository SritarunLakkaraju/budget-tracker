import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/ai_constants.dart';
import '../constants/app_constants.dart';
import '../models/ai_insights.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../utils/date_utils.dart';

/// Thrown for any failure calling the Gemini API — network, auth, or a
/// non-2xx response — with a message safe to show directly in the UI.
class AiInsightsException implements Exception {
  const AiInsightsException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Calls the Gemini API to analyze the user's full transaction history
/// and return structured spending insights + suggestions.
///
/// Dart has no official Google AI SDK for this, so this talks to
/// `POST /v1beta/models/{model}:generateContent` directly over HTTP,
/// requesting a JSON-schema structured output (`responseSchema`) so the
/// response is always the exact shape [AiInsights] expects — never
/// free-form text to parse.
class AiInsightsService {
  const AiInsightsService();

  Future<AiInsights> generateInsights({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
  }) async {
    if (!AiConstants.hasApiKey) {
      throw const AiInsightsException(
        'No Gemini API key configured. See the README for setup steps.',
      );
    }

    final payload = _buildDataSummary(transactions, budgets);

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': _systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text': 'Here is my budget tracker data as JSON:\n\n$payload\n\n'
                  'Analyze it and respond with the structured output.',
            },
          ],
        },
      ],
      'generationConfig': {
        'maxOutputTokens': AiConstants.maxOutputTokens,
        'responseMimeType': 'application/json',
        'responseSchema': _responseSchema,
      },
    });

    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(AiConstants.apiUrl),
            headers: {
              'content-type': 'application/json',
              'x-goog-api-key': AiConstants.geminiApiKey,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 60));
    } catch (e) {
      throw AiInsightsException('Could not reach the AI service: $e');
    }

    if (response.statusCode != 200) {
      throw AiInsightsException(_describeError(response));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      final blockReason = (decoded['promptFeedback'] as Map<String, dynamic>?)?['blockReason'];
      throw AiInsightsException(
        blockReason != null
            ? 'The AI declined to analyze this request ($blockReason).'
            : 'The AI returned an empty response.',
      );
    }

    final finishReason = (candidates.first as Map<String, dynamic>)['finishReason'] as String?;
    if (finishReason != null && finishReason != 'STOP') {
      throw AiInsightsException('The AI response was cut off ($finishReason). Try again.');
    }

    final parts = ((candidates.first as Map<String, dynamic>)['content']
        as Map<String, dynamic>?)?['parts'] as List<dynamic>?;
    final text = parts?.isNotEmpty == true ? (parts!.first as Map<String, dynamic>)['text'] as String? : null;

    if (text == null || text.isEmpty) {
      throw const AiInsightsException('The AI returned an empty response.');
    }

    final parsed = jsonDecode(text) as Map<String, dynamic>;
    return AiInsights.fromJson(parsed);
  }

  String _describeError(http.Response response) {
    // Prefer the API's own error message when present.
    String? apiMessage;
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      apiMessage = (decoded['error'] as Map<String, dynamic>?)?['message'] as String?;
    } catch (_) {
      // Response body wasn't JSON (or didn't match) — fall through to the
      // status-code-based message below.
    }
    if (apiMessage != null && apiMessage.isNotEmpty) return apiMessage;

    switch (response.statusCode) {
      case 400:
        return 'Invalid Gemini API key. Check your --dart-define value.';
      case 429:
        return 'Rate limited by the AI service — try again in a moment.';
      default:
        return 'AI request failed (${response.statusCode}).';
    }
  }

  static const String _systemPrompt =
      'You are a personal finance assistant analyzing a single user\'s '
      'transaction history from their own budget tracker app. All amounts '
      'are in ${AppConstants.currencySymbol} (INR). Be specific and '
      'concrete — reference actual categories, amounts, and trends from '
      'the data rather than generic advice. Keep the tone direct and '
      'friendly, not preachy.';

  static const Map<String, dynamic> _responseSchema = {
    'type': 'object',
    'properties': {
      'summary': {
        'type': 'string',
        'description': 'A 2-3 sentence overview of the spending patterns.',
      },
      'highlights': {
        'type': 'array',
        'items': {'type': 'string'},
        'description':
            '3-5 short, specific observations about the data (trends, '
            'anomalies, standout categories).',
      },
      'suggestions': {
        'type': 'array',
        'items': {'type': 'string'},
        'description':
            '3-5 short, actionable, specific suggestions tied to the '
            'actual numbers in the data.',
      },
    },
    'required': ['summary', 'highlights', 'suggestions'],
  };

  /// Builds a compact JSON summary: monthly totals for the last 6 months,
  /// this month's category breakdown, budget-vs-actual, and the most
  /// recent transactions (capped — see [AiConstants.maxTransactionsInPrompt]).
  String _buildDataSummary(List<TransactionModel> transactions, List<BudgetModel> budgets) {
    final now = DateTime.now();

    final monthlyTotals = <Map<String, dynamic>>[];
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      double income = 0;
      double expense = 0;
      for (final t in transactions) {
        if (AppDateUtils.isInMonth(t.date, month)) {
          if (t.isIncome) {
            income += t.amount;
          } else {
            expense += t.amount;
          }
        }
      }
      monthlyTotals.add({
        'month': AppDateUtils.monthKey(month),
        'income': income,
        'expense': expense,
      });
    }

    final thisMonthCategoryTotals = <String, double>{};
    for (final t in transactions) {
      if (t.isExpense && AppDateUtils.isInMonth(t.date, now)) {
        thisMonthCategoryTotals[t.category] =
            (thisMonthCategoryTotals[t.category] ?? 0) + t.amount;
      }
    }

    final currentMonthKey = AppDateUtils.monthKey(now);
    final budgetStatus = budgets
        .where((b) => b.month == currentMonthKey)
        .map((b) => {
              'category': b.category,
              'limit': b.monthlyLimit,
              'spent': thisMonthCategoryTotals[b.category] ?? 0,
            })
        .toList();

    final recentTransactions = transactions
        .take(AiConstants.maxTransactionsInPrompt)
        .map((t) => {
              'title': t.title,
              'amount': t.amount,
              'type': t.type,
              'category': t.category,
              'date': AppDateUtils.shortDateFormat.format(t.date),
            })
        .toList();

    return jsonEncode({
      'monthlyTotalsLast6Months': monthlyTotals,
      'thisMonthCategoryBreakdown': thisMonthCategoryTotals,
      'thisMonthBudgets': budgetStatus,
      'totalTransactionCount': transactions.length,
      'recentTransactions': recentTransactions,
    });
  }
}
