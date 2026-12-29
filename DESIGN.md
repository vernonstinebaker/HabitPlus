# HabitPlus — Design System & Craft Guide

## Aesthetic Direction
HabitPlus has an unmistakable native identity grounded in its existing custom app icon: a sculpted glossy leaf over a **spring green -> jade -> teal** gradient. The UI pairs that calm, organic atmosphere with crisp iOS 26 Liquid Glass surfaces and unmistakable typographic hierarchy.

- **Light appearance:** Soft spring-green to jade to teal atmospheric wash behind luminous frosted white glass rows and cards (`#FFFFFF` translucent with crisp hairline borders), deep ink primary text, and muted slate secondary labels.
- **Dark appearance:** Deep forest-jade to pine to abyss-teal atmospheric gradient behind dark smoked translucent glass surfaces (`secondarySystemGroupedBackground` adapted for dark mode, never flat white), crisp light labels, and high-contrast vibrant habit colors.
- **Zero hardcoded white row overlays** (`Color.white.opacity(0.45)` is banned because it breaks Dark Mode). All row/card surfaces adapt automatically via semantic `glassRow()` / `glassCard()` helpers.

## Typography & Hierarchy
- **Screen titles:** Native large navigation titles (`Habits`, `Calendar`, `Settings`) with no duplicate title declarations.
- **Metrics & counters:** Rounded bold display numbers with `.monospacedDigit()` on streaks, completion counts (`2/3`), success rates (`85%`), years, and calendar day numerals so values never jitter as numbers change.
- **Labels:** Short, scannable native iOS hierarchy (`.headline` habit names, `.caption` metadata and streaks, uppercase section headers via native grouped styling where appropriate).
- **Dynamic Type:** Avoid tiny fixed font sizes for readable text; keep micro labels legible in the compact yearly heatmap grid and use scalable text styles everywhere else.

## Color & Contrast
- Primary background gradient (`AppBackgroundGradient`) derives directly from the existing leaf app icon stops:
  - Light mode: spring green `(0.47, 0.78, 0.25)` -> jade `(0.22, 0.68, 0.42)` -> teal `(0.12, 0.58, 0.55)` -> deep teal `(0.10, 0.50, 0.62)` at gentle translucent wash.
  - Dark mode: deep forest `(0.08, 0.22, 0.14)` -> pine `(0.06, 0.19, 0.20)` -> teal slate `(0.04, 0.14, 0.20)` -> abyss `(0.04, 0.11, 0.16)` over system background so foreground text stays effortless to read.
- Habit completion indicators compute foreground checkmark/count contrast dynamically using `color.isDark` instead of assuming white text always contrasts against pale yellows or mint greens!
- Accent tint stays harmonious with jade/emerald (`AccentColor`), while respecting user-chosen habit colors.

## Layout & Responsiveness
- **Zero `UIScreen.main` sizing.** Completion controls use intrinsic `HStack` sizing and `.fixedSize()` so multi-per-day steppers never clip or collide on compact phones, Pro Max phones, or iPad Split View.
- **Tab structure:** Three clean, purpose-built tabs:
  1. **Habits** — Daily summary card (today's progress + best active streak), active/archived filter toggle, swipe actions (Edit, Archive/Unarchive, Delete with history-aware confirmation), toolbar Export & Add actions, and an inviting empty state with direct CTA.
  2. **Calendar** — Month calendar honoring user-chosen first day of week (`System`, `Sunday`, `Monday`), "Today" shortcut when browsing prior months, long-press to create a habit starting on a date, and synced daily habit list underneath.
  3. **Settings** — Appearance (`System` / `Light` / `Dark`), First Day of Week (`System` / `Sunday` / `Monday`), Archived Habits browser, Reminders status & re-schedule/Open Settings action, Export Data link, and About section displaying fleet version stamp `YYYY.M.D (YYYYMMDDNN, <commit>)`.
- **Habit Overview & Month Detail:** Yearly 12-month heatmap grid with streak summary cards, tapping any month opens `MonthDetailView` featuring month stats, interactive day grid, **and a Completion Notes section** listing saved notes for that month (chronologically, with empty state when none exist).

## Motion, Haptics & Accessibility
- **Haptics:** Subtle success haptic on completing a habit/reaching target, light tap on increment/decrement (guarded cleanly so tests/non-haptic devices stay unaffected).
- **Motion:** Purposeful spring/ease animations (`symbolEffect(.bounce)`, calendar/year transitions) gated behind `@Environment(\.accessibilityReduceMotion)`.
- **VoiceOver:** Explicit accessibility labels, values, and hints on completion controls, `-`/`+` buttons, calendar day cells, navigation arrows, and weekday toggles. All existing UI test accessibility identifiers preserved.
- **Error & Empty States:** Clear `ContentUnavailableView` empty states with action buttons; graceful recovery screen if SwiftData `ModelContainer` fails to open; plain-text SwiftUI `.alert` messages (no stripped images inside alert bodies).
