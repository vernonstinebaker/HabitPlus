import SwiftUI
import SwiftData

@MainActor
final class MonthDetailViewModel: ObservableObject {
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    
    let habit: Habit
    
    init(habit: Habit, year: Int, month: Int) {
        self.habit = habit
        self.selectedYear = year
        self.selectedMonth = month
    }
    
    func navigateMonth(forward: Bool) {
        guard let currentDate = DateUtils.shared.dateFromComponents(year: selectedYear, month: selectedMonth),
              let newDate = Calendar.current.date(byAdding: .month, value: forward ? 1 : -1, to: currentDate) else {
            return
        }
        
        selectedYear = Calendar.current.component(.year, from: newDate)
        selectedMonth = Calendar.current.component(.month, from: newDate)
    }
    
    func getCompletedDays() -> [Date] {
        HabitCalculator.getCompletedDaysForMonth(for: habit, year: selectedYear, month: selectedMonth)
    }
    
    func getMaxSequence(from dates: [Date]) -> Int {
        let sortedDates = dates.sorted()
        var maxSequence = 0
        var currentSequence = 0
        var lastDate: Date?
        
        for date in sortedDates {
            if let last = lastDate,
               Calendar.current.isDate(date, equalTo: Calendar.current.date(byAdding: .day, value: 1, to: last)!, toGranularity: .day) {
                currentSequence += 1
            } else {
                currentSequence = 1
            }
            maxSequence = max(maxSequence, currentSequence)
            lastDate = date
        }
        
        return maxSequence
    }
    
    var monthYearString: String {
        DateUtils.shared.monthYearString(for: DateUtils.shared.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
    
    var firstWeekdayOffset: Int {
        DateUtils.shared.firstWeekdayOffset(for: DateUtils.shared.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
    
    var daysInMonth: Int {
        DateUtils.shared.daysInMonth(for: DateUtils.shared.dateFromComponents(year: selectedYear, month: selectedMonth)!)
    }
}
