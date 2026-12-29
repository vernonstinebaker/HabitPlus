# HabitPlus

Native SwiftUI & SwiftData habit tracker for iPhone and iPad supporting once-per-day and multi-per-day habits, custom weekday schedules, streaks, a 12-month yearly heatmap, monthly detail with completion notes, archiving, reminders, and JSON/CSV export.

## Screenshots

| Today (Light) | Today (Dark) | Calendar (Dark) |
| --- | --- | --- |
| ![Habits Light](docs/screenshots/habits-light.jpg) | ![Habits Dark](docs/screenshots/habits-dark.jpg) | ![Calendar Dark](docs/screenshots/calendar-dark.jpg) |

| Yearly Overview | Month Detail & Notes | Settings & About |
| --- | --- | --- |
| ![Yearly Overview](docs/screenshots/overview-light.jpg) | ![Month Detail Dark](docs/screenshots/month-detail-dark.jpg) | ![Settings Dark](docs/screenshots/settings-dark.jpg) |

![iPad Overview](docs/screenshots/ipad-overview-light.jpg)

## Features

- **Once-per-day & multi-per-day habits:** Daily checkmark toggle or bounded `− / count / +` counter with haptics and adaptive color contrast.
- **Weekday scheduling:** Pick specific days (presets for All, Weekdays, Weekends, or any subset) with streak math that skips unscheduled days and resets on missed scheduled days.
- **Calendar & yearly overview:** Interactive month calendar with a Today shortcut and long-press habit creation, plus a 12-month yearly heatmap with inline streak stats.
- **Completion notes:** Optional notes attached to completions, surfaced chronologically in each month's detail view.
- **Archiving & history safety:** Swipe actions to Edit, Archive/Unarchive (preserving full history and streaks), or Delete with a history-aware confirmation dialog.
- **Local reminders:** Per-habit daily notification scheduling via `UserNotifications` (`@MainActor @Observable` `NotificationManager`), plus Settings status and reschedule actions.
- **Data export:** JSON (full metadata, completions, and notes) and CSV (habit summaries) export with proper quoting and bundle version stamping.
- **Preferences & polish:** Light/Dark/System appearance, configurable first day of week (System, Sunday, or Monday), midnight rollover refresh, VoiceOver labels/values, Reduce Motion support, and `monospacedDigit()` metrics.
- **Fleet version stamp:** Conditional `Inject Git Version` build phase stamping `CFBundleShortVersionString` (`YYYY.M.D`), `CFBundleVersion` (`YYYYMMDDNN`), and `GitCommit`, displayed in **Settings → About**.

## Requirements

- Xcode with iOS 26 SDK or later (Swift 6 strict concurrency)
- `swiftlint` and `swiftformat` (optional, for `make lint`)

## Building & Signing

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (gitignored) and set your `DEVELOPMENT_TEAM` if signing for a physical device. Signing overrides stay out of `HabitPlus.xcodeproj/project.xcproj`.
2. Open `HabitPlus.xcodeproj` and select the `HabitPlus` scheme, or build from the command line:

```bash
make lint           # swiftlint --strict && swiftformat --lint
make check          # Debug build (generic iOS Simulator)
make build-release  # Release build (CODE_SIGNING_ALLOWED=NO)
```

To run the test suites on an iOS Simulator:

```bash
make test-ios SIM_DEST='platform=iOS Simulator,name=iPhone 17 Pro Max'
make test-ui  SIM_DEST='platform=iOS Simulator,name=iPhone 17 Pro Max'
```

To launch with deterministic synthetic sample data (in-memory store, skipping notification prompts):

```bash
--demo-data --skip-notifications
```

## Architecture

- **Models & pure logic:** `Habit`, `HabitEntry` (SwiftData `@Model`), `HabitType`, `DaySelection`, `HabitCalculator`, `DateUtils`, `HabitCompletionUtils`, `AppVersion`.
- **State & services:** `@MainActor @Observable` view models (`CalendarViewModel`, `HabitFormViewModel`, `HabitOverviewViewModel`, `HabitRowViewModel`, `MonthDetailViewModel`, `MonthGridViewModel`), `AppSettings`, `NotificationManager` (backed by an injectable `NotificationCentering` protocol), `ErrorHandler`, `ExportManager`.
- **Views:** `ContentView` (3-tab shell: Habits, Calendar, Settings), `HabitListView`, `HabitRowView`, `HabitFormView`, `HabitOverviewView`, `MonthGridView`, `MonthDetailView`, `CalendarView`, `CustomCalendarView`, `CalendarHabitList`, `WeekdayPicker`, `ExportView`, `SettingsView`.
- **Tests:** 21 Swift Testing suites (91 unit tests) in `HabitPlusTests/` covering streaks, date/timezone/weekday boundaries, rounding, validation, duplicate detection, persistence, notes, export escaping, version parsing, and notification scheduling via a fake center; `XCTest` UI suites in `HabitPlusUITests/`.

## Honest Limitations & Remaining Work

- **Local-only storage:** iCloud/CloudKit sync is not enabled yet (requires Apple Developer container provisioning and a CloudKit schema audit).
- **No widgets or macOS app target:** Targets iPhone and iPad (`iOS 26.0+`).
- **App Store release steps:** Physical-device verification of live notification delivery and haptic feel, optional Dark/Tinted app icon variants (and alpha-channel verification), privacy policy URL, and App Store Connect submission remain human-gated (see `NEEDS_HUMAN.md`).
- **UI-free package split:** Core Foundation-only helpers live cleanly inside the single app target alongside SwiftData `@Model` types rather than as a separate SwiftPM package.

## License

This project is licensed under the MIT License (see [LICENSE](LICENSE)). The software is provided "as is", without warranty of any kind.
