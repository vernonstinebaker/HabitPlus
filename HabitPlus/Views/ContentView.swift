import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    // Basic filter for active habits
    @Query(filter: #Predicate<Habit> { habit in
        habit.deletionDate == nil
    }, sort: [SortDescriptor(\.name)])
    private var activeHabits: [Habit]
    
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()
    
    // Keep the computed property for date-based filtering
    var filteredHabits: [Habit] {
        activeHabits.filter { habit in
            habit.deletionDate == nil || habit.deletionDate! > date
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
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
