/// Configuration for the AI Analytics tab's calls to the Gemini API.
///
/// Switched from Claude to Gemini specifically because Google AI Studio
/// issues API keys with a genuinely free tier (rate-limited, but no
/// billing required) — Anthropic's API requires a funded account for any
/// real usage. See README §6 for how to get a key.
class AiConstants {
  AiConstants._();

  /// Read at build/run time via `--dart-define=GEMINI_API_KEY=AIza...`
  /// — never hardcode a real key here. Empty means "not configured yet",
  /// which the AI Analytics screen checks for and explains to the user.
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static bool get hasApiKey => geminiApiKey.isNotEmpty;

  /// `gemini-flash-latest` — an alias Google keeps pointed at its current
  /// stable flash model (currently resolves to Gemini 3.6 Flash), rather
  /// than a pinned version string that can get deprecated for new
  /// accounts (as `gemini-2.5-flash` already has been). Free-tier rate
  /// limits (a handful of requests per minute, a few hundred per day) are
  /// far more than this manually-triggered tab will ever need.
  static const String model = 'gemini-flash-latest';

  static String get apiUrl =>
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent';

  /// Current Gemini models spend part of this budget on an internal
  /// "thinking" pass before writing the actual answer (unlike Claude,
  /// there's no way to disable it on this model — `thinkingBudget: 0` is
  /// rejected). A tight budget here truncates the JSON mid-object instead
  /// of just costing a bit more, so this is generous on purpose.
  static const int maxOutputTokens = 4096;

  /// Cap on how many of the most recent transactions are sent to the
  /// model. The aggregate stats (monthly totals, category breakdown,
  /// budget progress) already cover the full history — this cap just
  /// bounds token cost on the itemized transaction list, which matters
  /// far less once the aggregates are in the prompt.
  static const int maxTransactionsInPrompt = 150;
}
