import SwiftUI
import SwiftData

struct ContentView: View {
    // MARK: - Properties
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.name) private var habits: [Habit]
    
    // MARK: - State
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()
    @State private var errorMessage: String?
    @State private var showingError = false
    
    // MARK: - Computed Properties
    private var filteredHabits: [Habit] {
        habits.filter { habit in
            habit.deletionDate == nil || habit.deletionDate! > date
        }
    }
    
    // MARK: - Body
    var body: some View {
        TabView(selection: $selectedTab) {
            habitsTab
            calendarTab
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
    
    // MARK: - View Components
    private var habitsTab: some View {
        NavigationStack {
            List {
                if filteredHabits.isEmpty {
                    emptyStateView
                } else {
                    habitsList
                }
            }
            .navigationTitle("Habits")
            .toolbar {
                addHabitButton
            }
        }
        .tabItem {
            Label("Habits", systemImage: "list.bullet")
        }
        .tag(0)
    }
    
    private var calendarTab: some View {
        NavigationStack {
            CalendarView()
                .navigationTitle("Calendar")
        }
        .tabItem {
            Label("Calendar", systemImage: "calendar")
        }
        .tag(1)
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Habits",
            systemImage: "list.bullet.circle",
            description: Text("Tap the + button to add your first habit")
        )
    }
    
    private var habitsList: some View {
        ForEach(filteredHabits) { habit in
            HabitRowView(habit: habit, date: date)
                .contextMenu {
                    deleteButton(for: habit)
                }
        }
    }
    
    private var addHabitButton: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(action: { showingAddHabit = true }) {
                Label("Add Habit", systemImage: "plus")
            }
        }
    }
    
    private func deleteButton(for habit: Habit) -> some View {
        Button(role: .destructive) {
            deleteHabit(habit)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
    
    // MARK: - Actions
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

// MARK: - Preview
#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
