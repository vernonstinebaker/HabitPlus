import Foundation

struct HabitCalculator {
    static func getLongestStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let dateUtils = DateUtils.shared
        let sortedCompletions = habit.completion
            .filter { entry in entry.completed }
            .map { entry in dateUtils.startOfDay(for: entry.date) }
            .sorted()
        
        guard !sortedCompletions.isEmpty else { return nil }
        
        var longestStart = sortedCompletions[0]
        var longestEnd = sortedCompletions[0]
        var longestLength = 1
        
        var currentStart = sortedCompletions[0]
        var currentLength = 1
        
        for i in 1..<sortedCompletions.count {
            let currentDate = sortedCompletions[i]
            let previousDate = sortedCompletions[i-1]
            
            if let nextDay = dateUtils.calendar.date(byAdding: .day, value: 1, to: previousDate),
               dateUtils.isDate(currentDate, inSameDayAs: nextDay) {
                currentLength += 1
                if currentLength > longestLength {
                    longestLength = currentLength
                    longestStart = currentStart
                    longestEnd = currentDate
                }
            } else {
                currentStart = currentDate
                currentLength = 1
            }
        }
        
        return (start: longestStart, end: longestEnd, length: longestLength)
    }
    
    static func getCurrentStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let dateUtils = DateUtils.shared
        let today = dateUtils.startOfDay(for: Date())
        let yesterday = dateUtils.calendar.date(byAdding: .day, value: -1, to: today)!
        
        let sortedCompletions = habit.completion
            .filter { entry in entry.completed }
            .map { entry in dateUtils.startOfDay(for: entry.date) }
            .sorted(by: >)
        
        guard !sortedCompletions.isEmpty else { return nil }
        
        let mostRecent = sortedCompletions[0]
        guard dateUtils.isDate(mostRecent, inSameDayAs: today) ||
              dateUtils.isDate(mostRecent, inSameDayAs: yesterday) else {
            return nil
        }
        
        let streakEnd = mostRecent
        var streakStart = mostRecent
        var streakLength = 1
        
        for i in 1..<sortedCompletions.count {
            let currentDate = sortedCompletions[i]
            let previousDate = sortedCompletions[i-1]
            
            if let previousDay = dateUtils.calendar.date(byAdding: .day, value: -1, to: previousDate),
               dateUtils.isDate(currentDate, inSameDayAs: previousDay) {
                streakLength += 1
                streakStart = currentDate
            } else {
                break
            }
        }
        
        return (start: streakStart, end: streakEnd, length: streakLength)
    }
    
    static func getCompletedDaysForMonth(for habit: Habit, year: Int, month: Int) -> [Date] {
        let dateUtils = DateUtils.shared
        let startDate = dateUtils.startOfMonth(for: dateUtils.dateFromComponents(year: year, month: month)!)
        let endDate = dateUtils.endOfMonth(for: startDate)
        
        return habit.completion
            .filter { entry in entry.completed && entry.date >= startDate && entry.date <= endDate }
            .map { entry in entry.date }
    }

    static func getCompletedDaysForYear(for habit: Habit, year: Int) -> [Date] {
        let dateUtils = DateUtils.shared
        let startDate = dateUtils.startOfYear(for: dateUtils.dateFromComponents(year: year, month: 1)!)
        let endDate = dateUtils.endOfYear(for: startDate)
        
        return habit.completion
            .filter { entry in entry.completed && entry.date >= startDate && entry.date <= endDate }
            .map { entry in entry.date }
    }
    
    static func getCompletionPercentage(for habit: Habit, date: Date) -> Double {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        
        let completedCount = habit.completion
            .filter { entry in
                dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
            }
            .count
        
        switch habit.type {
        case .oncePerDay:
            return completedCount == 1 ? 1.0 : 0.0
            
        case .multipleTimesPerDay(let target):
            return min(Double(min(completedCount, target)) / Double(target), 1.0)
        }
    }
    
    static func isCompleted(_ habit: Habit, for date: Date) -> Bool {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        
        let completedCount = habit.completion
            .filter { entry in
                dateUtils.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed
            }
            .count
        
        switch habit.type {
        case .oncePerDay:
            return completedCount == 1
            
        case .multipleTimesPerDay(let target):
            return completedCount == target
        }
    }
}
