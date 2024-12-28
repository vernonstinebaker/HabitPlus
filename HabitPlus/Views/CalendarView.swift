// Your imports remain the same
import SwiftUI
import SwiftData

// Remove private access level to allow initialization
struct CalendarView: View {
    // Break up the Query and specify the key path type explicitly
    @Query(
        sort: [SortDescriptor<Habit>(\.name, order: .forward)]
    )
    var habits: [Habit]
    
    // State properties remain the same
    @State private var selectedDate = Self.defaultDate
    @StateObject private var errorHandler = ErrorHandler()
    
    // Static property remains the same
    private static var defaultDate: Date {
        Calendar.current.startOfDay(for: .now)
    }
    
    // Filter habits based on selected date
    private var filteredHabits: [Habit] {
        let calendar = Calendar.current
        let startOfSelectedDay = calendar.startOfDay(for: selectedDate)
        
        return habits.filter { habit in
            let startOfCreationDay = calendar.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
        }
    }
    
    // Body remains the same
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
            
            CalendarHabitList(
                habits: filteredHabits,
                selectedDate: selectedDate,
                errorHandler: errorHandler
            )
        }
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
        .errorAlert(errorHandler: errorHandler)
    }
}

// Sub-view for habit list remains the same
struct CalendarHabitList: View {
    let habits: [Habit]
    let selectedDate: Date
    let errorHandler: ErrorHandler
    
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

// Preview remains the same
#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: Habit.self, inMemory: true)
}

