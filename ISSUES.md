# HabitPlus — Issues & Bugs Log

## Resolved Issues (2026-12-29)

### Build, Tooling & Fleet Standards
- [x] **ISS-001** (High): Wired conditional `Inject Git Version` build phase (`CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash, write only when changed) and surfaced all three in **Settings > About**. Verified `codesign --verify --deep --strict` on clean and incremental builds.
- [x] **ISS-002** (High): Migrated `NotificationManager` to `@MainActor @Observable` + `async/await` with injectable `NotificationCentering` protocol; moved to `HabitPlus/Utilities/NotificationManager.swift`.
- [x] **ISS-003** (High): Migrated all 21 unit test files in `HabitPlusTests/` to Swift Testing (`@Suite`, `@Test`, `#expect`, `#require`). Zero `XCTest` references remain in `HabitPlusTests/`.
- [x] **ISS-004** (Medium): Added `.swiftformat`, strict `.swiftlint.yml`, and `Makefile` (`lint`, `format`, `check`, `build-release`, `test-ios`, `test-ui`, `dead-code`). `make lint` passes 0/60 violations, 0/60 format issues.
- [x] **ISS-005** (Medium): Upgraded `SWIFT_VERSION = 6.0` and `IPHONEOS_DEPLOYMENT_TARGET = 26.0` across all targets.
- [x] **ISS-006** (Low): Unified `HabitPlusUITests` bundle ID to `net.stinebaker.HabitPlusUITests` in Debug and Release.
- [x] **ISS-007** (Medium): Adopted `Models/DaySelection.swift` (one primary type per file), adopted/migrated `HabitEntryNoteTests.swift`, replaced stale `HabitPersistenceTests.swift`, removed broken orphans (`Hex.swift`, `ColorHexTests.swift`, `HabitDataPersistenceTests.swift`).

### Correctness & Crash-Safety Bugs
- [x] **ISS-008** (High): Fixed `HabitCalculator.isCompleted` to use `completedCount >= target` (verified with RED -> GREEN test).
- [x] **ISS-009** (High): Fixed `getCompletedDaysForMonth` and `getCompletedDaysForYear` to use half-open `[start, nextStart)` intervals, deduplicate days, and enforce `>= target` for multi-per-day habits (verified with RED -> GREEN tests).
- [x] **ISS-010** (High): Removed all force unwraps (`!`) in production code (`swiftlint --strict` `force_unwrapping: error` passes with 0 violations).
- [x] **ISS-011** (High): Replaced `fatalError` in `HabitPlusApp.init()` with graceful `ContentUnavailableView` recovery screen.
- [x] **ISS-012** (Medium): Implemented `NotificationManager.scheduleAllHabitNotifications(for:)` and wired `habitReminderTapped` handling in `ContentView`.
- [x] **ISS-013** (Medium): `ExportManager` now stamps `AppVersion.current().shortVersion` and escapes `\r` alongside `,`, `"`, `\n` (verified with RED -> GREEN test).
- [x] **ISS-014** (Medium): Fixed `Color.toHex()` rounding (`Int((component * 255).rounded())` clamped `0...255`) and fixed `Color("#0000FF")` -> `Color(hex: "#0000FF")` in `HabitOverviewViewModelTests.swift` (verified with RED -> GREEN test).
- [x] **ISS-015** (Medium): `HabitRowView` now syncs `viewModel` on `date` and `habit.completion.count` changes (`updateDate(_:)` added).
- [x] **ISS-028** (Critical — caught by unit tests!): `Calendar(identifier: .gregorian).locale` is `Optional(Locale(identifier: ""))` (empty fixed root locale), NOT `nil`, causing `DateFormatter`/`Date.FormatStyle` to return `"M12"` instead of `"December"`. Fixed via `DateUtils.effectiveLocale`.

### UI, UX, Dark Mode & Accessibility Bugs
- [x] **ISS-016** (Critical): Removed `UIScreen.main.bounds.width * 0.15` from `HabitRowView`; replaced with intrinsic `HStack` + `.fixedSize()`. Zero `UIScreen.main` warnings.
- [x] **ISS-017** (Critical): Replaced all hardcoded `Color.white.opacity(0.45)` surfaces with adaptive `GlassRowModifier` / `GlassCardModifier` and dual Light/Dark `AppBackgroundGradient`.
- [x] **ISS-018** (High): Wired `toggle_archived_view` toolbar button in `ContentView`/`HabitListView` to actually toggle Active vs Archived habits, added `DailySummaryCard`, and removed duplicate `.navigationTitle`.
- [x] **ISS-019** (High): Added **Completion Notes** section to `MonthDetailView` displaying non-empty notes chronologically.
- [x] **ISS-020** (High): Added **Settings** tab (`SettingsView`) with Appearance (`System`/`Light`/`Dark`), First Day of Week (`System`/`Sunday`/`Monday`), Archived Habits browser, Notification status/actions, Export Data link, and About version stamp (`YYYY.M.D (YYYYMMDDNN, <commit>)`).
- [x] **ISS-021** (Medium): `CustomCalendarView`, `MonthGridView`, `MonthDetailView`, and `WeekdayPicker` now honor configured `firstWeekday` (`System`/`Sunday`/`Monday`).
- [x] **ISS-022** (Medium): `MonthDetailView` now shows habit name as title, disables future month navigation and future day cells, and uses `.monospacedDigit()`.
- [x] **ISS-023** (Medium): Simplified `ErrorAlert` message body to crisp plain text with recovery suggestion.
- [x] **ISS-024** (Medium): Added haptic feedback, Reduce Motion checks, `contrastingForeground` color adaptation, and explicit VoiceOver labels/values/hints.
- [x] **ISS-025** (Medium): Wired `HabitFormView` directly to `HabitFormViewModel` (eliminating duplicated state/validation/save logic and `@State` inline-default anti-pattern).
- [x] **ISS-026** (Medium): Added `"Done"` button to `ExportView` and midnight rollover handling in `ContentView` on `scenePhase == .active`.
- [x] **ISS-027** (Low): Added `--demo-data` and `--skip-notifications` launch arguments so automated QA screenshots and UI tests never hang on system permission dialogs.

### Round 1 Visual Critique Fixes (Verified in Screenshots -> Re-verifying in Round 2)
- [x] **ISS-029** (High — Round 1 visual): `HabitRowView` streak/notes `Label` inside `List` aligned icons to a fixed column, pushing `"18d"`/`"Notes"` far right. Replaced with compact `HStack(spacing: 3)`.
- [x] **ISS-030** (Medium — Round 1 visual): Added custom jade-emerald `AccentColor` (`#148A5E` light / `#34C78A` dark) matching the leaf app icon.
- [x] **ISS-031** (Medium — Round 1 visual): Archived habits showed an empty unchecked box in `Archived` view; replaced with a clean `"Archived"` pill capsule.
- [x] **ISS-032** (High — Round 1 visual): Moved `Current Streak`/`Longest Streak` card above the 12-month grid in `HabitOverviewView` (it was hidden under the floating tab bar), and top-aligned `MonthGridView` cards at uniform 136pt height so all month headers line up.
- [x] **ISS-033** (Medium — Round 1 visual): Eliminated empty 6th row in `MonthDetailView` calendar card by computing exact `weekCount`; computed current-month `Success Rate` over elapsed days instead of penalizing future days.

### Round 2 & Round 3 Visual Critique Fixes (Verified in Screenshots -> Round 4 Re-check)
- [x] **ISS-034** (High — Round 2 visual): `WeekdayPicker` selected circles in Dark Mode used white text on bright mint `#34C78A` (~2.1:1 contrast). Switched to near-black ink (`#0A241A`) in Dark Mode (~9.5:1 contrast).
- [x] **ISS-035** (Medium — Round 2 visual): `ExportView` `"App Version"` wrapped onto 2 lines. Renamed to `"Version"` and added `.lineLimit(1).minimumScaleFactor(0.8)`.
- [x] **ISS-036** (Medium — Round 2 visual): `SettingsView` `"Privacy"`/`"License"` rows sat behind floating tab bar. Merged `Appearance` + `Calendar` into `Preferences` and applied `.listSectionSpacing(.compact)`.
- [x] **ISS-037** (Medium — Round 2 functional/visual): `CalendarHabitList` rows did not navigate to `HabitOverviewView` on tap; wrapped in `NavigationLink` and tightened `.contentMargins(.top, 8, for: .scrollContent)`.
- [x] **ISS-038** (Medium — Round 2 accessibility/test): Moved `month_grid_M_Y` accessibility identifier onto the `NavigationLink` itself in `MonthGridView` so VoiceOver and UI tests tap every month card directly.
- [x] **ISS-039** (Medium — Round 3 visual): `CustomCalendarView` selected day circle in Dark Mode still used white text on bright mint `#34C78A`; switched to dark ink `#0A241A` to match `WeekdayPicker`.
- [x] **ISS-040** (Low — Round 3 UX): Added `.submitLabel(.done)` and `.scrollDismissesKeyboard(.interactively)` to `HabitFormView`.
