# HabitPlus — App Store Launch Checklist

## Current State (v0.5.0)

✅ Core habit CRUD (create, read, update, delete)
✅ Once-per-day and multi-per-day habit types
✅ Specific-day scheduling (Mon/Wed/Fri etc.) with proper filtering
✅ Streak calculation (handles non-consecutive days correctly)
✅ Calendar view with day-by-day habit tracking
✅ Yearly overview with monthly grids
✅ Monthly detail view with stats
✅ Notes on completions
✅ Swipe-to-edit and swipe-to-delete
✅ Polished UI with gradient background and glass effects
✅ Error handling framework
✅ Unit tests (22 HabitCalculator + ViewModel tests)
✅ UI tests

---

## P0 — Must-Have for Launch

### Notifications & Reminders
- [ ] Local notification scheduling per habit (e.g., "Remind me at 8am on Mon/Wed/Fri")
- [ ] Configurable reminder time in habit form
- [ ] Notification permissions request flow
- [ ] Handle notification tap → navigate to habit

### Data Safety
- [ ] iCloud sync via SwiftData + CloudKit (prevents data loss on device switch)
- [ ] Data migration strategy for schema changes between versions
- [ ] Graceful handling of sync conflicts

### Onboarding
- [ ] First-launch welcome screen explaining the app
- [ ] Sample habit or guided creation flow for new users
- [ ] Empty state improvements (more engaging than current `ContentUnavailableView`)

### Habit Management
- [ ] Archiving/pausing habits (currently only delete — destructive and loses history)
- [ ] Reordering habits in the list (drag-to-reorder)
- [ ] Confirmation dialog before deleting a habit with history

### Data Integrity
- [ ] Handle edge case: habit with `selectedDays = .none` (no days selected)
- [ ] Validate habit form prevents saving with no days selected when "Specific days" is on
- [ ] Prevent duplicate habit names (or warn the user)

---

## P1 — Expected by Users

### Settings
- [ ] Settings screen (accessible from tab bar or gear icon)
- [ ] Choose first day of week (Sunday vs Monday)
- [ ] Dark mode / light mode toggle (or respect system)
- [ ] Notification preferences (global mute)

### Statistics & Insights
- [ ] Overall stats dashboard (total habits, overall completion rate)
- [ ] Weekly/monthly completion trends (charts)
- [ ] Best day of week analysis
- [ ] Export completion data (CSV or JSON)

### Widgets
- [ ] iOS home screen widget showing today's habits and completion status
- [ ] Lock screen widget (iOS 16+)

### Haptics & Feedback
- [ ] Haptic feedback on habit completion (success vibration)
- [ ] Completion animation/celebration (confetti, sound effect)

---

## P2 — Polish & Quality

### Accessibility
- [ ] Full VoiceOver audit — ensure all interactive elements have labels
- [ ] Dynamic Type support (test with all text sizes)
- [ ] Reduce Motion support (disable animations when enabled)
- [ ] Sufficient color contrast ratios for all text

### Performance
- [ ] Profile with Instruments for memory leaks
- [ ] Test with 50+ habits and 1,000+ entries (pagination or lazy loading)
- [ ] Optimize `HabitCalculator` streak computation for large datasets

### Edge Cases
- [ ] Handle timezone changes (e.g., traveling across time zones)
- [ ] Handle date changes while app is in foreground (midnight rollover)
- [ ] Test on iPad (layout adaptation)

### Code Quality
- [ ] Remove `#0000FF` color fallback warnings (seen in test logs)
- [ ] Audit all `fatalError` calls — replace with user-facing error handling
- [ ] Add more test coverage for `CalendarViewModel.filteredHabits` with `selectedDays`

---

## P3 — App Store Submission

### Required by Apple
- [ ] App icon (all required sizes) — ✅ already have `AppIcon.appiconset`
- [ ] Launch screen / splash screen
- [ ] Privacy policy URL (even if no data collected — required)
- [ ] App Store description and keywords
- [ ] Screenshots for all required device sizes (6.7", 6.1", and optionally iPad)
- [ ] App category selection (Health & Fitness)
- [ ] Age rating questionnaire

### Recommended
- [ ] App Store preview video (15-30 second demo)
- [ ] Localization (at minimum: English, possibly Spanish/Chinese for wider reach)
- [ ] "What's New" release notes for v1.0
- [ ] Support URL / contact email
- [ ] TestFlight beta with external testers before submission

### Compliance
- [ ] Review Apple's [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) for any violations
- [ ] Ensure no private API usage
- [ ] Test on physical device (not just simulator)
- [ ] Verify minimum iOS deployment target is appropriate

---

## Suggested Milestone Plan

| Version | Focus | Key Items |
|---------|-------|-----------|
| v0.6.0 | Notifications | Reminders, permission flow, notification tap handling |
| v0.7.0 | Data Safety | iCloud sync, migration strategy, archive habits |
| v0.8.0 | User Experience | Onboarding, settings, haptics, delete confirmation |
| v0.9.0 | Polish | Accessibility audit, performance, edge cases, widgets |
| v1.0.0 | Launch | App Store assets, TestFlight beta, submission |
