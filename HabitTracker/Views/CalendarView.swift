import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query private var habits: [Habit]
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack {
            DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .padding()
            
            List {
                ForEach(habits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                }
            }
        }
//        .navigationTitle("Calendar")
    }
}
