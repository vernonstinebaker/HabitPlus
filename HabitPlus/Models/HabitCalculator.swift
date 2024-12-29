import Foundation

struct HabitCalculator {
    static func getLongestStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let calendar = Calendar.current
        let sortedHistory = habit.history
            .filter { entry in entry.completed }
            .map { entry in calendar.startOfDay(for: entry.date) }
            .sorted()
        
        guard !sortedHistory.isEmpty else { return nil }
        
        var longestStart = sortedHistory[0]
        var longestEnd = sortedHistory[0]
        var longestLength = 1
        
        var currentStart = sortedHistory[0]
        var currentLength = 1
        
        for i in 1..<sortedHistory.count {
            let currentDate = sortedHistory[i]
            let previousDate = sortedHistory[i-1]
            
            if let nextDay = calendar.date(byAdding: .day, value: 1, to: previousDate),
               calendar.isDate(currentDate, inSameDayAs: nextDay) {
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
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let sortedHistory = habit.history
            .filter { entry in entry.completed }
            .map { entry in calendar.startOfDay(for: entry.date) }
            .sorted(by: >)
        
        guard !sortedHistory.isEmpty else { return nil }
        
        let mostRecent = sortedHistory[0]
        guard calendar.isDate(mostRecent, inSameDayAs: today) ||
              calendar.isDate(mostRecent, inSameDayAs: yesterday) else {
            return nil
        }
        
        let streakEnd = mostRecent
        var streakStart = mostRecent
        var streakLength = 1
        
        for i in 1..<sortedHistory.count {
            let currentDate = sortedHistory[i]
            let previousDate = sortedHistory[i-1]
            
            if let previousDay = calendar.date(byAdding: .day, value: -1, to: previousDate),
               calendar.isDate(currentDate, inSameDayAs: previousDay) {
                streakLength += 1
                streakStart = currentDate
            } else {
                break
            }
        }
        
        return (start: streakStart, end: streakEnd, length: streakLength)
    }
    
    static func getCompletedDaysForMonth(for habit: Habit, year: Int, month: Int) -> [Date] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
        let endDate = calendar.date(byAdding: .month, value: 1, to: startDate)!
        
        return habit.history
            .filter { entry in entry.completed && entry.date >= startDate && entry.date < endDate }
            .map { entry in entry.date }
    }
    
    static func getCompletedDaysForYear(for habit: Habit, year: Int) -> [Date] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
        let endDate = calendar.date(byAdding: .year, value: 1, to: startDate)!
        
        return habit.history
            .filter { entry in entry.completed && entry.date >= startDate && entry.date < endDate }
            .map { entry in entry.date }
    }
    
    static func getCompletionPercentage(for habit: Habit, date: Date) -> Double {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if case let .multipleTimesPerDay(target) = habit.type {
            let completions = habit.history
                .filter { entry in calendar.isDate(entry.date, inSameDayAs: startOfDay) }
            
            let totalCompletions = completions.reduce(0) { sum, entry in
                entry.completed ? sum + 1 : sum
            }
            
            return min(Double(totalCompletions) / Double(target), 1.0)
        } else {
            let isCompleted = habit.history
                .contains { entry in calendar.isDate(entry.date, inSameDayAs: startOfDay) && entry.completed }
            return isCompleted ? 1.0 : 0.0
        }
    }
}
