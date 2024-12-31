import SwiftUI
import SwiftData

@MainActor
final class HabitOverviewViewModel: ObservableObject {
    @Published var selectedYear: Int
    @Published var habit: Habit
    
    private let calendar = Calendar.current
    private let errorHandler: ErrorHandler
    
    init(habit: Habit, errorHandler: ErrorHandler) {
        self.habit = habit
        self.selectedYear = calendar.component(.year, from: Date())
        self.errorHandler = errorHandler
    }
    
    func navigateYear(forward: Bool) {
        selectedYear += forward ? 1 : -1
    }
    
    func getStreakInfo() -> (currentStreak: Int, longestStreak: Int) {
        let currentStreak = habit.currentStreak
        let longestStreak = habit.longestStreak
        return (currentStreak, longestStreak)
    }
}
