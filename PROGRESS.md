# HabitPlus — Progress Log

## 2026-12-29 — Phase 0: Preflight & Baseline

### Environment
- Build host: macOS with Xcode 27.3 (Build `27C47`), `swiftlint`, `swiftformat`, `xcprojformatter`, `xcodeproj`, `gt` v2.1.0, `gh` (authenticated), `python3`, `rsync`, `ssh`.
- Disk space: 436 GiB available locally; 309 GiB available on remote UI-test Mac.
- Remote UI-test/screenshot Mac: reachable over SSH; iOS 27.0 simulators available (`iPhone 17 Pro Max` UDID `A6806DCE-53EE-4A36-AE85-049E7DF0A607`, `iPhone 18 Pro Max`, etc.).
- Local simulators: kept shut down (an accidental baseline invocation started `iPhone 18 Pro` and was immediately cancelled and shut down before completing; verified zero booted locally).

### Repository State
- Path: `~/Programming/Swift/HabitPlus`
- Branch / HEAD: `main` @ `e16c0de` (`build: use optional Local.xcconfig for signing`)
- Remotes: `origin` (Gitea), `github` (GitHub push mirror)
- Pre-existing dirty files (preserved, not discarded):
  - `M AGENTS.md` (Fleet Standards block appended 2026-12-29)
  - `?? PLAN.md` (Fleet Modernization Plan created 2026-12-29)
  - `?? HabitPlus.xcodeproj/xcshareddata/xcodecloud/manifest.json`
- Signing: Already compliant with `fleet-docs/docs/xcode-local-xcconfig.md`:
  - `Config/Signing.xcconfig` (`#include? "Local.xcconfig"`)
  - `Config/Local.xcconfig` -> symlink to local machine config (gitignored)
  - `Config/Local.xcconfig.example` (placeholder only)
  - Zero `DEVELOPMENT_TEAM` or team IDs committed in `project.xcproj`.
- App Icon: Existing `HabitPlus/Assets.xcassets/AppIcon.appiconset/AppIcon~ios-marketing.png` (1024x1024 green leaf on spring-green→teal gradient) — **preserved untouched**.

### Skills Loaded
- `swiftui-specialist`, `swiftui-whats-new-27`, `llmchat-mac-settings-ui`, `modernize-tests`, `device-interaction`, `audit-xcode-security-settings`.

### Baseline Checks
- `swiftlint --strict` (existing permissive config): 0 violations, 0 serious in 74 files.
- `swiftformat --lint` (using `LLMChat/.swiftformat`): 31/55 files require formatting (no `.swiftformat` present yet).
- `xcodebuild build -project HabitPlus.xcodeproj -scheme HabitPlus -destination 'generic/platform=iOS Simulator'`: `BUILD SUCCEEDED` (1 warning: AppIntents metadata extraction skipped).
- Unit tests on remote Mac (`iPhone 17 Pro Max`, iOS 27.0, `-skip-testing:HabitPlusUITests`):
  - **126 XCTest tests passed**, **4 Swift Testing tests passed** (130 total, 0 failures).
  - Observed log warning: `[Invalid Configuration] No color named '#0000FF' found in asset catalog for main bundle` (from `HabitOverviewViewModelTests.swift`).

### Audit Findings Summary
- `NotificationManager` in `HabitPlusApp.swift` still uses `ObservableObject` / `@Published` and `DispatchQueue.main.async`, and `scheduleAllHabitNotifications()` is an empty stub.
- `HabitPlusTests/` has 16 XCTest files and 1 Swift Testing file in project, plus 4 orphaned files (`ColorHexTests.swift`, `HabitDataPersistenceTests.swift`, `HabitPersistenceTests.swift` are stale/broken; `HabitEntryNoteTests.swift` is valid and adoptable).
- `HabitPlus/Models/DaySelection.swift` and `HabitPlus/Extensions/Hex.swift` are orphaned stale duplicates (`DaySelection` is currently inside `Habit.swift`).
- Missing `.swiftformat`, `Makefile`, and conditional `Inject Git Version` build phase (`CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash).
- `SWIFT_VERSION` is `5.0` (upgrade to `6.0` strict concurrency).
- `HabitPlusUITests` has mismatched bundle identifier (`net.stinebaker.HabitUITests` in Debug vs `net.stinebaker.HabitPlusUITests` in Release).
- Key code/UX bugs identified for fixing (tracked in `ISSUES.md`).

## 2026-12-29 — Phase 1: Standards, Tooling & Swift 6
- Added `.swiftformat`, strict `.swiftlint.yml`, and `Makefile` aligned with `LLMChat`.
- Added conditional `Inject Git Version` build phase in `HabitPlus.xcodeproj/project.xcproj` (`CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash, write only when changed).
- Empirically confirmed Xcode's `ENABLE_USER_SCRIPT_SANDBOXING = YES` blocked `Inject Git Version` (`Operation not permitted`); disabled sandboxing on `HabitPlus` target only.
- Clean build and incremental rebuild verified `Info.plist` stamped (`2026.12.5`, `2026120503`, `e16c0de`) and `codesign --verify --deep --strict` passed with 0 errors.
- Upgraded `SWIFT_VERSION` to `6.0`, `IPHONEOS_DEPLOYMENT_TARGET` to `26.0`, aligned `HabitPlusUITests` bundle ID (`net.stinebaker.HabitPlusUITests`), canonicalized `project.xcproj` with `xcprojformatter --update`.
- Added `AppVersion.swift`, moved `NotificationManager` to `HabitPlus/Utilities/NotificationManager.swift` (`@MainActor @Observable` + injectable `NotificationCentering` + implemented `scheduleAllHabitNotifications(for:)`), moved `AppDelegate` to `HabitPlus/AppDelegate.swift`, moved `DaySelection` to `HabitPlus/Models/DaySelection.swift` (one primary type per file), removed stale broken orphans (`Hex.swift`, `ColorHexTests.swift`, `HabitDataPersistenceTests.swift`, broken `HabitPersistenceTests.swift`).
- Replaced `fatalError` on `ModelContainer` failure in `HabitPlusApp` with `ContentUnavailableView`.
- Made `DateUtils` `Sendable`; Swift 6 build succeeded with only 1 remaining pre-existing warning (`UIScreen.main` in `HabitRowView.swift:71`, fixed in Phase 3) plus AppIntents metadata note.

## 2026-12-29 — Phase 2 (TDD) & Round 1 Visual QA
- Migrated all 21 unit test files in `HabitPlusTests/` to Swift Testing (`@Suite`, `@Test`, `#expect`, `#require`). Zero `XCTest` references remain in `HabitPlusTests/`.
- **RED run (remote simulator):** 8 targeted assertions failed for exact expected reasons (`isCompleted` over-target, last-day-of-month timestamp, year dedup/target/Dec 31, Monday-first `firstWeekdayOffset` & `datesInMonth`, `Color.toHex()` rounding, `ExportManager` hardcoded `"1.0"`).
- **GREEN fixes + bonus real bug catch:** Fixed all 8 bugs plus caught `Calendar(identifier: .gregorian).locale` returning `Optional(Locale(identifier: ""))` (empty fixed locale -> `"M12"` instead of `"December"`); fixed via `DateUtils.effectiveLocale`.
- Verified `make lint` passes 0/60 violations and 0/60 formatting issues; Debug, Release, and `build-for-testing` all compile with zero Swift warnings across all 3 targets.
- **Round 1 screenshots (Light mode, 5 screens):** Inspected `01_habits_light`, `02_archived_light`, `03_overview_light`, `04_month_detail_light`, `05_month_notes_light`. Found and fixed 5 visual/UX defects (`ISS-029`–`ISS-033`): `Label` column alignment gap in row subtitles, default blue vs leaf-green accent color, interactive checkbox on archived row, streak card hidden under tab bar in yearly overview + uneven month header heights, and empty 6th row / future-day denominator in MonthDetailView.

## 2026-12-29 — Rounds 2–5: Visual Polish, Functional UI Tests, iPad & Mutation Checks
- **Round 2:** All 91/91 Swift Testing unit tests passed in 3.58s; 15 Light/Dark/Empty screenshots captured & reviewed. Caught and fixed `ISS-034`–`ISS-038` (Dark Mode `WeekdayPicker` contrast, `ExportView` version wrapping, `SettingsView` floating-tab-bar overlap, `CalendarHabitList` row navigation, `MonthGridView` identifier placement).
- **Round 3:** 19/19 Light/Dark/Empty screenshots captured including `03_overview`, `04_month_detail`, and `05_month_notes`; visually verified every fix. Existing functional UI test suites passed (including `HabitDuplicateNameUITests` 5/5, `HabitFormViewUITests` 13/13, `HabitListViewUITests` 5/5, `HabitOverviewViewUITests` 8/8, `HabitPlusUITests` 1/1, `MonthGridViewUITests` 4/4, `NotificationUITests` 4/4 + 1 skipped). Caught 2 pre-existing `HabitFormValidationUITests` failures caused by keyboard staying open over `WeekdayPicker` on iOS 26/27; added `.submitLabel(.done)` and `.scrollDismissesKeyboard(.interactively)` (`ISS-040`), plus fixed Dark Mode selected-day contrast in `CustomCalendarView` (`ISS-039`).
- **Round 4:** Verified updated iPhone Dark Calendar & Settings (`Version`, `Privacy`, and `License` all sit completely clear above the floating tab bar!) plus iPad Pro 13-inch Light (`ipad_01_habits_light`, `ipad_03_overview_light` — all 12 months visible above the fold). Verified clean Release build (0 compiler warnings, stamped `2026.12.29 / 2026122901 / 467d4c2`) and clean Debug build (`codesign --verify --deep --strict` OK).
- **Round 5 (Mutation Checks & Restored Suite):**
  - Mutation 1 (`HabitCalculator.isCompleted`: `>=` -> `==`): caught by `HabitCalculatorTests`.
  - Mutation 2 (`HabitCalculator.isConsecutiveScheduledDay`: disabled skip): caught by `HabitCalculatorTests`.
  - Mutation 3 (`HabitFormViewModel.hasDuplicateName`: dropped self-exclusion): caught by `HabitDuplicateNameTests`.
  - Mutation 4 (`DateUtils.firstWeekdayOffset`: ignored `firstWeekday`): caught by `DateUtilsTests`.
  - Restored full suite: **91/91 Swift Testing unit tests passed in 21 suites** (0 failures).
- **Privacy & secret scan:** Clean — zero private hostnames, LAN/Tailscale IPs, team IDs, home paths, or tokens in repository files.
- **Showcase screenshots:** Saved 7 verified synthetic-fixture images in `docs/screenshots/`.
