import SwiftUI
import SwiftData

@MainActor
final class MonthGridViewModel: ObservableObject {
    // Properties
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
        guard let firstDayOfMonth = dateUtils.dateFromComponents(year: year, month: month, day: 1) else {
            return nil
        }
        
        let firstWeekday = dateUtils.calendar.component(.weekday, from: firstDayOfMonth)
        

        let dayOffset = (week * 7) + weekday - firstWeekday
        
        let day = dayOffset + 1
        
        if day > 0 && day <= daysInMonth {
            return day
        }
        return nil
    }
    
    var daysInMonth: Int {
        dateUtils.daysInMonth(for: dateUtils.dateFromComponents(year: year, month: month)!)
    }
    
    func completionPercentage(for day: Int) -> Double {
        guard let date = dateUtils.dateFromComponents(year: year, month: month, day: day) else {
            return 0
        }
        return HabitCalculator.getCompletionPercentage(for: habit, date: date)
    }
}

