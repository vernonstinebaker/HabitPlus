import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)]) var habits: [Habit]
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()

    var filteredHabits: [Habit] {
        habits.filter { habit in
            let creationDate = Calendar.current.startOfDay(for: habit.creationDate)
            let currentDate = Calendar.current.startOfDay(for: date)
            return currentDate >= creationDate
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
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
                        }
                    }
                }
                .navigationTitle("Habits")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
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

            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(1)
        }
        .sheet(isPresented: $showingAddHabit) {
            HabitFormView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                date = Date()
            }
        }
    }
}

