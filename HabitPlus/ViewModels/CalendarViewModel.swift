import SwiftUI
import SwiftData

class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date
    @Published var selectedStartDate: Date?
    @Published var showingAddHabit = false
    
    private let calendar = Calendar.current
    
    init(selectedDate: Date = Calendar.current.startOfDay(for: .now)) {
        self.selectedDate = selectedDate
    }
    
    func handleLongPress(_ date: Date) {
        selectedStartDate = date
        selectedDate = date
        showingAddHabit = true
    }
    
    func filteredHabits(for habits: [Habit]) -> [Habit] {
        let startOfSelectedDay = calendar.startOfDay(for: selectedDate)
        return habits.filter { habit in
            let startOfCreationDay = calendar.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
        }
    }
}
