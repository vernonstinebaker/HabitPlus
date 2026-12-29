import Foundation
import SwiftData
import SwiftUI

/// Seeds synthetic golden fixture data strictly when launched with `--demo-data` (in-memory store).
@MainActor
enum DemoDataSeeder {
    private struct PatternSpec {
        let daysBack: Int
        let streakDays: Int
        let today: Date
        let calendar: Calendar
        let notesByOffset: [Int: String]
    }

    private struct MultiSpec {
        let daysBack: Int
        let todayCount: Int
        let target: Int
        let today: Date
        let calendar: Calendar
    }

    static func seedIfNeeded(in context: ModelContext, now: Date = Date()) {
        let existing = (try? context.fetchCount(FetchDescriptor<Habit>())) ?? 0
        guard existing == 0 else { return }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -180, to: today) ?? today

        let habits = [
            makeMobilityHabit(today: today, start: start, calendar: calendar),
            makeWaterHabit(today: today, start: start, calendar: calendar),
            makeReadingHabit(today: today, start: start, calendar: calendar),
            makeStrengthHabit(today: today, start: start, calendar: calendar),
            makeJournalHabit(today: today, start: start, calendar: calendar),
            makeArchivedGuitarHabit(today: today, start: start, calendar: calendar)
        ]

        for habit in habits {
            context.insert(habit)
        }
        try? context.save()
    }

    private static func makeMobilityHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Morning Mobility",
            desc: "10 minutes of joint circles and stretching",
            color: Color(hex: "#2E9E5B"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: .all,
            reminderTime: calendar.date(bySettingHour: 7, minute: 30, second: 0, of: today),
            creationDate: start
        )
        seedHistoricalPattern(
            for: habit,
            spec: PatternSpec(
                daysBack: 120,
                streakDays: 18,
                today: today,
                calendar: calendar,
                notesByOffset: [
                    0: "Hips and shoulders felt much looser after waking up.",
                    2: "Quick living-room flow before coffee.",
                    5: "Focused on ankle dorsiflexion and thoracic twists.",
                    9: "Ten easy minutes outside on the patio.",
                    14: "First week back on a steady morning rhythm."
                ]
            )
        )
        return habit
    }

    private static func makeWaterHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Drink Water",
            desc: "Four tall glasses spaced across the day",
            color: Color(hex: "#1E88E5"),
            type: .multipleTimesPerDay(count: 4),
            targetPerDay: 4,
            allowsNote: false,
            selectedDays: .all,
            reminderTime: calendar.date(bySettingHour: 10, minute: 0, second: 0, of: today),
            creationDate: start
        )
        seedMultiPattern(
            for: habit,
            spec: MultiSpec(daysBack: 90, todayCount: 3, target: 4, today: today, calendar: calendar)
        )
        return habit
    }

    private static func makeReadingHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Read 25 Pages",
            desc: "Non-fiction or novel before bed",
            color: Color(hex: "#0D8A72"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: .weekdays,
            reminderTime: calendar.date(bySettingHour: 21, minute: 15, second: 0, of: today),
            creationDate: start
        )
        seedHistoricalPattern(
            for: habit,
            spec: PatternSpec(
                daysBack: 100,
                streakDays: 6,
                today: today,
                calendar: calendar,
                notesByOffset: [
                    1: "Finished chapter 6 and jotted down two quotes.",
                    4: "Great pacing — almost halfway through the book."
                ]
            )
        )
        return habit
    }

    private static func makeStrengthHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Strength Training",
            desc: "Full-body kettlebell and bodyweight session",
            color: Color(hex: "#E67E22"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: [.monday, .wednesday, .friday],
            reminderTime: calendar.date(bySettingHour: 17, minute: 30, second: 0, of: today),
            creationDate: start
        )
        seedHistoricalPattern(
            for: habit,
            spec: PatternSpec(
                daysBack: 110,
                streakDays: 4,
                today: today,
                calendar: calendar,
                notesByOffset: [
                    0: "3x10 goblet squats, felt strong on the final set.",
                    3: "Swapped barbell rows for single-arm presses."
                ]
            )
        )
        return habit
    }

    private static func makeJournalHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Evening Journal",
            desc: "Three short lines on what went well",
            color: Color(hex: "#5C6BC0"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: .all,
            reminderTime: calendar.date(bySettingHour: 21, minute: 45, second: 0, of: today),
            creationDate: start
        )
        seedHistoricalPattern(
            for: habit,
            spec: PatternSpec(
                daysBack: 80,
                streakDays: 9,
                today: today,
                calendar: calendar,
                notesByOffset: [
                    1: "Quiet walk after dinner cleared my head.",
                    6: "Wrapped up a long project week on time."
                ]
            )
        )
        return habit
    }

    private static func makeArchivedGuitarHabit(today: Date, start: Date, calendar: Calendar) -> Habit {
        let habit = Habit(
            name: "Guitar Practice",
            desc: "Paused while travelling — pick back up next month",
            color: Color(hex: "#C08A2E"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: [.tuesday, .thursday, .saturday],
            isArchived: true,
            creationDate: start
        )
        seedHistoricalPattern(
            for: habit,
            spec: PatternSpec(
                daysBack: 90,
                streakDays: 0,
                today: calendar.date(byAdding: .day, value: -14, to: today) ?? today,
                calendar: calendar,
                notesByOffset: [1: "Practiced barre chord transitions at 80 bpm."]
            )
        )
        return habit
    }
}

extension DemoDataSeeder {
    private static func seedHistoricalPattern(for habit: Habit, spec: PatternSpec) {
        for offset in 0 ... spec.daysBack {
            guard
                let date = spec.calendar.date(byAdding: .day, value: -offset, to: spec.today),
                habit.selectedDays.contains(date) else
            {
                continue
            }
            let inActiveStreak = offset < spec.streakDays
            let seededHit = ((offset * 7 + habit.name.count) % 5) != 0 && offset > spec.streakDays + 1
            guard inActiveStreak || seededHit else { continue }
            habit.addCompletion(date: date, note: spec.notesByOffset[offset])
        }
    }

    private static func seedMultiPattern(for habit: Habit, spec: MultiSpec) {
        for offset in 0 ... spec.daysBack {
            guard let date = spec.calendar.date(byAdding: .day, value: -offset, to: spec.today) else { continue }
            let count: Int
            if offset == 0 {
                count = spec.todayCount
            } else if offset <= 6 {
                count = spec.target
            } else {
                let mod = (offset * 3) % 7
                count = mod == 0 ? max(1, spec.target - 2) : (mod == 1 ? max(1, spec.target - 1) : spec.target)
            }
            for _ in 0 ..< count {
                habit.addCompletion(date: date)
            }
        }
    }
}
