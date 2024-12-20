import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Habit.name)]) private var habits: [Habit]
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var filteredHabits: [Habit] {
        habits.filter { habit in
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
                                .contextMenu {
                                    Button(role: .destructive) {
                                        deleteHabit(habit)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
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
                    .navigationTitle("Calendar")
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
        .alert("Error", isPresented: $showingError) {
            Button("OK") { showingError = false }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    private func deleteHabit(_ habit: Habit) {
        do {
            habit.deletionDate = date
            try modelContext.save()
        } catch {
            errorMessage = "Failed to delete habit: \(error.localizedDescription)"
            showingError = true
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
