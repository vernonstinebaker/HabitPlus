import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: [SortDescriptor(\Habit.name)]) private var habits: [Habit]
    @State private var selectedDate = Date()
    @State private var hapticFeedback = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        VStack(spacing: 0) {
            DatePicker("Select Date", selection: $selectedDate, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .padding()
                .onChange(of: selectedDate) { _, _ in
                    hapticFeedback.impactOccurred(intensity: 0.5)
                }
            
            if filteredHabits(for: selectedDate).isEmpty {
                ContentUnavailableView(
                    "No Habits",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("No habits to track for this date")
                )
                .transition(.opacity)
            } else {
                List {
                    ForEach(filteredHabits(for: selectedDate)) { habit in
                        HabitRowView(habit: habit, date: selectedDate)
                            .transition(.slide)
                    }
                }
                .animation(.easeInOut, value: selectedDate)
            }
        }
        .navigationTitle("Calendar")
    }
    
    private func filteredHabits(for date: Date) -> [Habit] {
        habits.filter { habit in
            let isNotDeleted = habit.deletionDate == nil || date < habit.deletionDate!
            let isAfterCreation = date >= Calendar.current.startOfDay(for: habit.creationDate)
            return isNotDeleted && isAfterCreation
        }
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: Habit.self, inMemory: true)
}
