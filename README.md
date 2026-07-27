# Budget Tracker

A multi-user budget tracker built with Flutter (Material 3), Riverpod, and
Firestore. Each person signs in with their own Google account and only
ever sees their own transactions and budgets — everything is scoped under
`users/{uid}/...` and enforced by Firestore security rules, not just app
logic.

- Auth: **Firebase Auth + Google Sign-In**
- Cloud storage: **Cloud Firestore**, with offline persistence enabled
- State management: **Riverpod** (`flutter_riverpod`)
- Charts: **fl_chart** (donut, bar, line)
- Animation: Flutter's animation framework + **flutter_animate**
- Currency: **₹ (INR)** by default — change it in one place, see below

---

## 1. Project structure

```
lib/
  constants/
    app_constants.dart      # currency symbol/locale, categories, Firestore collection names
    ai_constants.dart         # Gemini API model/URL/key (key read via --dart-define, see §7)
    auth_constants.dart        # Google OAuth client IDs (public, not secrets — see §4)
  models/
    transaction_model.dart  # Firestore (de)serialization for a transaction
    budget_model.dart        # Firestore (de)serialization for a budget
    month_summary.dart        # derived income/expense totals for a month
    budget_progress.dart      # derived spent-vs-limit for one category
    transaction_filter.dart    # filter-bar state (category/type/date range)
    ai_insights.dart           # structured AI Analytics response (summary/highlights/suggestions)
  services/
    firestore_service.dart   # the ONLY class that talks to cloud_firestore directly
    auth_service.dart          # the ONLY class that talks to google_sign_in / firebase_auth
    ai_insights_service.dart   # the ONLY class that talks to the Gemini API
  providers/
    firestore_providers.dart  # FirebaseFirestore + uid-scoped FirestoreService + raw streams
    auth_providers.dart        # authStateProvider (StreamProvider<User?>) + authServiceProvider
    month_provider.dart       # selected month (shared by Home/Analytics/Budgets)
    theme_provider.dart       # light/dark ThemeMode toggle
    nav_provider.dart         # active bottom-nav tab index
    transaction_providers.dart # derived: month totals, category summaries, filters, grouping
    budget_providers.dart      # derived: budget progress per category
    ai_insights_provider.dart   # manual-trigger state for the AI Analytics tab
  theme/
    app_colors.dart          # MoneyColors (income/expense/warning) ThemeExtension
    app_theme.dart           # Material 3 ThemeData (light + dark) + page transitions
  utils/
    currency_formatter.dart  # every ₹ amount in the app goes through this
    date_utils.dart          # month-key/label formatting, day grouping
    category_utils.dart      # category -> icon + color mapping
    delete_transaction_helper.dart # shared 24-hour delete rule + confirm dialog
  widgets/                  # shared building blocks (cards, chips, tiles, charts, ...)
  screens/
    auth/login_screen.dart   # "Continue with Google" screen
    auth_gate.dart            # routes to LoginScreen or RootShell based on sign-in state
    home/home_screen.dart
    transactions/transactions_screen.dart
    analytics/analytics_screen.dart
    ai_analytics/ai_analytics_screen.dart  # AI-powered analytics + suggestions tab
    budgets/budgets_screen.dart
    add_transaction/add_transaction_sheet.dart
    root_shell.dart          # bottom navigation bar + IndexedStack of the 5 tabs
  main.dart                  # Firebase init, offline persistence, home: AuthGate()
  firebase_options.dart      # PLACEHOLDER — replaced by `flutterfire configure`, see §2
```

**Why no `Navigator`-per-tab / GoRouter?** Below the auth gate, this app
has one real route (the bottom-nav shell); the Add/Edit sheet is a modal,
not a page. `IndexedStack` in `root_shell.dart` keeps all five tabs'
state (scroll position, selected month, filters) alive when switching,
which is simpler and more predictable here than introducing a router.

---

## 2. Firebase setup

1. **Install the CLIs** (skip if you already have them):
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```

2. **Log in to Firebase:**
   ```bash
   firebase login
   ```

3. **Create (or reuse) a Firebase project and register this app.** From
   the project root:
   ```bash
   flutterfire configure
   ```
   - Pick "Create a new project" (or an existing one).
   - Select the platforms you want (Android / iOS).
   - This overwrites the placeholder `lib/firebase_options.dart` with your
     real project's keys, and downloads:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`

   The Android Gradle files in this project are **already wired** to read
   `google-services.json` automatically (the `com.google.gms.google-services`
   plugin is applied in `android/settings.gradle.kts` and
   `android/app/build.gradle.kts`) — you don't need to touch Gradle
   yourself. For iOS, `flutterfire configure` adds the plist to the
   Xcode project for you.

4. **Enable Firestore** for the project (if `flutterfire configure`
   didn't already prompt you to): open the
   [Firebase console](https://console.firebase.google.com), select your
   project → **Build → Firestore Database → Create database** → start in
   **production mode** (the rules below override the default anyway) →
   pick any region.

5. **Deploy the security rules**: `firebase.rules` in this repo already
   scopes every document to its owner. Deploy with:
   ```bash
   firebase deploy --only firestore:rules --project <your-project-id>
   ```
   or paste `firestore.rules`'s contents into Firestore → **Rules** in
   the console.

---

## 3. Google Sign-In setup

Multi-user access is Google Sign-In (Firebase Auth) — there's no
email/password option, by design (one less thing to secure, and everyone
already has a Google account).

1. **Enable the provider** (the one step with no CLI equivalent — this is
   a Firebase Auth config change, not a Firestore or app-code change):
   Firebase console → **Build → Authentication → Sign-in method → Google
   → Enable**, set a support email, save.

2. **Android needs a SHA-1 fingerprint** registered against the app
   before Google Sign-In will work at all (this is Android's mechanism
   for verifying which app is asking to sign in). For this project's
   debug builds, that's already done — the debug keystore's SHA-1 was
   computed locally and registered via:
   ```bash
   firebase apps:android:sha:create <android-app-id> <sha1-fingerprint>
   ```
   **When you build a signed release APK/AAB with your own keystore**,
   you'll need to repeat this with *that* keystore's SHA-1:
   ```bash
   keytool -list -v -keystore <your-release-keystore> -alias <your-alias>
   firebase apps:android:sha:create <android-app-id> <new-sha1>
   flutterfire configure   # re-downloads google-services.json with the new OAuth client
   ```

3. **iOS** needs a URL scheme in `Info.plist` matching the
   `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` — already added
   in `ios/Runner/Info.plist`. If you ever regenerate that plist for a
   different Firebase project, update the URL scheme to match the new
   `REVERSED_CLIENT_ID`.

4. **The OAuth client IDs in `lib/constants/auth_constants.dart`** (the
   iOS `clientId` and the Android `serverClientId`) also come straight
   from your Firebase config files, not invented — if you re-run
   `flutterfire configure` for a different project, update these two
   constants to match.

---

## 4. Run it

```bash
flutter pub get
flutter run
```

- First launch shows the **sign-in screen** — tap "Continue with Google"
  and pick an account. Each Google account gets its own private
  `transactions`/`budgets` — nothing is shared between accounts.
- Offline persistence is on by default (`main.dart` sets
  `Settings(persistenceEnabled: true)` explicitly): turn off Wi-Fi and the
  app keeps working from its local cache, syncing once you're back online.

---

## 5. Changing the currency

Everything reads from one place — `lib/constants/app_constants.dart`:

```dart
static const String currencySymbol = '₹';
static const String currencyLocale = 'en_IN';
```

Change both and every screen (balance card, transaction rows, charts,
budget bars) picks it up automatically via `CurrencyFormatter`.

---

## 6. Firestore data model

Both collections are **subcollections under the signed-in user's own
document** — `users/{uid}/transactions/{transactionId}` and
`users/{uid}/budgets/{budgetId}` — never top-level, so the security
rules can cleanly say "only `request.auth.uid == uid` may touch this."

`transactions`:
```
{
  title: string,
  amount: double,        // always positive; sign comes from `type`
  type: "income" | "expense",
  category: string,
  note: string,           // optional
  date: timestamp,
  createdAt: timestamp
}
```

`budgets` (document ID is `"{category}_{month}"`, e.g.
`Groceries_2026-07`, so setting a limit twice for the same category/month
overwrites rather than duplicating):
```
{
  category: string,
  monthlyLimit: double,
  month: string          // "yyyy-MM", e.g. "2026-07"
}
```

Security rules (`firestore.rules`):
```
match /users/{userId}/transactions/{transactionId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
match /users/{userId}/budgets/{budgetId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

---

## 7. AI Analytics setup

The **AI Insights** tab sends a summarized snapshot of your transactions
(monthly totals, category breakdown, budget status, and your most recent
entries — not literally every row, to keep the request small) to
**Google's Gemini API** (`gemini-flash-latest`) and gets back a structured
summary, highlights, and suggestions. Gemini was chosen specifically
because Google AI Studio issues keys with a genuinely free tier (no
billing required) — Anthropic's Claude API needs a funded account for
any real usage. Dart has no official SDK for either, so
`lib/services/ai_insights_service.dart` calls Gemini's `generateContent`
REST endpoint directly over HTTP.

1. **Get a free API key**: go to
   [aistudio.google.com/apikey](https://aistudio.google.com/apikey), sign
   in with a Google account, and click **Create API key**. No credit card
   or billing setup required for the free tier (rate-limited to a handful
   of requests per minute and a few hundred per day — far more than this
   manually-triggered tab will ever use). The key starts with `AIza`.

2. **Never hardcode it.** Pass it at build/run time with `--dart-define`
   so it's never written into a source file that could end up in git:

   ```bash
   flutter run --dart-define=GEMINI_API_KEY=AIza-your-key-here
   ```

   For a release build on your phone:

   ```bash
   flutter run --release --dart-define=GEMINI_API_KEY=AIza-your-key-here -d <device-id>
   ```

   **Convenience script**: `run_dev.sh` (git-ignored) reads the key from a
   local `.env` file (also git-ignored) and forwards it automatically:

   ```bash
   echo "GEMINI_API_KEY=AIza-your-key-here" > .env
   ./run_dev.sh                 # flutter run, debug, picks a connected device
   ./run_dev.sh --release -d <device-id>   # any extra args pass straight through
   ```

   Both `.env` and `run_dev.sh`'s output are already excluded in
   `.gitignore` — **never** put the raw key in any file tracked by git.

3. Without the key set, the AI Insights tab shows an explanatory empty
   state instead of crashing — `AiConstants.hasApiKey` gates the whole
   screen.

4. **Cost**: genuinely free on the rate-limited tier. Generation is still
   manual (tap "Generate insights" / "Regenerate"), never automatic, so
   you won't burn through the daily request quota just by opening the tab.

---

## 8. Notable architecture choices

- **`FirestoreService` is the only file that imports `cloud_firestore`.**
  Everything else — providers, screens — goes through it, so the storage
  layer could be swapped or mocked without touching UI code. It's
  constructed with a `uid` and every collection getter is scoped under
  `users/{uid}/...`; `firestoreServiceProvider` rebuilds it whenever
  `authStateProvider` reports a different signed-in user, so switching
  accounts naturally reconnects to that account's own data.
- **`AuthService` is the only file that imports `google_sign_in` or
  `firebase_auth`.** `google_sign_in` 7.x is a breaking rewrite of the
  package's API — the old `GoogleSignIn().signIn()` call is gone,
  replaced by a `GoogleSignIn.instance.initialize()` + `authenticate()` +
  `authorizationClient.authorizeScopes()` flow. Several tutorials (even
  Firebase's own federated-auth guide, as of this writing) still show the
  removed API; this implementation was verified directly against the
  installed 7.2.0 package source rather than trusting docs that may be
  stale.
- **`AuthGate` is the only thing that decides between `LoginScreen` and
  `RootShell`.** Every screen under `RootShell` can assume it's only ever
  built while signed in — `firestoreServiceProvider` throws loudly if
  something manages to read it while signed out, rather than silently
  reading from nowhere.
- **`AiInsightsService` is the only file that calls the Gemini API**, for
  the same reason. It requests a JSON-schema structured output
  (`responseSchema`) rather than free-form text, so the response is
  always exactly `{summary, highlights, suggestions}` — no markdown
  parsing on the client. Generation is triggered manually from
  `aiInsightsProvider` (a `StateNotifier`, not a `FutureProvider`) since
  it must never fire just because the tab was opened or a Firestore
  stream emitted.
- **Every screen-level total (month balance, category breakdown, 6-month
  trend, daily spending, budget progress) is a derived Riverpod
  `Provider`**, recomputed from the single live `transactionsStreamProvider`
  / `budgetsStreamProvider`. There's no manual re-fetching anywhere.
- **Swipe-to-delete uses `Dismissible`**, not a hand-rolled
  `AnimatedList`, because the underlying list is stream-driven — `Dismissible`
  already animates its own removal (collapse + fade) once the delete lands
  in Firestore and the item drops out of the stream.
- **No per-transaction `Hero` tags.** Home and the Transactions list both
  live in the same `IndexedStack` (so both can be mounted simultaneously),
  and the same transaction can appear in both lists — a shared `Hero` tag
  in that situation risks Flutter's "multiple heroes share the same tag"
  crash. The Add Transaction sheet instead gets a bouncy slide-up via
  `showModalBottomSheet`'s `sheetAnimationStyle` (an `easeOutBack` curve),
  where the "hero-like" motion is most noticeable anyway.
- **The Add Transaction sheet's entrance animation goes through
  `sheetAnimationStyle`, not a hand-supplied `transitionAnimationController`.**
  An earlier version drove a custom controller with a raw `SpringSimulation`
  for a literal spring bounce — that left the controller's status in a
  state the framework didn't recognize as "completed", which silently broke
  `Navigator.pop()`: it ran with no error, but the route's overlay never
  actually got removed. `AnimationStyle` gets the same overshoot feel while
  leaving the controller's lifecycle to the framework.
- **`_handleSave` in the Add Transaction sheet doesn't `await` the Firestore
  write before showing success.** `cloud_firestore`'s write `Future`s only
  resolve once the *server* acknowledges them — with offline persistence on,
  that can hang indefinitely while offline (see
  [flutter/flutter#20871](https://github.com/flutter/flutter/issues/20871)).
  The write is applied to the local cache (and picked up by the live
  stream) the moment it's issued, so the checkmark and auto-dismiss fire
  right away; a genuine failure still surfaces via a snackbar whenever it
  lands.
