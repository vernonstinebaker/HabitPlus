// Your imports remain the same
import SwiftUI
import SwiftData

// Remove private access level to allow initialization from HabitPlusApp
struct ContentView: View {
    // Environment remains the same
    @Environment(\.modelContext) private var modelContext
    
    // Specify the key path type explicitly
    @Query(
        sort: [SortDescriptor<Habit>(\.name, order: .forward)]
    )
    var habits: [Habit]
    
    // State properties remain the same
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()
    
    // Computed property remains the same
    var filteredHabits: [Habit] {
        habits.filter { habit in
            let creationDate = Calendar.current.startOfDay(for: habit.creationDate)
            let currentDate = Calendar.current.startOfDay(for: date)
            return currentDate >= creationDate
        }
    }
    
    // Body remains the same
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

// Preview remains the same
#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}

