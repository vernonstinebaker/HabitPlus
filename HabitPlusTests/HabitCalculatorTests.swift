import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("Habit Calculator Tests")
@MainActor
struct HabitCalculatorTests {
    @Test("Current streak counts today and yesterday")
    func currentStreakTodayAndYesterday() throws {
        let habit = makeHabit()
        let today = Date()
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: today))

        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)

        #expect(HabitCalculator.getCurrentStreak(for: habit) == 2)
    }

    @Test("Current streak counts only today or only yesterday")
    func currentStreakSingleRecentDay() throws {
        let habitToday = makeHabit()
        habitToday.addCompletion(date: Date())
        #expect(HabitCalculator.getCurrentStreak(for: habitToday) == 1)

        let habitYesterday = makeHabit()
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: Date()))
        habitYesterday.addCompletion(date: yesterday)
        #expect(HabitCalculator.getCurrentStreak(for: habitYesterday) == 1)
    }

    @Test("Current streak resets on gap and returns 0 when empty")
    func currentStreakGapAndEmpty() throws {
        let empty = makeHabit()
        #expect(HabitCalculator.getCurrentStreak(for: empty) == 0)

        let habit = makeHabit()
        let today = Date()
        let twoDaysAgo = try #require(Calendar.current.date(byAdding: .day, value: -2, to: today))
        habit.addCompletion(date: twoDaysAgo)
        habit.addCompletion(date: today)
        #expect(HabitCalculator.getCurrentStreak(for: habit) == 1)
    }

    @Test("Multi-completion streak counts only fully completed days")
    func currentStreakMultiCompletion() throws {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: today))

        for _ in 0 ..< 3 {
            habit.addCompletion(date: yesterday)
        }
        for _ in 0 ..< 2 {
            habit.addCompletion(date: today)
        }
        #expect(HabitCalculator.getCurrentStreak(for: habit) == 1)

        habit.addCompletion(date: today)
        #expect(HabitCalculator.getCurrentStreak(for: habit) == 2)
    }

    @Test("Longest streak picks longest block and skips partial multi-completion days")
    func longestStreakBlocksAndPartials() throws {
        let empty = makeHabit()
        #expect(HabitCalculator.getLongestStreak(for: empty) == 0)

        let habit = makeHabit(type: .multipleTimesPerDay(count: 3))
        var date = Date()

        for _ in 0 ..< 5 {
            for _ in 0 ..< 3 { habit.addCompletion(date: date) }
            date = try #require(Calendar.current.date(byAdding: .day, value: -1, to: date))
        }
        habit.addCompletion(date: date) // partial breaks streak
        date = try #require(Calendar.current.date(byAdding: .day, value: -1, to: date))
        for _ in 0 ..< 3 {
            for _ in 0 ..< 3 { habit.addCompletion(date: date) }
            date = try #require(Calendar.current.date(byAdding: .day, value: -1, to: date))
        }

        #expect(HabitCalculator.getLongestStreak(for: habit) == 5)
    }

    @Test("Completed days for month handles once-per-day and multi-per-day")
    func completedDaysForMonth() throws {
        let once = makeHabit()
        for day in 1 ... 5 {
            try once.addCompletion(date: dateFrom(year: 2025, month: 1, day: day))
        }
        try once.addCompletion(date: dateFrom(year: 2025, month: 2, day: 1))
        #expect(HabitCalculator.getCompletedDaysForMonth(for: once, year: 2025, month: 1).count == 5)

        let multi = makeHabit(type: .multipleTimesPerDay(count: 3))
        let day1 = try dateFrom(year: 2025, month: 1, day: 1)
        let day2 = try dateFrom(year: 2025, month: 1, day: 2)
        let day3 = try dateFrom(year: 2025, month: 1, day: 3)
        for _ in 0 ..< 3 { multi.addCompletion(date: day1) }
        for _ in 0 ..< 2 { multi.addCompletion(date: day2) }
        for _ in 0 ..< 3 { multi.addCompletion(date: day3) }
        #expect(HabitCalculator.getCompletedDaysForMonth(for: multi, year: 2025, month: 1).count == 2)
    }

    @Test("isCompleted treats over-target multi-per-day entries as complete")
    func isCompletedOverTarget() throws {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 2))
        let day = try dateFrom(year: 2025, month: 3, day: 10)
        // Simulate imported or edited data with 3 entries when target is 2
        habit.completion = [
            HabitEntry(date: day),
            HabitEntry(date: day),
            HabitEntry(date: day)
        ]

        #expect(HabitCalculator.isCompleted(habit, for: day))
    }

    @Test("Completed days for month includes non-midnight entries on the last day of the month")
    func completedDaysForMonthIncludesLastDayTimestamp() throws {
        let habit = makeHabit()
        let lateLastDay = try #require(
            Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 31, hour: 23, minute: 30))
        )
        habit.completion = [HabitEntry(date: lateLastDay)]

        let completed = HabitCalculator.getCompletedDaysForMonth(for: habit, year: 2025, month: 1)
        #expect(completed.count == 1)
    }

    @Test("Completed days for year deduplicates, honors multi-per-day target, and includes Dec 31 timestamp")
    func completedDaysForYearAccuracy() throws {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 2))
        let jan1 = try dateFrom(year: 2025, month: 1, day: 1)
        let jan2 = try dateFrom(year: 2025, month: 1, day: 2)
        let dec31Morning = try #require(
            Calendar.current.date(from: DateComponents(year: 2025, month: 12, day: 31, hour: 8, minute: 15))
        )
        let dec31Night = try #require(
            Calendar.current.date(from: DateComponents(year: 2025, month: 12, day: 31, hour: 23, minute: 45))
        )
        habit.completion = [
            HabitEntry(date: jan1),
            HabitEntry(date: jan1),
            HabitEntry(date: jan2), // partial (1/2) — must NOT count
            HabitEntry(date: dec31Morning),
            HabitEntry(date: dec31Night)
        ]

        let completed = HabitCalculator.getCompletedDaysForYear(for: habit, year: 2025)
        #expect(completed.count == 2)
    }

    @Test("Non-consecutive scheduled days preserve streak and missed scheduled day breaks it")
    func nonConsecutiveScheduledDays() throws {
        let monWedFri: DaySelection = [.monday, .wednesday, .friday]
        let habit = makeHabit(selectedDays: monWedFri)
        let mon = try dateFrom(year: 2025, month: 1, day: 6)
        let wed = try dateFrom(year: 2025, month: 1, day: 8)
        let fri = try dateFrom(year: 2025, month: 1, day: 10)

        habit.addCompletion(date: mon)
        habit.addCompletion(date: wed)
        habit.addCompletion(date: fri)
        #expect(HabitCalculator.getLongestStreak(for: habit) == 3)

        let broken = makeHabit(selectedDays: monWedFri)
        broken.addCompletion(date: mon)
        broken.addCompletion(date: fri)
        #expect(HabitCalculator.getLongestStreak(for: broken) == 1)
    }

    @Test("DaySelection defaults, presets, toggle, and weekday checks")
    func daySelectionBehavior() throws {
        let habit = makeHabit()
        #expect(habit.selectedDays == .all)
        #expect(habit.selectedDaysRaw == 127)
        #expect(DaySelection.all.count == 7)
        #expect(DaySelection.weekdays.count == 5)
        #expect(DaySelection.weekends.count == 2)
        #expect(DaySelection.none.isEmpty)

        var days: DaySelection = .weekdays
        days.toggle(.saturday)
        #expect(days.contains(.saturday))
        #expect(days.count == 6)
        days.toggle(.saturday)
        #expect(!days.contains(.saturday))

        let monday = try dateFrom(year: 2025, month: 1, day: 6)
        let sunday = try dateFrom(year: 2025, month: 1, day: 5)
        #expect(DaySelection.weekdays.contains(monday))
        #expect(!DaySelection.weekdays.contains(sunday))

        #expect(habit.isScheduledForToday)
        #expect(!makeHabit(selectedDays: .none).isScheduledForToday)
    }

    private func makeHabit(
        name: String = "Test Habit",
        type: HabitType = .oncePerDay,
        selectedDays: DaySelection = .all
    ) -> Habit {
        Habit(
            name: name,
            desc: "Test Description",
            color: .blue,
            type: type,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: selectedDays
        )
    }

    private func dateFrom(year: Int, month: Int, day: Int) throws -> Date {
        try #require(Calendar.current.date(from: DateComponents(year: year, month: month, day: day)))
    }
}
