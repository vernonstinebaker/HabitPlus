//
//  CalendarHabitListViewModel.swift
//  HabitPlus
//
//  Created by Vernon Stinebaker on 12/30/24.
//


import SwiftUI
import SwiftData

@Observable @MainActor
class CalendarHabitListViewModel {
    var habits: [Habit]
    let selectedDate: Date
    let errorHandler: ErrorHandler
    
    init(habits: [Habit], selectedDate: Date, errorHandler: ErrorHandler) {
        self.habits = habits
        self.selectedDate = selectedDate
        self.errorHandler = errorHandler
    }
}