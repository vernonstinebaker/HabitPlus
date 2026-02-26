import SwiftUI
import SwiftData

struct HabitListView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)]) var habits: [Habit]
    let date: Date

    private var filteredHabits: [Habit] {
        habits.filter { habit in
            let creationDate = Calendar.current.startOfDay(for: habit.creationDate)
            let currentDate = Calendar.current.startOfDay(for: date)
            return currentDate >= creationDate && habit.selectedDays.contains(date)
        }
    }

    var body: some View {
        List {
            if filteredHabits.isEmpty {
                ContentUnavailableView(
                    "No Habits",
                    systemImage: "list.bullet.circle",
                    description: Text("Tap the + button to add your first habit")
                )
            } else {
                ForEach(filteredHabits) { habit in
                    HabitRowView(habit: habit, date: date)
                        .glassRow()
                }
            }
        }
        .appFormBackground()
        .navigationTitle("Habits")
    }
}

#Preview {
    NavigationStack {
        HabitListView(date: Date())
    }
    .modelContainer(for: Habit.self, inMemory: true)
}
