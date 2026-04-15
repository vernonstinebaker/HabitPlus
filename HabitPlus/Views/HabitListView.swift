import SwiftData
import SwiftUI

struct HabitListView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    var habits: [Habit]
    let date: Date

    init(date: Date = Date()) {
        self.date = date
    }

    private var filteredHabits: [Habit] {
        let dateUtils = DateUtils.shared
        let startOfDay = dateUtils.startOfDay(for: date)
        return habits.filter { habit in
            let creationDate = dateUtils.startOfDay(for: habit.creationDate)
            return startOfDay >= creationDate
                && habit.selectedDays.contains(date)
                && !habit.isArchived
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
                    NavigationLink(destination: HabitOverviewView(habit: habit)) {
                        HabitRowView(habit: habit, date: date)
                    }
                    .glassRow()
                }
            }
        }
        .appFormBackground()
        .navigationTitle("Habits")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    // Archive toggle functionality removed for now
                }) {
                    Image(systemName: "archivebox")
                }
                .accessibilityIdentifier("toggle_archived_view")
            }
        }
    }
}
