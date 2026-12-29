import SwiftData
import SwiftUI

struct HabitCompletionNote: Identifiable, Equatable {
    let id: String
    let date: Date
    let note: String
}

@Observable @MainActor
final class MonthDetailViewModel {
    var selectedYear: Int
    var selectedMonth: Int

    let habit: Habit
    var dateUtils: DateUtils
    private let errorHandler: ErrorHandler

    init(habit: Habit, year: Int, month: Int, errorHandler: ErrorHandler, dateUtils: DateUtils) {
        self.habit = habit
        selectedYear = year
        selectedMonth = month
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
    }

    var canNavigateForward: Bool {
        guard
            let currentDate = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth),
            let nextMonth = dateUtils.calendar.date(byAdding: .month, value: 1, to: currentDate) else
        {
            return false
        }
        return !dateUtils.isFutureMonth(nextMonth)
    }

    func navigateMonth(forward: Bool) {
        if forward, !canNavigateForward { return }
        guard
            let currentDate = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth),
            let newDate = dateUtils.calendar.date(byAdding: .month, value: forward ? 1 : -1, to: currentDate) else
        {
            return
        }

        selectedYear = dateUtils.calendar.component(.year, from: newDate)
        selectedMonth = dateUtils.calendar.component(.month, from: newDate)
    }

    func getCompletedDays() -> [Date] {
        HabitCalculator.getCompletedDaysForMonth(
            for: habit,
            year: selectedYear,
            month: selectedMonth,
            dateUtils: dateUtils
        )
    }

    func notesForMonth() -> [HabitCompletionNote] {
        guard
            let monthStart = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth, day: 1),
            let nextMonthStart = dateUtils.calendar.date(byAdding: .month, value: 1, to: monthStart) else
        {
            return []
        }

        return habit.completion
            .enumerated()
            .compactMap { index, entry -> HabitCompletionNote? in
                guard
                    entry.date >= monthStart, entry.date < nextMonthStart,
                    let trimmed = entry.note?.trimmingCharacters(in: .whitespacesAndNewlines),
                    !trimmed.isEmpty else
                {
                    return nil
                }
                return HabitCompletionNote(
                    id: "\(entry.date.timeIntervalSince1970)_\(index)",
                    date: entry.date,
                    note: trimmed
                )
            }
            .sorted { $0.date < $1.date }
    }

    var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: habit, dateUtils: dateUtils)
    }

    var maxStreak: Int {
        HabitCalculator.getLongestStreak(for: habit, dateUtils: dateUtils)
    }

    func isFutureDay(_ day: Int) -> Bool {
        guard let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth, day: day) else {
            return true
        }
        return dateUtils.isFutureDate(date)
    }

    func toggleCompletion(for day: Int) {
        guard
            let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth, day: day),
            !dateUtils.isFutureDate(date) else
        {
            return
        }

        let startOfDay = dateUtils.startOfDay(for: date)

        switch habit.type {
        case .oncePerDay:
            if habit.completion.contains(where: { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }) {
                habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            } else {
                habit.completion.append(HabitEntry(date: startOfDay))
            }

        case let .multipleTimesPerDay(target):
            let entriesForDay = habit.completion.filter { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            if entriesForDay.count < target {
                habit.completion.append(HabitEntry(date: startOfDay))
            } else {
                habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            }
        }
    }

    func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        dateUtils.dayForWeekAndWeekday(week: week, weekday: weekday, year: selectedYear, month: selectedMonth)
    }

    var monthYearString: String {
        guard let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth) else { return "" }
        return dateUtils.monthYearString(for: date)
    }

    var firstWeekdayOffset: Int {
        guard let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth) else { return 0 }
        return dateUtils.firstWeekdayOffset(for: date)
    }

    var daysInMonth: Int {
        guard let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth) else { return 0 }
        return dateUtils.daysInMonth(for: date)
    }
}
