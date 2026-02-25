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
        var previousDate: Date?
        
        for currentDate in sortedCompletions {
            if let prev = previousDate {
                // Check if this date follows the previous scheduled date
                if isConsecutiveScheduledDay(from: prev, to: currentDate, selectedDays: habit.selectedDays, dateUtils: dateUtils) {
                    currentLength += 1
                } else {
                    currentLength = 1
                }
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
    
    static func getCurrentStreak(for habit: Habit) -> Int {
        let dateUtils = DateUtils.shared
        let today = dateUtils.startOfDay(for: Date())
        
        // If today is scheduled but not completed, streak is 0
        if habit.selectedDays.contains(today) && !isCompleted(habit, for: today) {
            // Check if yesterday was completed
            let yesterday = dateUtils.calendar.date(byAdding: .day, value: -1, to: today)!
            if habit.selectedDays.contains(yesterday) && !isCompleted(habit, for: yesterday) {
                return 0
            }
        }
        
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
        
        guard let mostRecent = sortedCompletions.first else {
            return 0
        }
        
        // Check if most recent completion is today or a previous scheduled day
        let mostRecentOrBefore = mostRecent <= today
        let isRecent = isRecentScheduledDay(mostRecent, today: today, selectedDays: habit.selectedDays, dateUtils: dateUtils)
        
        guard mostRecentOrBefore && isRecent else {
            return 0
        }
        
        var currentStreak = 1
        var previousDate = mostRecent
        
        for i in 1..<sortedCompletions.count {
            let currentDate = sortedCompletions[i]
            
            if isConsecutiveScheduledDay(from: currentDate, to: previousDate, selectedDays: habit.selectedDays, dateUtils: dateUtils) {
                currentStreak += 1
                previousDate = currentDate
            } else {
                break
            }
        }
        
        return currentStreak
    }
    
    /// Check if two dates are consecutive scheduled days (non-scheduled days don't break streak)
    private static func isConsecutiveScheduledDay(from earlierDate: Date, to laterDate: Date, selectedDays: DaySelection, dateUtils: DateUtils) -> Bool {
        var currentDate = earlierDate
        
        while currentDate < laterDate {
            guard let nextDate = dateUtils.calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                return false
            }
            
            // If nextDate is the target date, they're consecutive
            if dateUtils.isDate(nextDate, inSameDayAs: laterDate) {
                return true
            }
            
            // If nextDate is not scheduled, skip it (don't break streak)
            if !selectedDays.contains(nextDate) {
                currentDate = nextDate
                continue
            }
            
            // If nextDate is scheduled but not the target, there's a gap
            return false
        }
        
        return false
    }
    
    /// Check if a date is recent (today or last scheduled day before today)
    private static func isRecentScheduledDay(_ date: Date, today: Date, selectedDays: DaySelection, dateUtils: DateUtils) -> Bool {
        if dateUtils.isDate(date, inSameDayAs: today) {
            return true
        }
        
        // Check if date is the most recent scheduled day before today
        var checkDate = today
        for _ in 0..<7 { // Check up to a week back
            guard let previousDate = dateUtils.calendar.date(byAdding: .day, value: -1, to: checkDate) else {
                break
            }
            
            if dateUtils.isDate(date, inSameDayAs: previousDate) {
                return true
            }
            
            if selectedDays.contains(previousDate) {
                // Found a scheduled day between date and today
                return false
            }
            
            checkDate = previousDate
        }
        
        return false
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
    
    /// Check if a habit is scheduled for a specific date
    static func isScheduled(for habit: Habit, on date: Date) -> Bool {
        return habit.selectedDays.contains(date)
    }
    
    /// Get next scheduled date after the given date
    static func getNextScheduledDate(for habit: Habit, after date: Date) -> Date? {
        let dateUtils = DateUtils.shared
        var checkDate = dateUtils.startOfDay(for: date)
        
        // Check up to 1 year ahead
        for _ in 0..<365 {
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