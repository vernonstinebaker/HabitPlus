# HabitPlus — Issues & Bugs Log

## Open Issues (Pre-Fix Audit, 2026-12-29)

### Build, Tooling & Fleet Standards
- [ ] **ISS-001** (High): Missing conditional `Inject Git Version` build phase (`CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash) and no UI displaying all three values.
- [ ] **ISS-002** (High): `NotificationManager` in `HabitPlus/HabitPlusApp.swift` uses legacy `ObservableObject` / `@Published` and `DispatchQueue.main.async` instead of `@MainActor @Observable` + `async/await`.
- [ ] **ISS-003** (High): 16 unit test files in `HabitPlusTests/` still use `XCTest` instead of Swift Testing (`@Suite`, `@Test`, `#expect`).
- [ ] **ISS-004** (Medium): Missing `.swiftformat` and `Makefile` fleet quality-gate targets (`lint`, `check`, `test`, `dead-code`); `.swiftlint.yml` lacks fleet strict rules (`force_unwrapping`, `force_cast`, `force_try`, `implicitly_unwrapped_optional`, `disable_requires_reason`).
- [ ] **ISS-005** (Medium): `SWIFT_VERSION` is `5.0` instead of `6.0`; `IPHONEOS_DEPLOYMENT_TARGET` is `18.0` instead of `26.0`.
- [ ] **ISS-006** (Low): `HabitPlusUITests` bundle identifier differs between Debug (`net.stinebaker.HabitUITests`) and Release (`net.stinebaker.HabitPlusUITests`).
- [ ] **ISS-007** (Medium): Orphaned stale files in git not in `project.xcproj` (`HabitPlus/Extensions/Hex.swift`, `HabitPlus/Models/DaySelection.swift`, `HabitPlusTests/ColorHexTests.swift`, `HabitDataPersistenceTests.swift`, `HabitEntryNoteTests.swift`, `HabitPersistenceTests.swift`).

### Correctness & Crash-Safety Bugs
- [ ] **ISS-008** (High): `HabitCalculator.isCompleted` checks `completedCount == target` instead of `>= target` for `multipleTimesPerDay`.
- [ ] **ISS-009** (High): `HabitCalculator.getCompletedDaysForMonth` uses `<= endOfMonth` (midnight 00:00:00), dropping entries on the last day of the month with non-midnight timestamps; `getCompletedDaysForYear` has the same boundary bug AND omits deduplication and `>= target` grouping for `multipleTimesPerDay`.
- [ ] **ISS-010** (High): Force unwraps (`!`) in `HabitCalculator.swift`, `DateUtils.swift`, `HabitFormViewModel.swift`, `HabitFormView.swift`, `HabitCompletionUtils.swift`, `MonthDetailView.swift`.
- [ ] **ISS-011** (High): `HabitPlusApp.init()` calls `fatalError` if `ModelContainer` initialization fails instead of rendering a graceful recovery screen.
- [ ] **ISS-012** (Medium): `NotificationManager.scheduleAllHabitNotifications()` is an empty stub; `habitReminderTapped` notification is posted but never handled.
- [ ] **ISS-013** (Medium): `ExportManager` hardcodes `appVersion: "1.0"` instead of reading bundle version; CSV escaping misses formula injection safety? (Actually quotes `,`, `"`, `\n` — verify `\r` too!).
- [ ] **ISS-014** (Medium): `Color.toHex()` uses truncating `UInt8(red * 255)` instead of rounding, and `HabitOverviewViewModelTests.swift` passes `Color("#0000FF")` (missing `hex:`), emitting `[Invalid Configuration] No color named '#0000FF'` warnings at runtime.
- [ ] **ISS-015** (Medium): `HabitRowView` holds `viewModel` initialized once in `.onAppear` (`if viewModel == nil`), so switching dates in `CalendarView` or modifying completions in `MonthDetailView` leaves row state stale!

### UI, UX, Dark Mode & Accessibility Bugs
- [ ] **ISS-016** (Critical): `HabitRowView` constrains the completion control cluster to `UIScreen.main.bounds.width * 0.15` (~59pt on iPhone), which uses deprecated `UIScreen.main` AND clips/overlaps multi-per-day `minus.circle + indicator + plus.circle` controls!
- [ ] **ISS-017** (Critical): `glassRow()` and `Form` sections hardcode `Color.white.opacity(0.45)`, which destroys Dark Mode readability and creates washed-out white cards!
- [ ] **ISS-018** (High): `HabitListView` toolbar `archivebox` button is a dead no-op (`// Archive toggle functionality removed for now`), and `HabitListView` duplicates `.navigationTitle("Habits")` already set in `ContentView`.
- [ ] **ISS-019** (High): Completion notes can be saved when checking off a habit, **but there is no UI anywhere in the app to view saved completion notes**.
- [ ] **ISS-020** (High): No Settings screen — users cannot manage Appearance (System/Light/Dark), First Day of Week (System/Sunday/Monday), Archived Habits, Notification permissions, or view App Version + GitCommit.
- [ ] **ISS-021** (Medium): `MonthDetailView`, `MonthGridView`, and `CustomCalendarView` hardcode Sunday-first weekday headers regardless of `calendar.firstWeekday`.
- [ ] **ISS-022** (Medium): `MonthDetailView` lacks a navigation title (habit name), does not disable/style future month navigation or future day cells, and lacks `.monospacedDigit()` on stats.
- [ ] **ISS-023** (Medium): `ErrorAlert` places an `HStack` + `Image` inside SwiftUI `.alert` `message:`, which SwiftUI strips to plain text.
- [ ] **ISS-024** (Medium): Missing Reduce Motion checks on view animations (`symbolEffect`, year transition, list transitions), missing VoiceOver labels on `HabitRowView` `-`/`+`/check buttons and calendar arrows/cells, and missing haptic feedback on completions.
- [ ] **ISS-025** (Medium): `HabitFormView` duplicates `HabitFormViewModel` state/save logic instead of using `HabitFormViewModel` (and doesn't dismiss cleanly or show disabled reason / empty-name guidance).
- [ ] **ISS-026** (Medium): `ExportView` has no Close/Done button in its modal toolbar; `ContentView` does not handle midnight rollover when returning to foreground.
- [ ] **ISS-027** (Low): `HabitPlusApp` unconditionally requests notification permission immediately on launch (even during automated screenshots/UI testing).
