import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/ai_constants.dart';
import '../../models/ai_insights.dart';
import '../../providers/ai_insights_provider.dart';
import '../../providers/firestore_providers.dart';
import '../../constants/app_constants.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fx/motion.dart';
import '../../widgets/fx/surface_card.dart';
import '../../widgets/fx/soft_icon.dart';
import '../../widgets/fx/soft_illustration.dart';

/// A separate AI-powered analytics tab: sends a summary of the full
/// transaction history (aggregates + recent items — see
/// [AiInsightsService]) to Gemini and renders back a plain-language
/// analysis plus an "AI suggestions" window. Generation is manual (a
/// button, not automatic) — Gemini's free tier is rate-limited, so this
/// avoids burning through the daily quota just from opening the tab.
class AiAnalyticsScreen extends ConsumerWidget {
  const AiAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsState = ref.watch(aiInsightsProvider);
    final transactionCount = ref.watch(transactionsStreamProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Analytics')),
      body: !AiConstants.hasApiKey
          ? const _NoApiKeyState()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, AppConstants.navClearance),
              children: [
                Text(
                  'Ask Gemini to analyze all $transactionCount of your transactions '
                  'for patterns and money-saving opportunities.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 20),
                switch (insightsState) {
                  AsyncData(:final value) when value != null => _InsightsResult(insights: value),
                  AsyncError(:final error) => _ErrorState(message: error.toString()),
                  AsyncLoading() => const _LoadingState(),
                  _ => const _IdleState(),
                },
              ],
            ),
      floatingActionButton: !AiConstants.hasApiKey
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.fabNavOffset),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: insightsState.isLoading
                      ? null
                      : () => ref.read(aiInsightsProvider.notifier).generate(),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(insightsState.valueOrNull == null ? 'Generate insights' : 'Regenerate'),
                ),
              ),
            ),
    );
  }
}

class _IdleState extends StatelessWidget {
  const _IdleState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const SoftIllustration(icon: Icons.auto_awesome_rounded, size: 190),
          const SizedBox(height: 20),
          Text(
            'No insights yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap "Generate insights" to have Gemini review your spending.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          const SoftIllustration(icon: Icons.psychology_rounded, size: 170),
          const SizedBox(height: 20),
          Text(
            'Analyzing your transactions…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: money.expenseContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: money.expense.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: money.expense),
              const SizedBox(width: 8),
              Text(
                'Couldn\'t generate insights',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: money.onExpenseContainer, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: money.onExpenseContainer)),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).shake(hz: 3, duration: 400.ms);
  }
}

class _InsightsResult extends StatelessWidget {
  const _InsightsResult({required this.insights});

  final AiInsights insights;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final money = context.moneyColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _relativeTime(insights.generatedAt),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        // Summary card
        SurfaceCard(
          tint: scheme.primary,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SoftIcon(icon: Icons.psychology_rounded, color: scheme.primary, size: 40),
              const SizedBox(width: 14),
              Expanded(child: Text(insights.summary, style: Theme.of(context).textTheme.bodyLarge)),
            ],
          ),
        ).revealScale(),
        const SizedBox(height: 20),
        if (insights.highlights.isNotEmpty) ...[
          const SectionTitle('Highlights'),
          const SizedBox(height: 12),
          ...List.generate(insights.highlights.length, (index) {
            return SurfaceCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              radius: 18,
              child: _BulletRow(
                icon: Icons.insights_rounded,
                iconColor: scheme.tertiary,
                text: insights.highlights[index],
              ),
            ).reveal(index + 1);
          }),
          const SizedBox(height: 20),
        ],
        if (insights.suggestions.isNotEmpty) ...[
          // The "AI suggestion window" — visually distinct from the plain
          // highlights list so it reads as the actionable takeaway.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [money.incomeContainer, money.card],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: money.income.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SoftIcon(icon: Icons.lightbulb_rounded, color: money.warning, size: 34),
                    const SizedBox(width: 12),
                    Text(
                      'AI Suggestions',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...List.generate(insights.suggestions.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _BulletRow(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: money.income,
                      text: insights.suggestions[index],
                    ),
                  );
                }),
              ],
            ),
          ).reveal(insights.highlights.length + 1),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Generated just now';
    if (diff.inMinutes < 60) return 'Generated ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Generated ${diff.inHours}h ago';
    return 'Generated ${diff.inDays}d ago';
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.icon, required this.iconColor, required this.text});

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }
}

class _NoApiKeyState extends StatelessWidget {
  const _NoApiKeyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SoftIllustration(icon: Icons.key_rounded, size: 180),
            const SizedBox(height: 16),
            Text(
              'AI Analytics needs an API key',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Run the app with --dart-define=GEMINI_API_KEY=your-key '
              '(or use ./run_dev.sh). See the README for how to get a '
              'free key.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
