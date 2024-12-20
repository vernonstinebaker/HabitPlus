import SwiftUI
import SwiftData

struct CalendarView: View {
    // MARK: - Properties
    @Query(sort: \Habit.name) private var habits: [Habit]
    @State private var selectedDate = Date()
    @Environment(\.calendar) private var calendar
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            calendarPicker
            habitList
        }
    }
    
    // MARK: - View Components
    private var calendarPicker: some View {
        DatePicker(
            "Select Date",
            selection: $selectedDate,
            in: ...Date(),
            displayedComponents: .date
        )
        .datePickerStyle(GraphicalDatePickerStyle())
        .padding()
        .onChange(of: selectedDate) { oldValue, newValue in
            HapticFeedback.selection()
        }
    }
    
    private var habitList: some View {
        List {
            if filteredHabits.isEmpty {
                emptyStateView
            } else {
                ForEach(filteredHabits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                }
            }
        }
        .listStyle(.insetGrouped)
        .animation(.default, value: filteredHabits)
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Habits",
            systemImage: "calendar.badge.exclamationmark",
            description: Text("No habits found for this date")
        )
    }
    
    // MARK: - Computed Properties
    private var filteredHabits: [Habit] {
        habits.filter { habit in
            isHabitActive(habit, on: selectedDate)
        }
        .sorted { first, second in
            first.name.localizedCaseInsensitiveCompare(second.name) == .orderedAscending
        }
    }
    
    // MARK: - Helper Methods
    private func isHabitActive(_ habit: Habit, on date: Date) -> Bool {
        if let deletionDate = habit.deletionDate {
            return calendar.startOfDay(for: date) < calendar.startOfDay(for: deletionDate)
        }
        return true
    }
}

// MARK: - Haptic Feedback
private enum HapticFeedback {
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: - Preview
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    
    // Add sample habits for preview
    let habit1 = Habit(
        name: "Morning Meditation",
        desc: "15 minutes of mindfulness",
        color: .blue,
        type: .oneAndDone,
        targetPerDay: 1,
        allowsNote: false
    )
    let habit2 = Habit(
        name: "Drink Water",
        desc: "Stay hydrated",
        color: .green,
        type: .multiplePerDay,
        targetPerDay: 8,
        allowsNote: false
    )
    
    container.mainContext.insert(habit1)
    container.mainContext.insert(habit2)
    
    return NavigationStack {
        CalendarView()
            .navigationTitle("Calendar")
    }
    .modelContainer(container)
}
