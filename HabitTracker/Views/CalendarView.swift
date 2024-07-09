import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query private var habits: [Habit]
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack {
            DatePicker("Select Date", selection: $selectedDate, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .padding()
            
            List {
                ForEach(filteredHabits(for: selectedDate)) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                }
            }
        }
//        .navigationTitle("Calendar")
    }
    
    private func filteredHabits(for date: Date) -> [Habit] {
        habits.filter { $0.deletionDate == nil || date < $0.deletionDate! }
    }
}

