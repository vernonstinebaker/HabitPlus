import SwiftUI
import SwiftData

// MARK: - Main Calendar View
struct CalendarView: View {
    // MARK: - Properties
    @Query(filter: #Predicate<Habit> { habit in
        habit.deletionDate == nil
    }, sort: [SortDescriptor(\Habit.name)])
    private var habits: [Habit]
    
    @State private var selectedDate = Self.defaultDate
    @StateObject private var feedbackGenerator = FeedbackGenerator()
    
    // MARK: - Static Properties
    private static var defaultDate: Date {
        Calendar.current.startOfDay(for: .now)
    }
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            DatePicker(
                "Select Date",
                selection: $selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .padding()
            .onChange(of: selectedDate) { _, _ in
                feedbackGenerator.play()
            }
            
            CalendarContentView(
                habits: filteredHabits(for: selectedDate),
                selectedDate: selectedDate
            )
        }
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
    }
    
    // MARK: - Helper Methods
    private func filteredHabits(for date: Date) -> [Habit] {
        let calendar = Calendar.current
        let startOfSelectedDay = calendar.startOfDay(for: date)
        
        return habits.filter { habit in
            let startOfCreationDay = calendar.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
        }
    }
}

// MARK: - Calendar Content View
struct CalendarContentView: View {
    // MARK: - Properties
    let habits: [Habit]
    let selectedDate: Date
    
    // MARK: - Body
    var body: some View {
        Group {
            if habits.isEmpty {
                ContentUnavailableView(
                    "No Habits",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("No habits to track for this date")
                )
                .transition(.opacity)
            } else {
                List(habits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                        .transition(.slide)
                }
                .animation(.easeInOut, value: habits)
            }
        }
    }
}

// MARK: - Preview Provider
#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: Habit.self, inMemory: true)
}

