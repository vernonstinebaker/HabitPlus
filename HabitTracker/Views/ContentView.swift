import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [Habit]
    @State private var showingAddHabit = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                List {
                    ForEach(filteredHabits(for: Date())) { habit in
                        HabitRowView(habit: habit, date: Date())
                    }
                }
                .navigationTitle("Habits")
                .toolbar {
                    ToolbarItem {
                        Button(action: { showingAddHabit = true }) {
                            Label("Add Habit", systemImage: "plus")
                        }
                    }
                }
            }
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
            .tag(0)

            NavigationView {
                CalendarView()
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(1)
        }
        .sheet(isPresented: $showingAddHabit) {
            HabitFormView()
        }
    }

    private func filteredHabits(for date: Date) -> [Habit] {
        habits.filter { $0.deletionDate == nil || date < $0.deletionDate! }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}

