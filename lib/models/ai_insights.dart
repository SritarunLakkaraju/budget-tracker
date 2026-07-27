/// The structured result of one AI Analytics request — requested from
/// Claude via `output_config.format` (structured outputs) so the response
/// is always this exact shape, never free-form markdown to parse.
class AiInsights {
  const AiInsights({
    required this.summary,
    required this.highlights,
    required this.suggestions,
    required this.generatedAt,
  });

  /// 2-3 sentence overview of spending patterns.
  final String summary;

  /// Short, specific observations about the data (e.g. "Food spending rose
  /// 40% this month, mostly from weekend takeout").
  final List<String> highlights;

  /// Short, actionable suggestions (e.g. "Set a ₹3,000 cap on Entertainment
  /// — you're on track to exceed last month's spend by 25%").
  final List<String> suggestions;

  final DateTime generatedAt;

  factory AiInsights.fromJson(Map<String, dynamic> json) {
    return AiInsights(
      summary: json['summary'] as String? ?? '',
      highlights: (json['highlights'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      suggestions: (json['suggestions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      generatedAt: DateTime.now(),
    );
  }
}
