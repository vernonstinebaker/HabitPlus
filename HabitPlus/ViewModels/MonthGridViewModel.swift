//
//  MonthGridViewModel.swift
//  HabitPlus
//
//  Created by Vernon Stinebaker on 12/30/24.
//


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
        let firstDay = DateComponents(year: year, month: month)
        guard let date = calendar.date(from: firstDay),
              let firstWeekday = calendar.dateComponents([.weekday], from: date).weekday else {
            return nil
        }
        
        let firstWeekdayOffset = firstWeekday - 1
        let day = week * 7 + weekday - firstWeekdayOffset
        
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