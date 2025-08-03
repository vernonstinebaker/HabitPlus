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
    
    var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: habit)
    }
    
    var maxStreak: Int {
        HabitCalculator.getLongestStreak(for: habit)
    }
    
    func toggleCompletion(for day: Int) {
        guard let date = dateUtils.dateFromComponents(year: selectedYear, month: selectedMonth, day: day) else { return }
        
        if dateUtils.isFutureDate(date) {
            return
        }
        
        let startOfDay = dateUtils.startOfDay(for: date)
        
        switch habit.type {
        case .oncePerDay:
            if habit.completion.contains(where: { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }) {
                habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            } else {
                let newEntry = HabitEntry(date: startOfDay, completed: true)
                habit.completion.append(newEntry)
            }
            
        case .multipleTimesPerDay(let target):
            let entriesForDay = habit.completion.filter { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            
            if entriesForDay.count < target {
                let newEntry = HabitEntry(date: startOfDay, completed: true)
                habit.completion.append(newEntry)
            } else {
                habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: startOfDay) }
            }
        }
    }
    
    func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        dateUtils.dayForWeekAndWeekday(week: week, weekday: weekday, year: selectedYear, month: selectedMonth)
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
}
