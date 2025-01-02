import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitOverviewViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var habit: Habit!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        
        habit = createTestHabit()
        errorHandler = ErrorHandler()
        dateUtils = DateUtils.shared
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        habit = nil
        errorHandler = nil
        dateUtils = nil
    }
    
    @MainActor
    func testInitialization() {
        let viewModel = HabitOverviewViewModel(
            habit: habit,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        XCTAssertEqual(viewModel.habit, habit)
        XCTAssertEqual(viewModel.selectedYear, dateUtils.calendar.component(.year, from: Date()))
    }
    
    @MainActor
    func testNavigateYearForward() {
        let viewModel = HabitOverviewViewModel(
            habit: habit,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        let initialYear = viewModel.selectedYear
        viewModel.navigateYear(forward: true)
        
        XCTAssertEqual(viewModel.selectedYear, initialYear + 1)
    }
    
    @MainActor
    func testNavigateYearBackward() {
        let viewModel = HabitOverviewViewModel(
            habit: habit,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        let initialYear = viewModel.selectedYear
        viewModel.navigateYear(forward: false)
        
        XCTAssertEqual(viewModel.selectedYear, initialYear - 1)
    }
    
    @MainActor
    func testGetStreakInfo() {
        let viewModel = HabitOverviewViewModel(
            habit: habit,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        let streakInfo = viewModel.getStreakInfo()
        XCTAssertEqual(streakInfo.currentStreak, habit.currentStreak)
        XCTAssertEqual(streakInfo.longestStreak, habit.longestStreak)
    }
    
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false,
        creationDate: Date = Date(timeIntervalSinceNow: -86400 * 30)
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        modelContext.insert(habit)
        return habit
    }
}
