import SwiftUI
import SwiftData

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
                        .transition(.slide)
                }
                .animation(.easeInOut, value: habits)
            }
        }
    }
}