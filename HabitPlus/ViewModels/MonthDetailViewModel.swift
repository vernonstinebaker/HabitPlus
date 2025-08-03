import SwiftUI
import SwiftData

@MainActor
final class MonthDetailViewModel: ObservableObject {
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    
    let habit: Habit
    let dateUtils: DateUtils
    private let errorHandler: ErrorHandler

    init(habit: Habit, year: Int, month: Int, errorHandler: ErrorHandler, dateUtils: DateUtils) {
        self.habit = habit
        self.selectedYear = year
        self.selectedMonth = month
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
    }
    
    func navigateMonth(forward: Bool) {
        guard let currentDate = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth),
              let newDate = dateUtils.calendar.date(byAdding: .month, value: forward ? 1 : -1, to: currentDate) else {
            return
        }
        
        selectedYear = dateUtils.calendar.component(.year, from: newDate)
        selectedMonth = dateUtils.calendar.component(.month, from: newDate)
    }
    
    func getCompletedDays() -> [Date] {
        HabitCalculator.getCompletedDaysForMonth(for: habit, year: selectedYear, month: selectedMonth)
    }
    
    func getMaxSequence(from dates: [Date]) -> Int {
        HabitCompletionUtils.getMaxSequence(from: dates, dateUtils: dateUtils)
    }
    
    var monthYearString: String {
        dateUtils.monthYearString(for: dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
    
    var firstWeekdayOffset: Int {
        dateUtils.firstWeekdayOffset(for: dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
    
    var daysInMonth: Int {
        dateUtils.daysInMonth(for: dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
    
    func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        dateUtils.dayForWeekAndWeekday(week: week, weekday: weekday, year: selectedYear, month: selectedMonth)
    }
}
