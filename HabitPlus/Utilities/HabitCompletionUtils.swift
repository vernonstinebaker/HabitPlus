import Foundation

struct HabitCompletionUtils {
    static func toggleCompletion(for habit: Habit, on date: Date) {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        
        if habit.completion.contains(where: { entry in
            dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
        }) {
            habit.completion.removeAll { entry in
                dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
            }
        } else {
            let newEntry = HabitEntry(date: startOfDay, completed: true)
            habit.completion.append(newEntry)
        }
    }

    static func incrementCompletion(for habit: Habit, on date: Date) {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        
        if case let .multipleTimesPerDay(target) = habit.type {
            let completedCount = habit.completion.filter { entry in
                dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
            }.count
            
            if completedCount < target {
                let newEntry = HabitEntry(date: startOfDay, completed: true)
                habit.completion.append(newEntry)
            }
        }
    }

    static func decrementCompletion(for habit: Habit, on date: Date) {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        
        if case .multipleTimesPerDay = habit.type {
            if let lastCompletedIndex = habit.completion.lastIndex(where: { entry in
                dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
            }) {
                habit.completion.remove(at: lastCompletedIndex)
            }
        }
    }
    
    static func getMaxSequence(from dates: [Date], dateUtils: DateUtils) -> Int {
        let sortedDates = dates.sorted()
        var maxSequence = 0
        var currentSequence = 0
        var lastDate: Date?
        
        for date in sortedDates {
            if let last = lastDate,
               dateUtils.calendar.isDate(date, equalTo: dateUtils.calendar.date(byAdding: .day, value: 1, to: last)!, toGranularity: .day) {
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
