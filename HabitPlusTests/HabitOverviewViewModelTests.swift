import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitOverviewViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        errorHandler = ErrorHandler()
        dateUtils = DateUtils.shared
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        errorHandler = nil
        dateUtils = nil
    }
    
    // MARK: - Initialization Tests
    
    func testInitialization_SetsSelectedYearToCurrentYear() {
        let habit = createTestHabit()
        let viewModel = HabitOverviewViewModel(habit: habit, errorHandler: errorHandler, dateUtils: dateUtils)
        
        let currentYear = Calendar.current.component(.year, from: Date())
        XCTAssertEqual(viewModel.selectedYear, currentYear)
        XCTAssertEqual(viewModel.habit, habit)
    }
    
    // MARK: - Navigation Tests
    
    func testNavigateYear_Forward() {
        let habit = createTestHabit()
        let viewModel = HabitOverviewViewModel(habit: habit, errorHandler: errorHandler, dateUtils: dateUtils)
        let initialYear = viewModel.selectedYear
        
        viewModel.navigateYear(forward: true)
        
        XCTAssertEqual(viewModel.selectedYear, initialYear + 1)
    }
    
    func testNavigateYear_Backward() {
        let habit = createTestHabit()
        let viewModel = HabitOverviewViewModel(habit: habit, errorHandler: errorHandler, dateUtils: dateUtils)
        let initialYear = viewModel.selectedYear
        
        viewModel.navigateYear(forward: false)
        
        XCTAssertEqual(viewModel.selectedYear, initialYear - 1)
    }
    
    // MARK: - Streak Info Tests
    
    func testGetStreakInfo_ReturnsCorrectStreaks() {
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
        
        let viewModel = HabitOverviewViewModel(habit: habit, errorHandler: errorHandler, dateUtils: dateUtils)
        let streakInfo = viewModel.getStreakInfo()
        
        XCTAssertEqual(streakInfo.currentStreak, 2, "Current streak should be 2.")
        XCTAssertEqual(streakInfo.longestStreak, 5, "Longest streak should be 5.")
    }
    
    // MARK: - Helper Methods
    
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false,
        creationDate: Date = Date()
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: {
                if case .multipleTimesPerDay(let count) = type {
                    return count
                }
                return 1
            }(),
            allowsNote: allowsNote,
            creationDate: creationDate
        )
        modelContext.insert(habit)
        return habit
    }
}
