//
//  MonthDetailViewModel.swift
//  HabitPlus
//
//  Created by Vernon Stinebaker on 12/30/24.
//


import SwiftUI
import SwiftData

@MainActor
final class MonthDetailViewModel: ObservableObject {
    @Published var selectedYear: Int
    @Published var selectedMonth: Int
    
    let habit: Habit
    private let calendar = Calendar.current
    
    init(habit: Habit, year: Int, month: Int) {
        self.habit = habit
        self.selectedYear = year
        self.selectedMonth = month
    }
    
    func navigateMonth(forward: Bool) {
        let calendar = Calendar.current
        let currentComponents = DateComponents(year: selectedYear, month: selectedMonth)
        guard let currentDate = calendar.date(from: currentComponents),
              let newDate = calendar.date(byAdding: .month, value: forward ? 1 : -1, to: currentDate) else {
            return
        }
        
        selectedYear = calendar.component(.year, from: newDate)
        selectedMonth = calendar.component(.month, from: newDate)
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
               calendar.isDate(date, equalTo: calendar.date(byAdding: .day, value: 1, to: last)!, toGranularity: .day) {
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
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    var firstWeekdayOffset: Int {
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        return firstWeekday - 1
    }
    
    var daysInMonth: Int {
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
}