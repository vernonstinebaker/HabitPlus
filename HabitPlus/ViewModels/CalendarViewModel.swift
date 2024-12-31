import SwiftUI
import SwiftData

class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date
    @Published var selectedStartDate: Date?
    @Published var showingAddHabit = false
    
    private let dateUtils = DateUtils.shared
    
    init(selectedDate: Date = DateUtils.shared.startOfDay(for: .now)) {
        self.selectedDate = selectedDate
    }
    
    func handleLongPress(_ date: Date) {
        selectedStartDate = date
        selectedDate = date
        showingAddHabit = true
    }
    
    func filteredHabits(for habits: [Habit]) -> [Habit] {
        let startOfSelectedDay = dateUtils.startOfDay(for: selectedDate)
        return habits.filter { habit in
            let startOfCreationDay = dateUtils.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
        }
    }
}
