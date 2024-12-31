import SwiftUI
import SwiftData

@MainActor
final class MonthGridViewModel: ObservableObject {
    let habit: Habit
    let year: Int
    let month: Int
    
    private let calendar = Calendar.current
    
    init(habit: Habit, year: Int, month: Int) {
        self.habit = habit
        self.year = year
        self.month = month
    }
    
    var monthName: String {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        // Create date components for the first of the month
        let firstOfMonth = DateComponents(year: year, month: month, day: 1)
        guard let date = calendar.date(from: firstOfMonth) else { return nil }
        
        // Get the weekday of the first day (1 = Sunday)
        guard let firstWeekday = calendar.dateComponents([.weekday], from: date).weekday else { return nil }
        
        // Convert Sunday-based weekday (1-7) to Monday-based (1-7)
        let firstMondayBased = firstWeekday == 1 ? 7 : firstWeekday - 1
        
        // Calculate the day in month
        let day = (week * 7) + weekday - firstMondayBased + 1
        
        // Return the day if it's within the valid range
        if day > 0 && day <= daysInMonth {
            return day
        }
        return nil
    }

    
    var daysInMonth: Int {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
    
    func completionPercentage(for day: Int) -> Double {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
        return HabitCalculator.getCompletionPercentage(for: habit, date: date)
    }
}
