# HabitPlus — Decisions Log

## 2026-12-29

### D-001: Keep iOS/iPadOS Scope (No Unrequested macOS Target)
- `HabitPlus.xcodeproj` targets `iphoneos` (`TARGETED_DEVICE_FAMILY = 1,2`, iPhone + iPad).
- Neither `PLAN.md` nor the codebase includes a macOS target. We keep the project focused on iOS/iPadOS and apply native polish for both iPhone and iPad sizes.

### D-002: Deployment Target `26.0` and `SWIFT_VERSION = 6.0`
- Bumping `IPHONEOS_DEPLOYMENT_TARGET` from `18.0` to `26.0` matches the preferred `iPhone 17 Pro Max, iOS 26.0` simulator runtime, enables native Liquid Glass (`glassEffect`), and keeps compatibility across iOS 26 and iOS 27 simulators without restricting to iOS 27-only APIs.
- Bumping `SWIFT_VERSION` to `6.0` enforces Swift 6 strict concurrency across `HabitPlus`, `HabitPlusTests`, and `HabitPlusUITests`.

### D-003: Preserve Existing App Icon Untouched
- `HabitPlus/Assets.xcassets/AppIcon.appiconset/AppIcon~ios-marketing.png` already contains a finished 1024x1024 custom icon (glossy green leaf on spring-green→teal gradient). Per fleet rules, we leave the icon file untouched.

### D-004: Conditional `Inject Git Version` Phase + Settings/About Screen
- Wire `Inject Git Version` into `HabitPlus.xcodeproj/project.xcproj` following `fleet-docs/docs/app-versioning.md` and `OstensibleMammal` (`CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash, write only when changed to preserve incremental CodeSign seal).
- Add a clean **Settings** tab (or gear button sheet — we use a 3rd **Settings** tab or toolbar gear sheet? **Decision:** Use a **gear button sheet** or **3rd Settings tab**: a 3rd `Settings` tab keeps navigation effortless on iPhone & iPad, surfaces Archived Habits, Appearance, First Day of Week, Reminders, Export Data, and About/Version `YYYY.M.D (YYYYMMDDNN, <commit>)` in one obvious place, and leaves `Habits` and `Calendar` toolbars uncluttered!).
- Actually keep `Export` reachable from Settings AND retain the `export_button` identifier on Habits toolbar or move cleanly — wait: keeping `export_button` on Habits toolbar OR inside Settings? Existing UI tests (`ExportViewUITests.swift`) may tap `export_button`! Keeping `export_button` on Habits toolbar AND linking Export in Settings preserves backwards compatibility while improving discoverability.

### D-005: `ENABLE_USER_SCRIPT_SANDBOXING = NO` on `HabitPlus` Target
- Confirmed empirically: with `ENABLE_USER_SCRIPT_SANDBOXING = YES`, Xcode's `sandbox-exec` blocks `Inject Git Version` from reading `.git/` and writing `Info.plist` (`Operation not permitted`).
- Disabled user script sandboxing on the `HabitPlus` target only (keeping test targets sandboxed), matching `OstensibleMammal` and sibling repos.

### D-006: Orphaned Duplicate Files Cleanup
- `HabitPlus/Models/DaySelection.swift`: adopt as the canonical file by moving `DaySelection` out of `Habit.swift` (one primary type per file) and adding it to `project.xcproj`.
- `HabitPlus/Extensions/Hex.swift`: remove (stale broken duplicate of `DaySelection` + force-unwrapping `Calendar` helper; never included in `project.xcproj`).
- `HabitPlusTests/ColorHexTests.swift`, `HabitDataPersistenceTests.swift`, `HabitPersistenceTests.swift`: remove stale broken orphans (reference nonexistent `Habit.fetchRequest()` or wrong fallback `#808080`) and replace with clean Swift Testing suites (`HabitPersistenceTests.swift` using `FetchDescriptor<Habit>` and comprehensive `ColorExtensionTests.swift`).
- `HabitPlusTests/HabitEntryNoteTests.swift`: valid coverage — migrate to Swift Testing and include in `project.xcproj`.

### D-007: Core Logic Isolation (`HabitKit`?) vs In-Target Cleanliness
- `HabitPlus` models (`Habit`, `HabitEntry`) use `@Model` (SwiftData) and `Color` (`SwiftUI`) inside the single Xcode app target (`HabitPlus`). Creating a separate SwiftPM package would require splitting `@Model` types or adding heavy DTO duplication across 20 source files for minimal gain in a single-target iOS app. Instead, we keep Foundation-only logic cleanly isolated (`HabitCalculator`, `DateUtils`, `DaySelection`, `HabitType`, `AppVersion`, `HabitCompletionUtils`) with zero SwiftUI imports so it stays portable and fast to reason about. Documented honestly here and in `README.md`.

### D-008: Demo/Screenshot Seeding Flag (`--demo-data`)
- Support an explicit launch argument `--demo-data` (uses an **in-memory** `ModelContainer` and skips OS notification permission prompts) that populates realistic synthetic golden fixtures (morning/evening/multi-per-day/scheduled-weekday habits, streaks, completion notes, and one archived habit) strictly for automated QA screenshots and UI verification. Normal launches never seed demo data and always persist to disk.
- Also skip OS notification permission prompt when `-UITesting` or `--skip-notifications` is present so UI tests never stall on system permission dialogs.

### D-009: Keep `HabitPlusUITests` as XCTest
- Per `modernize-tests`, `XCUIAutomation` tests cannot be migrated to Swift Testing and must remain `XCTest`. All unit tests in `HabitPlusTests/` migrate 100% to Swift Testing (`@Suite`, `@Test`, `#expect`, `#require`).
