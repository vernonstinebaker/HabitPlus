import SwiftUI
import SwiftData

@MainActor
final class MonthGridViewModel: ObservableObject {
    let habit: Habit
    let year: Int
    let month: Int
    private let errorHandler: ErrorHandler
    private let dateUtils: DateUtils
    
    init(habit: Habit, year: Int, month: Int, errorHandler: ErrorHandler, dateUtils: DateUtils) {
        self.habit = habit
        self.year = year
        self.month = month
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
    }
    
    var monthName: String {
        let date = dateUtils.dateFromComponents(year: year, month: month)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        guard let date = dateUtils.dateFromComponents(year: year, month: month, day: 1) else { return nil }
        
        let firstWeekday = Calendar.current.component(.weekday, from: date)
        let firstMondayBased = firstWeekday == 1 ? 7 : firstWeekday - 1
        
        let day = (week * 7) + weekday - firstMondayBased + 1
        
        if day > 0 && day <= daysInMonth {
            return day
        }
        return nil
    }

    var daysInMonth: Int {
        dateUtils.daysInMonth(for: dateUtils.dateFromComponents(year: year, month: month)!)
    }
    
    func completionPercentage(for day: Int) -> Double {
        let date = dateUtils.dateFromComponents(year: year, month: month, day: day)!
        return HabitCalculator.getCompletionPercentage(for: habit, date: date)
    }
}
