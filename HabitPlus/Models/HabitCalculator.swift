import Foundation

enum HabitCalculator {
    static func getLongestStreak(for habit: Habit, dateUtils: DateUtils = .shared) -> Int {
        let sortedCompletions = Array(Set(completedDayDates(for: habit, dateUtils: dateUtils))).sorted()
        guard !sortedCompletions.isEmpty else { return 0 }

        var longestLength = 0
        var currentLength = 0
        var previousDate: Date?

        for currentDate in sortedCompletions {
            if
                let prev = previousDate,
                isConsecutiveScheduledDay(
                    from: prev,
                    to: currentDate,
                    selectedDays: habit.selectedDays,
                    dateUtils: dateUtils
                )
            {
                currentLength += 1
            } else {
                currentLength = 1
            }

            if currentLength > longestLength {
                longestLength = currentLength
            }
            previousDate = currentDate
        }

        return longestLength
    }

    static func getCurrentStreak(
        for habit: Habit,
        asOf referenceDate: Date = Date(),
        dateUtils: DateUtils = .shared
    ) -> Int {
        guard habit.selectedDays != .none else { return 0 }

        let today = dateUtils.startOfDay(for: referenceDate)

        if habit.selectedDays.contains(today), !isCompleted(habit, for: today, dateUtils: dateUtils) {
            if
                let yesterday = dateUtils.calendar.date(byAdding: .day, value: -1, to: today),
                habit.selectedDays.contains(yesterday),
                !isCompleted(habit, for: yesterday, dateUtils: dateUtils)
            {
                return 0
            }
        }

        let sortedCompletions = Array(Set(completedDayDates(for: habit, dateUtils: dateUtils))).sorted(by: >)
        guard let mostRecent = sortedCompletions.first else { return 0 }

        let mostRecentOrBefore = mostRecent <= today
        let isRecent = isRecentScheduledDay(
            mostRecent,
            today: today,
            selectedDays: habit.selectedDays,
            dateUtils: dateUtils
        )
        guard mostRecentOrBefore, isRecent else { return 0 }

        var currentStreak = 1
        var previousDate = mostRecent

        for currentDate in sortedCompletions.dropFirst() {
            if isConsecutiveScheduledDay(
                from: currentDate,
                to: previousDate,
                selectedDays: habit.selectedDays,
                dateUtils: dateUtils
            ) {
                currentStreak += 1
                previousDate = currentDate
            } else {
                break
            }
        }

        return currentStreak
    }

    static func getCompletedDaysForMonth(
        for habit: Habit,
        year: Int,
        month: Int,
        dateUtils: DateUtils = .shared
    ) -> [Date] {
        guard
            let monthStart = dateUtils.dateFromComponents(year: year, month: month, day: 1),
            let nextMonthStart = dateUtils.calendar.date(byAdding: .month, value: 1, to: monthStart) else
        {
            return []
        }

        let completionsInMonth = habit.completion.filter {
            $0.date >= monthStart && $0.date < nextMonthStart
        }
        return qualifiedCompletedDays(from: completionsInMonth, type: habit.type, dateUtils: dateUtils)
    }

    static func getCompletedDaysForYear(
        for habit: Habit,
        year: Int,
        dateUtils: DateUtils = .shared
    ) -> [Date] {
        guard
            let yearStart = dateUtils.dateFromComponents(year: year, month: 1, day: 1),
            let nextYearStart = dateUtils.calendar.date(byAdding: .year, value: 1, to: yearStart) else
        {
            return []
        }

        let completionsInYear = habit.completion.filter {
            $0.date >= yearStart && $0.date < nextYearStart
        }
        return qualifiedCompletedDays(from: completionsInYear, type: habit.type, dateUtils: dateUtils)
    }

    static func getCompletionPercentage(
        for habit: Habit,
        date: Date,
        dateUtils: DateUtils = .shared
    ) -> Double {
        let startOfDay = dateUtils.startOfDay(for: date)
        let completedCount = habit.completion.count {
            dateUtils.isDate($0.date, inSameDayAs: startOfDay)
        }

        switch habit.type {
        case .oncePerDay:
            return completedCount >= 1 ? 1.0 : 0.0
        case let .multipleTimesPerDay(target):
            guard target > 0 else { return 0.0 }
            return min(Double(min(completedCount, target)) / Double(target), 1.0)
        }
    }

    static func isCompleted(_ habit: Habit, for date: Date, dateUtils: DateUtils = .shared) -> Bool {
        let startOfDay = dateUtils.startOfDay(for: date)
        let completedCount = habit.completion.count {
            dateUtils.isDate($0.date, inSameDayAs: startOfDay)
        }

        switch habit.type {
        case .oncePerDay:
            return completedCount >= 1
        case let .multipleTimesPerDay(target):
            return target > 0 && completedCount >= target
        }
    }

    /// Check if a habit is scheduled for a specific date
    static func isScheduled(for habit: Habit, on date: Date) -> Bool {
        habit.selectedDays.contains(date)
    }

    /// Get next scheduled date after the given date
    static func getNextScheduledDate(
        for habit: Habit,
        after date: Date,
        dateUtils: DateUtils = .shared
    ) -> Date? {
        var checkDate = dateUtils.startOfDay(for: date)

        for _ in 0 ..< 365 {
            guard let nextDate = dateUtils.calendar.date(byAdding: .day, value: 1, to: checkDate) else {
                break
            }
            if habit.selectedDays.contains(nextDate) {
                return nextDate
            }
            checkDate = nextDate
        }

        return nil
    }
}

// MARK: - Private Helpers

extension HabitCalculator {
    private static func completedDayDates(for habit: Habit, dateUtils: DateUtils) -> [Date] {
        qualifiedCompletedDays(from: habit.completion, type: habit.type, dateUtils: dateUtils)
    }

    private static func qualifiedCompletedDays(
        from entries: [HabitEntry],
        type: HabitType,
        dateUtils: DateUtils
    ) -> [Date] {
        let grouped = Dictionary(grouping: entries) { dateUtils.startOfDay(for: $0.date) }
        switch type {
        case .oncePerDay:
            return grouped.keys.sorted()
        case let .multipleTimesPerDay(target):
            guard target > 0 else { return [] }
            return grouped.filter { $1.count >= target }.map(\.key).sorted()
        }
    }

    /// Check if two dates are consecutive scheduled days (non-scheduled days don't break streak).
    private static func isConsecutiveScheduledDay(
        from earlierDate: Date,
        to laterDate: Date,
        selectedDays: DaySelection,
        dateUtils: DateUtils
    ) -> Bool {
        var currentDate = earlierDate

        while currentDate < laterDate {
            guard let nextDate = dateUtils.calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                return false
            }
            if dateUtils.isDate(nextDate, inSameDayAs: laterDate) {
                return true
            }
            if !selectedDays.contains(nextDate) {
                currentDate = nextDate
                continue
            }
            return false
        }

        return false
    }

    /// Check if a date is today or the most recent scheduled day before today.
    private static func isRecentScheduledDay(
        _ date: Date,
        today: Date,
        selectedDays: DaySelection,
        dateUtils: DateUtils
    ) -> Bool {
        if dateUtils.isDate(date, inSameDayAs: today) {
            return true
        }

        var checkDate = today
        for _ in 0 ..< 7 {
            guard let previousDate = dateUtils.calendar.date(byAdding: .day, value: -1, to: checkDate) else {
                break
            }
            if dateUtils.isDate(date, inSameDayAs: previousDate) {
                return true
            }
            if selectedDays.contains(previousDate) {
                return false
            }
            checkDate = previousDate
        }

        return false
    }
}
