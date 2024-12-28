import Foundation

struct HabitCalculator {
    static func getLongestStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let sortedHistory = habit.history.sorted { $0.date < $1.date }
        var longestStreakStart: Date?
        var longestStreakEnd: Date?
        var currentStreakStart: Date?
        var currentStreakEnd: Date?
        var currentStreakLength = 0
        var maxStreakLength = 0
        
        for entry in sortedHistory {
            if entry.completed {
                if currentStreakStart == nil {
                    currentStreakStart = entry.date
                }
                currentStreakEnd = entry.date
                currentStreakLength += 1
            } else {
                if currentStreakLength > maxStreakLength {
                    maxStreakLength = currentStreakLength
                    longestStreakStart = currentStreakStart
                    longestStreakEnd = currentStreakEnd
                }
                currentStreakStart = nil
                currentStreakEnd = nil
                currentStreakLength = 0
            }
        }
        
        // Check the last streak
        if currentStreakLength > maxStreakLength {
            maxStreakLength = currentStreakLength
            longestStreakStart = currentStreakStart
            longestStreakEnd = currentStreakEnd
        }
        
        guard let start = longestStreakStart, let end = longestStreakEnd else {
            return nil
        }
        
        return (start: start, end: end, length: maxStreakLength)
    }
    
    static func getCurrentStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)? {
        let sortedHistory = habit.history.sorted { $0.date > $1.date }
        var currentStreakStart: Date?
        var currentStreakEnd: Date?
        var currentStreakLength = 0
        
        // Check if today's habit is completed
        let today = Calendar.current.startOfDay(for: Date())
        if let todayEntry = sortedHistory.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) }), todayEntry.completed {
            currentStreakStart = today
            currentStreakEnd = today
            currentStreakLength = 1
        } else {
            // Start from yesterday
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
            currentStreakStart = yesterday
            currentStreakEnd = yesterday
            currentStreakLength = 0
        }
        
        // Traverse backward to find the streak
        for entry in sortedHistory {
            let entryDate = Calendar.current.startOfDay(for: entry.date)
            if entryDate < currentStreakStart! && entry.completed {
                currentStreakStart = entryDate
                currentStreakLength += 1
            } else if entryDate < currentStreakStart! && !entry.completed {
                break
            }
        }
        
        guard currentStreakLength > 0 else {
            return nil
        }
        
        return (start: currentStreakStart!, end: currentStreakEnd!, length: currentStreakLength)
    }
    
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