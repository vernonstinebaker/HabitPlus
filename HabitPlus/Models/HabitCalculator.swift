import Foundation

struct HabitCalculator {
    static func getLongestStreak(for habit: Habit) -> Int {
        let dateUtils = DateUtils.shared
        
        let completedDays: [Date]
        switch habit.type {
        case .oncePerDay:
            completedDays = habit.completion
                .filter { $0.completed }
                .map { dateUtils.startOfDay(for: $0.date) }
        case .multipleTimesPerDay(let target):
            let groupedByDay = Dictionary(grouping: habit.completion.filter { $0.completed }) {
                dateUtils.startOfDay(for: $0.date)
            }
            completedDays = groupedByDay.filter { $1.count >= target }.map { $0.key }
        }
        
        let sortedCompletions = Array(Set(completedDays)).sorted()
        
        guard !sortedCompletions.isEmpty else { return 0 }
        
        var longestLength = 0
        var currentLength = 0
        
        for i in 0..<sortedCompletions.count {
            if i == 0 {
                currentLength = 1
            } else {
                let currentDate = sortedCompletions[i]
                let previousDate = sortedCompletions[i-1]
                
                if let nextDay = dateUtils.calendar.date(byAdding: .day, value: 1, to: previousDate),
                   dateUtils.isDate(currentDate, inSameDayAs: nextDay) {
                    currentLength += 1
                } else {
                    currentLength = 1
                }
            }
            
            if currentLength > longestLength {
                longestLength = currentLength
            }
        }
        
        return longestLength
    }
    
    static func getCurrentStreak(for habit: Habit) -> Int {
        let dateUtils = DateUtils.shared
        let today = dateUtils.startOfDay(for: Date())
        let yesterday = dateUtils.calendar.date(byAdding: .day, value: -1, to: today)!
        
        let completedDays: [Date]
        switch habit.type {
        case .oncePerDay:
            completedDays = habit.completion
                .filter { $0.completed }
                .map { dateUtils.startOfDay(for: $0.date) }
        case .multipleTimesPerDay(let target):
            let groupedByDay = Dictionary(grouping: habit.completion.filter { $0.completed }) {
                dateUtils.startOfDay(for: $0.date)
            }
            completedDays = groupedByDay.filter { $1.count >= target }.map { $0.key }
        }
        
        let sortedCompletions = Array(Set(completedDays)).sorted(by: >)
        
        guard let mostRecent = sortedCompletions.first,
              (dateUtils.isDate(mostRecent, inSameDayAs: today) || dateUtils.isDate(mostRecent, inSameDayAs: yesterday)) else {
            return 0
        }
        
        var currentStreak = 0
        for i in 0..<sortedCompletions.count {
            if i == 0 {
                currentStreak = 1
            } else {
                let currentDate = sortedCompletions[i]
                let previousDate = sortedCompletions[i-1]
                
                if let expectedPreviousDay = dateUtils.calendar.date(byAdding: .day, value: -1, to: previousDate),
                   dateUtils.isDate(currentDate, inSameDayAs: expectedPreviousDay) {
                    currentStreak += 1
                } else {
                    break
                }
            }
        }
        
        return currentStreak
    }
    
    static func getCompletedDaysForMonth(for habit: Habit, year: Int, month: Int) -> [Date] {
        let dateUtils = DateUtils.shared
        guard let monthStartDate = dateUtils.dateFromComponents(year: year, month: month, day: 1) else {
            return []
        }
        let monthEndDate = dateUtils.endOfMonth(for: monthStartDate)
        
        let completionsInMonth = habit.completion.filter { $0.date >= monthStartDate && $0.date <= monthEndDate }
        
        switch habit.type {
        case .oncePerDay:
            return completionsInMonth.map { dateUtils.startOfDay(for: $0.date) }
            
        case .multipleTimesPerDay(let target):
            let groupedByDay = Dictionary(grouping: completionsInMonth) { dateUtils.startOfDay(for: $0.date) }
            return groupedByDay.filter { $1.count >= target }.map { $0.key }
        }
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
