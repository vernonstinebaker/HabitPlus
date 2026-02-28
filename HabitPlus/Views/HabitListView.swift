import SwiftUI
import SwiftData

struct HabitListView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)]) var habits: [Habit]
    let date: Date
    @State private var showingArchived = false
    @State private var selectedDate: Date

    init(date: Date) {
        self.date = date
        _selectedDate = State(initialValue: date)
    }

    private var filteredHabits: [Habit] {
        let dateUtils = DateUtils.shared
        return habits.filter { habit in
            let creationDate = dateUtils.startOfDay(for: habit.creationDate)
            let currentDate = dateUtils.startOfDay(for: selectedDate)
            return currentDate >= creationDate 
                && habit.selectedDays.contains(selectedDate)
                && !habit.isArchived
        }
    }
    
    private var archivedHabits: [Habit] {
        habits.filter { $0.isArchived }
    }

    var body: some View {
        List {
            // Month Calendar Section
            if !showingArchived {
                Section {
                    CustomCalendarView(
                        selectedDate: $selectedDate,
                        onLongPress: { _ in }
                    )
                    .padding(.vertical, 8)
                }
                .listRowBackground(Color.clear)
            }
            
            if showingArchived {
                // Show archived habits
                if archivedHabits.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No Archived Habits",
                            systemImage: "archivebox",
                            description: Text("Archived habits will appear here")
                        )
                    }
                    .listRowBackground(Color.white.opacity(0.45))
                } else {
                    Section {
                        ForEach(archivedHabits) { habit in
                            NavigationLink(destination: HabitOverviewView(habit: habit)) {
                                HabitRowView(habit: habit, date: selectedDate)
                            }
                            .glassRow()
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            } else {
                // Show active habits
                if filteredHabits.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No Habits",
                            systemImage: "list.bullet.circle",
                            description: Text("Tap the + button to add your first habit")
                        )
                    }
                    .listRowBackground(Color.white.opacity(0.45))
                } else {
                    Section {
                        ForEach(filteredHabits) { habit in
                            NavigationLink(destination: HabitOverviewView(habit: habit)) {
                                HabitRowView(habit: habit, date: selectedDate)
                            }
                            .glassRow()
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
        .appFormBackground()
        .navigationTitle(showingArchived ? "Archived" : "Habits")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingArchived.toggle()
                } label: {
                    Image(systemName: showingArchived ? "list.bullet" : "archivebox")
                }
                .accessibilityIdentifier("toggle_archived_view")
            }
        }
    }
}

#Preview {
    NavigationStack {
        HabitListView(date: Date())
    }
    .modelContainer(for: Habit.self, inMemory: true)
}