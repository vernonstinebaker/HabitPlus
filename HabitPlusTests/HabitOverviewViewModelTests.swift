import Testing
import SwiftUI
import SwiftData
@testable import HabitPlus // Replace with your app's module name

@Suite("Habit Overview ViewModel Tests")
@MainActor
struct HabitOverviewViewModelTests {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    init() {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try! ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        errorHandler = ErrorHandler()
        dateUtils = DateUtils.shared
    }
    
    @Test("Initialization sets selected year to current year")
    func initialization() async throws {
        let habit = createTestHabit()
        let viewModel = DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit)
        
        let currentYear = Calendar.current.component(.year, from: Date())
        #expect(viewModel.selectedYear == currentYear)
        #expect(viewModel.habit == habit)
    }
    
    @Test("Navigate year forward")
    func navigateForward() async throws {
        let habit = createTestHabit()
        let viewModel = DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit)
        let initialYear = viewModel.selectedYear
        
        viewModel.navigateYear(forward: true)
        #expect(viewModel.selectedYear == initialYear + 1)
    }
    
    @Test("Navigate year backward")
    func navigateBackward() async throws {
        let habit = createTestHabit()
        let viewModel = DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit)
        let initialYear = viewModel.selectedYear
        
        viewModel.navigateYear(forward: false)
        #expect(viewModel.selectedYear == initialYear - 1)
    }
    
    @Test("Get streak info returns correct streaks")
    func streakInfo() async throws {
        let habit = createTestHabit()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        // Create a 2-day current streak
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        // Create a longer, separate 5-day streak
        var date = Calendar.current.date(byAdding: .day, value: -10, to: today)!
        for _ in 0..<5 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        let viewModel = DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit)
        let streakInfo = viewModel.getStreakInfo()
        
        #expect(streakInfo.currentStreak == 2, "Current streak should be 2.")
        #expect(streakInfo.longestStreak == 5, "Longest streak should be 5.")
    }
    
    // Helper (assumes this exists in the view model or model)
    private func createTestHabit() -> Habit {
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: Color("#0000FF"),
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            creationDate: Date()
        )
        modelContext.insert(habit)
        return habit
    }
}
