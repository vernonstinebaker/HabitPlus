import Foundation

enum HabitCompletionUtils {
    static func toggleCompletion(for habit: Habit, on date: Date, dateUtils: DateUtils = .shared) {
        let startOfDay = dateUtils.startOfDay(for: date)

        if habit.completion.contains(where: { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }) {
            habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
        } else {
            habit.completion.append(HabitEntry(date: startOfDay))
        }
    }

    static func incrementCompletion(for habit: Habit, on date: Date, dateUtils: DateUtils = .shared) {
        let startOfDay = dateUtils.startOfDay(for: date)

        if case let .multipleTimesPerDay(target) = habit.type {
            let completedCount = habit.completion.count {
                dateUtils.isDate($0.date, inSameDayAs: startOfDay)
            }
            if completedCount < target {
                habit.completion.append(HabitEntry(date: startOfDay))
            }
        }
    }

    static func decrementCompletion(for habit: Habit, on date: Date, dateUtils: DateUtils = .shared) {
        let startOfDay = dateUtils.startOfDay(for: date)

        if
            case .multipleTimesPerDay = habit.type,
            let lastCompletedIndex = habit.completion.lastIndex(where: {
                dateUtils.isDate($0.date, inSameDayAs: startOfDay)
            })
        {
            habit.completion.remove(at: lastCompletedIndex)
        }
    }

    static func getMaxSequence(from dates: [Date], dateUtils: DateUtils) -> Int {
        let sortedDates = dates.sorted()
        var maxSequence = 0
        var currentSequence = 0
        var lastDate: Date?

        for date in sortedDates {
            if
                let last = lastDate,
                let nextDay = dateUtils.calendar.date(byAdding: .day, value: 1, to: last),
                dateUtils.calendar.isDate(date, equalTo: nextDay, toGranularity: .day)
            {
                currentSequence += 1
            } else {
                currentSequence = 1
            }
            maxSequence = max(maxSequence, currentSequence)
            lastDate = date
        }

        return maxSequence
    }
}
