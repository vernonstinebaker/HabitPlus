// Imports remain the same
import Foundation

struct HabitCalculator {
    // Get longest streak considering only consecutive days
    static func getLongestStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let calendar = Calendar.current
        let sortedHistory = habit.history
            .filter { $0.completed }
            .map { calendar.startOfDay(for: $0.date) }
            .sorted()
        
        guard !sortedHistory.isEmpty else { return nil }
        
        var longestStart = sortedHistory[0]
        var longestEnd = sortedHistory[0]
        var longestLength = 1
        
        var currentStart = sortedHistory[0]
        var currentLength = 1
        
        // Iterate through sorted dates to find consecutive sequences
        for i in 1..<sortedHistory.count {
            let currentDate = sortedHistory[i]
            let previousDate = sortedHistory[i-1]
            
            // Check if dates are consecutive
            if let nextDay = calendar.date(byAdding: .day, value: 1, to: previousDate),
               calendar.isDate(currentDate, inSameDayAs: nextDay) {
                // Part of current streak
                currentLength += 1
                
                // Update longest if current is longer
                if currentLength > longestLength {
                    longestLength = currentLength
                    longestStart = currentStart
                    longestEnd = currentDate
                }
            } else {
                // Start new streak
                currentStart = currentDate
                currentLength = 1
            }
        }
        
        return (start: longestStart, end: longestEnd, length: longestLength)
    }
    
    // Get current streak considering only consecutive days
    static func getCurrentStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let sortedHistory = habit.history
            .filter { $0.completed }
            .map { calendar.startOfDay(for: $0.date) }
            .sorted(by: >)
        
        guard !sortedHistory.isEmpty else { return nil }
        
        // Check if streak is current (today or yesterday)
        let mostRecent = sortedHistory[0]
        guard calendar.isDate(mostRecent, inSameDayAs: today) ||
              calendar.isDate(mostRecent, inSameDayAs: yesterday) else {
            return nil
        }
        
        let streakEnd = mostRecent
        var streakStart = mostRecent
        var streakLength = 1
        
        // Find consecutive days working backwards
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
    
    // Calendar methods remain the same
    static func getCompletedDaysForMonth(for habit: Habit, year: Int, month: Int) -> [Date] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
        let endDate = calendar.date(byAdding: .month, value: 1, to: startDate)!
        
        return habit.history
            .filter { $0.completed && $0.date >= startDate && $0.date < endDate }
            .map { $0.date }
    }
    
    static func getCompletedDaysForYear(for habit: Habit, year: Int) -> [Date] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
        let endDate = calendar.date(byAdding: .year, value: 1, to: startDate)!
        
        return habit.history
            .filter { $0.completed && $0.date >= startDate && $0.date < endDate }
            .map { $0.date }
    }
}
