# Weekly — Rhythm-Based Productivity App

> Manage your life in weekly rhythms. One week at a time.

**Weekly** is a cross-platform Flutter application that helps users plan, track, and reflect on their productivity using the week as the fundamental time unit. It combines daily focus-time logging, mood tracking, AI-powered goal breakdowns, a built-in focus timer, and voice-driven goal creation to deliver a complete weekly planning experience — all running locally on the device with no backend required.

---

## Table of Contents

1. [Features Overview](#features-overview)
2. [Tech Stack & Why Flutter](#tech-stack--why-flutter)
3. [Architecture & Project Structure](#architecture--project-structure)
4. [Feature Deep-Dive](#feature-deep-dive)
5. [Challenges We Faced & How We Solved Them](#challenges-we-faced--how-we-solved-them)
6. [Getting Started](#getting-started)
7. [Building for Production](#building-for-production)
8. [Roadmap](#roadmap)
9. [License](#license)

---

## Features Overview

| Feature | Description |
|---|---|
| **Weekly Overview Dashboard** | Displays the current (or any past) week with total focus time, days meeting the daily goal, and per-day cards |
| **Daily Logging** | Record focus minutes, mood (Happy / Okay / Sad), a work summary, and free-form notes for each day |
| **Focus Timer** | Built-in stopwatch with Start → Pause → Continue → Finish flow; auto-saves minutes to the day's log |
| **AI Weekly Goal Setup** | Describe a goal in plain text; the AI (Groq Llama 3.3 70B) breaks it into 7 progressive daily tasks with subtasks |
| **Voice Goal Creation 🎤** | Hold-to-talk voice conversation with an AI coach that captures your goal and daily hours, then auto-generates tasks |
| **AI Weekly Summary** | One-tap generation of a reflective report: Summary, Wins, Areas to Improve, Next Week plan |
| **AI Goal Feedback** | End-of-week AI review that scores performance and gives personalised, compassionate feedback |
| **Task Management** | Edit daily tasks, add subtasks, toggle completion per day, track overall completion rate |
| **Dark Mode** | Full Material 3 light & dark theme with custom colour palette and Google Fonts |
| **Multi-Language (i18n)** | English and Chinese, switchable at runtime; language preference persists across sessions |
| **Onboarding Flow** | First-launch guided setup that lets the user pick a daily focus-time goal before entering the app |
| **Settings** | Adjust daily goal, toggle dark mode, switch language, clear all data, view Terms / Privacy |
| **Crisis Detection** | If log content contains crisis-related language, the AI summary and feedback are replaced with helpline resources |

---

## Tech Stack & Why Flutter

| Layer | Technology | Why |
|---|---|---|
| **Framework** | Flutter 3.x (Dart 3.10+) | Single codebase for Android, iOS, Web, Windows, macOS, and Linux. Hot-reload makes iteration extremely fast. |
| **State Management** | Riverpod 2.x | Compile-time safe, testable, and doesn't require `BuildContext` — perfect for service-layer integration. |
| **Routing** | GoRouter 14.x | Declarative URL-based routing with redirect guards (used for the onboarding gate). |
| **Local Storage** | SharedPreferences | Cross-platform key-value store that works identically on mobile, desktop, and web — no native SQLite FFI issues. |
| **AI Backend** | Groq API (Llama 3.3 70B) | Free-tier cloud inference with sub-second latency; called via plain HTTP — no vendor SDK dependency. |
| **Voice** | `speech_to_text` + `flutter_tts` | Platform speech engines for real-time STT and TTS; no external API cost. |
| **Design** | Material 3 + Google Fonts (Plus Jakarta Sans) | Modern, accessible design system with automatic colour-role mapping. |
| **Date Handling** | `intl` | Locale-aware date formatting and week-start calculations (ISO Monday-start weeks). |

### Why Flutter was the right choice

1. **One codebase, six platforms** — We needed Android + Web at minimum. Flutter let us ship both from the same Dart source without any platform-specific UI code.
2. **Rapid prototyping** — Hot-reload + Riverpod's declarative providers meant we could iterate on state logic in seconds.
3. **Rich widget library** — Material 3 `ColorScheme.fromSeed()` gave us a polished dark/light theme with a single seed colour.
4. **Dart's async model** — `async/await` and `Future`/`Stream` made it straightforward to coordinate AI API calls, speech recognition, and database writes without callback hell.

---

## Architecture & Project Structure

The app follows a **layered architecture** with clear separation of concerns:

```
lib/
├── main.dart                          # App entry — ProviderScope → MaterialApp.router
│
├── models/                            # Pure data classes (no Flutter imports)
│   ├── day_log.dart                   #   Daily log record (date, minutes, mood, summary, notes)
│   ├── focus_session.dart             #   In-memory timer state (start, pause, elapsed)
│   ├── mood.dart                      #   Enum with emoji + display name helpers
│   ├── user_settings.dart             #   Preferences (goal, dark mode, language)
│   ├── week_summary.dart              #   AI-generated weekly report
│   └── weekly_goal.dart               #   Goal + 7 daily tasks + completion maps
│
├── services/                          # Platform / network layer
│   ├── ai_service.dart                #   Abstract AiService + MockAiService + GroqService
│   ├── database_service.dart          #   Legacy sqflite service (kept for reference)
│   └── storage_service.dart           #   Active storage via SharedPreferences (JSON blobs)
│
├── providers/                         # Riverpod providers & controllers
│   └── app_providers.dart             #   All FutureProviders, StateNotifierProviders, actions
│
├── screens/                           # UI pages
│   ├── onboarding_screen.dart         #   First-launch goal setup
│   ├── weekly_overview_screen.dart    #   Home — week navigator, day cards, goal card
│   ├── daily_log_screen.dart          #   Edit a day's log
│   ├── focus_timer_screen.dart        #   Stopwatch with pause/continue
│   ├── weekly_review_screen.dart      #   AI-generated summary display
│   ├── settings_screen.dart           #   Preferences & data management
│   ├── terms_of_use_screen.dart       #   Legal: Terms
│   └── privacy_policy_screen.dart     #   Legal: Privacy
│
├── router/
│   └── app_router.dart                #   GoRouter config with onboarding redirect
│
├── theme/
│   └── app_theme.dart                 #   Material 3 light/dark ThemeData
│
├── l10n/
│   └── app_localizations.dart         #   Manual i18n delegate with en/zh string maps
│
└── utils/
    └── date_utils.dart                #   ISO week helpers (Monday-start)
```

### Data Flow

```
User Action
    ↓
Screen (Widget)  ── reads ──→  Riverpod Provider (FutureProvider / StateNotifier)
    ↓                                       ↓
calls controller method              reads StorageService / AiService
    ↓                                       ↓
controller writes data            returns parsed model
    ↓
invalidates providers  →  UI rebuilds automatically
```

---

## Feature Deep-Dive

### 1. Weekly Overview Dashboard

The home screen shows a **navigable week strip** (previous / next / jump to date). For the selected week it renders:

- **Stat cards** — total focus time and days that met the daily goal (calculated from `List<DayLog>`).
- **7 day cards** — each shows date, focus time, mood emoji, and a colour indicator for goal met / missed / no data.
- **Goal card** — if a `WeeklyGoal` exists for the week, it shows the goal description, completion progress bar, today's task, and quick links to manage or view feedback.
- **Action buttons** — "Set Weekly Goal", "Generate AI Summary", "Today's Log".

Week navigation uses `setState` to update `_selectedWeekStart` / `_selectedWeekEnd` strings, which automatically re-fetch data through `weekLogsProvider.family`.

### 2. Daily Logging

Each day's record is a `DayLog` containing:

| Field | Type | Purpose |
|---|---|---|
| `date` | `String` (YYYY-MM-DD) | Primary key for date-based lookup |
| `focusMinutes` | `int` | Total productive minutes |
| `mood` | `Mood` enum | Happy 😊 / Okay 😐 / Sad 😔 |
| `summary` | `String?` | Short description of work done |
| `notes` | `String?` | Free-form reflection |

The `DayLogController` (a `StateNotifier`) handles insert-or-update logic and invalidates all related providers so the overview refreshes instantly.

### 3. Focus Timer

A dedicated stopwatch screen backed by `FocusSession` — an in-memory model (not persisted to disk until the user taps **Finish**).

- **Start** creates a `FocusSession.start(today)` recording `startTime`.
- **Pause** records `pauseStartTime`; **Continue** calculates paused duration and accumulates it.
- **Finish** computes `totalMinutes = (endTime - startTime - pausedDuration) / 60000`, then auto-creates or updates the day's `DayLog` with the new minutes added.

A `Timer.periodic(1 second)` drives the display counter while the session is active.

### 4. AI-Powered Weekly Goal Setup

Users describe a goal in free text (e.g., "Learn Flutter and build a todo app") and specify daily work hours. The `GroqService.breakdownWeeklyGoalWithHours()` method:

1. Builds a structured prompt telling the AI to return `TASK_TITLE::SUBTASK1::SUBTASK2|||...|||MOTIVATION`.
2. Sends it to Groq's Llama 3.3 70B endpoint via `http.post`.
3. Parses the `|||`-delimited response into 7 task strings and a motivational message.
4. Creates a `WeeklyGoal` object with empty completion maps and saves it to SharedPreferences.

The `::` delimiter inside each task separates the main title from subtasks, enabling the UI to render a collapsible task/subtask hierarchy.

### 5. Voice Goal Creation 🎤

A conversational flow powered by `speech_to_text` (STT) and `flutter_tts` (TTS):

1. AI greets the user and asks for their goal (TTS).
2. User holds the mic button and speaks → STT transcribes in real-time.
3. AI acknowledges and asks for daily hours (TTS).
4. User speaks hours → parsed from natural language ("three hours", "2").
5. AI calls `breakdownWeeklyGoalWithHours()` and creates the goal.

The conversation state machine: `Initial → GetGoal → GetHours → CreateWithAI → Success`.

### 6. AI Weekly Summary

`GroqService.generateWeeklySummary()` collects all `DayLog` entries for the week, builds a detailed prompt including focus stats, mood distribution, and work summaries, then instructs the model to return 4 sections separated by `|||`:

1. **Summary** — factual overview of the week.
2. **Wins** — things the user did well.
3. **Areas to Improve** — constructive, opportunity-framed suggestions.
4. **Next Week** — actionable bullet points.

The response is parsed with **multi-level fallbacks** (see [Challenges](#5-parsing-unpredictable-ai-responses)).

### 7. AI Goal Feedback

When the user ends the week (or all 7 tasks are completed), `generateGoalFeedback()` sends completion data to the AI. Response tone varies by completion rate:

| Rate | Tone |
|---|---|
| ≥ 85% | Enthusiastic praise, push further |
| 60–84% | Positive reinforcement, gentle nudge |
| 30–59% | Constructive, identify blockers |
| < 30% | Compassionate, suggest smaller goals |

### 8. Dark Mode & Theming

`AppTheme._buildTheme(Brightness)` generates a full `ThemeData` from a single seed colour (`#6658FF`) using Material 3's `ColorScheme.fromSeed()`. For dark mode, surface colours are manually overridden to a deep navy palette (`0xFF0C111C` → `0xFF090C16`) for a premium feel. Google Fonts' **Plus Jakarta Sans** is applied globally via `GoogleFonts.plusJakartaSansTextTheme()`.

### 9. Multi-Language Support

`AppLocalizations` is a hand-rolled `LocalizationsDelegate` with two string maps (`en`, `zh`). Every screen calls `AppLocalizations.of(context).translate('key')`. The selected language is stored in `UserSettings.languageCode` and drives `MaterialApp.router`'s `locale` parameter — changing language triggers a full widget rebuild.

### 10. Crisis Content Detection

Both `MockAiService` and `GroqService` scan log content for crisis-related keywords before processing. If detected, the AI summary/feedback is **entirely replaced** with:

- A compassionate acknowledgment.
- Crisis helpline numbers (988, 741741, findahelpline.com).
- Encouragement to reach out.

This ensures the app never gives productivity advice when a user may be in distress.

---

## Challenges We Faced & How We Solved Them

### 1. Cross-Platform Storage — sqflite doesn't work on Web

**Problem:** We originally built the persistence layer on `sqflite`, which uses native SQLite bindings. When we tried to run on **Web**, it crashed immediately because there are no SQLite FFI bindings in the browser.

**Solution:** We created `StorageService` — a **SharedPreferences-based** storage layer that serialises every model to JSON and stores it as key-value strings. SharedPreferences works identically on Android, iOS, Web, Windows, macOS, and Linux. The old `DatabaseService` (sqflite) was kept in the codebase for reference but is no longer used. All providers now point to `StorageService.instance`.

---

### 2. Parsing Unpredictable AI Responses

**Problem:** We instruct the Groq model to return 4 sections separated by `|||`, but LLMs don't always follow formatting instructions. Sometimes the model would return section headers like `SUMMARY:`, use double-newlines, or forget the separator entirely.

**Solution:** We implemented a **multi-level fallback parser** in `generateWeeklySummary()`:

1. **Try `|||` split** — the happy path. If we get ≥ 4 parts, use them.
2. **Try section-header regex** — split on `SUMMARY|WINS|AREAS TO IMPROVE|NEXT WEEK`.
3. **Try double-newline split** — `\n\n+` as a last resort.
4. **Graceful degradation** — if we still don't have enough parts, use whatever text we got as the summary and generate the remaining sections from raw statistics.

This ensures the user **always** sees a result, even when the AI doesn't cooperate.

---

### 3. Week Start Day Consistency

**Problem:** Dart's `DateTime.weekday` returns 1 = Monday … 7 = Sunday, but different locales and platforms may assume Sunday-start weeks. If week boundaries are inconsistent, logs get attributed to the wrong week.

**Solution:** All week calculations go through `DateUtils.getWeekStart()` which explicitly anchors to `DateTime.monday`:

```dart
static DateTime getWeekStart(DateTime date) {
  final daysFromMonday = (date.weekday - weekStartDay) % 7;
  return date.subtract(Duration(days: daysFromMonday));
}
```

Every provider, every screen, and every AI prompt uses this single source of truth for week boundaries.

---

### 4. Focus Timer Accuracy During Pause/Resume

**Problem:** A naive timer that simply counts elapsed seconds gives wrong results when the user pauses and resumes. The paused duration must be subtracted or the reported focus time is inflated.

**Solution:** `FocusSession` tracks `startTime`, `endTime`, and `pausedDuration` (cumulative milliseconds). On pause, we record `pauseStartTime`; on resume, we add `(now - pauseStartTime)` to `pausedDuration`. Final minutes:

```dart
int get totalMinutes {
  final elapsed = (endTime ?? now) - startTime - (pausedDuration ?? 0);
  return (elapsed / 60000).floor();
}
```

---

### 5. Riverpod Provider Invalidation Chain

**Problem:** After saving a `DayLog`, the weekly overview didn't update because `weekLogsProvider`, `currentWeekSummaryProvider`, and `weeklyGoalProvider` are all **separate** FutureProviders. Riverpod won't automatically know that a new log means the week stats are stale.

**Solution:** Every controller method (`saveDayLog`, `generateSummary`, `toggleTaskCompletion`, etc.) manually calls `ref.invalidate(...)` on all related providers after a successful write:

```dart
ref.invalidate(dayLogProvider(log.date));
ref.invalidate(currentWeekLogsProvider);
ref.invalidate(currentWeekSummaryProvider);
ref.invalidate(weekLogsProvider((start: weekStart, end: weekEnd)));
```

This guarantees the UI rebuilds with fresh data everywhere.

---

### 6. Onboarding Redirect Without Flicker

**Problem:** On cold start, `hasCompletedOnboardingProvider` is in a loading state. If GoRouter's redirect fires before the async check completes, it may briefly flash the wrong screen.

**Solution:** The redirect guard checks for `AsyncLoading` first and returns `null` (no redirect) while the settings are still loading. This keeps the user on a neutral state until the onboarding check resolves:

```dart
redirect: (context, state) {
  if (hasCompletedOnboardingAsync is AsyncLoading) return null;
  // ... actual redirect logic
}
```

---

### 7. AI Task Format — Storing Subtasks in a Single String

**Problem:** The AI returns tasks with subtasks in a flat string like `"Research (2h)::Find sources::Read papers"`. Storing this in SQLite or SharedPreferences as a structured tree would complicate the schema.

**Solution:** We keep the `::` delimiter as-is in storage and parse it on-demand via `WeeklyGoal.getStructuredTask(dayIndex)`:

```dart
DailyTaskInfo getStructuredTask(int dayIndex) {
  final parts = getTaskForDay(dayIndex).split('::');
  return DailyTaskInfo(
    title: parts[0],
    subtasks: parts.length > 1 ? parts.sublist(1) : [],
  );
}
```

This avoids schema changes while still giving the UI a rich task/subtask hierarchy.

---

### 8. Groq API Key Management

**Problem:** Hardcoding API keys in source code is a security risk, especially in open-source or team projects.

**Current state:** The key is placed directly in `app_providers.dart` for development convenience. **For production**, we recommend moving it to:

- **Environment variables** via `--dart-define=GROQ_API_KEY=xxx` at build time.
- **A secure vault** like Flutter Secure Storage or platform keychain.
- **A backend proxy** that holds the key server-side.

---

## Getting Started

### Prerequisites

- Flutter SDK **3.10.1** or higher
- Dart SDK **3.10.1** or higher
- (Optional) Android Studio / Xcode for mobile builds
- (Optional) Chrome for web testing

### Install & Run

```bash
# 1. Clone the repo
git clone <repository-url>
cd flutter_weekly

# 2. Install dependencies
flutter pub get

# 3. Run on your preferred platform
flutter run                   # default connected device
flutter run -d chrome         # web
flutter run -d windows        # desktop
flutter run -d <device-id>    # specific device (run `flutter devices` to list)
```

### First Launch

1. **Onboarding** — set your daily focus-time goal (default 2 hours).
2. **Weekly Overview** — you're on the home screen. Tap a day card or "Today's Log" to start logging.
3. **Set a Goal** — tap "Set Weekly Goal", describe what you want to achieve, and let AI break it down.
4. **Focus Timer** — use the built-in timer to track real working sessions.
5. **End of Week** — generate an AI summary and review your progress.

---

## Building for Production

### Android APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Play Store)

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS (requires macOS)

```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
# Output: build/web/
```

### Windows

```bash
flutter build windows --release
```

---

## Roadmap

- [ ] Move API key to environment variables / secure storage
- [ ] Data export & import (JSON / CSV)
- [ ] Monthly / yearly statistics with charts
- [ ] Notification reminders (daily log, weekly review)
- [ ] Pomodoro mode in focus timer
- [ ] Cloud backup & sync
- [ ] Additional languages (Spanish, French, Japanese)
- [ ] Unit & widget test coverage

---

## License

This project is private and not published to pub.dev. Add your preferred license here.

---

**Weekly** — Make every week count. ✨
