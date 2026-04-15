//
//  CalendarHabitList.swift
//  HabitPlus
//
//  Created by Vernon Stinebaker on 12/30/24.
//

import SwiftData
import SwiftUI

struct CalendarHabitList: View {
    let habits: [Habit]
    let selectedDate: Date
    let errorHandler: ErrorHandler

    var body: some View {
        Group {
            if habits.isEmpty {
                ContentUnavailableView(
                    "No Habits",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("No habits to track for this date")
                )
                .transition(.opacity)
            } else {
                List(habits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                        .glassRow()
                        .transition(.slide)
                }
                .scrollContentBackground(.hidden)
                .animation(.easeInOut, value: habits)
            }
        }
    }
}
