import SwiftData
import SwiftUI

struct CalendarHabitList: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let habits: [Habit]
    let selectedDate: Date
    let errorHandler: ErrorHandler

    var body: some View {
        if habits.isEmpty {
            ContentUnavailableView(
                "No Habits Scheduled",
                systemImage: "calendar.badge.exclamationmark",
                description: Text("Long-press any day above to add a habit starting on that date.")
            )
            .transition(.opacity)
        } else {
            List(habits) { habit in
                NavigationLink(destination: HabitOverviewView(habit: habit)) {
                    HabitRowView(habit: habit, date: selectedDate)
                }
                .glassRow()
            }
            .listStyle(.insetGrouped)
            .contentMargins(.top, 8, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: habits.map(\.id))
        }
    }
}
