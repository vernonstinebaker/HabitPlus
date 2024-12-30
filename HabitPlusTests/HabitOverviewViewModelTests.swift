import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitOverviewViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var habit: Habit!
    var viewModel: HabitOverviewViewModel!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        
        habit = createTestHabit()
        viewModel = HabitOverviewViewModel(habit: habit)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        habit = nil
        viewModel = nil
    }
    
    func testInitialState() {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        XCTAssertEqual(viewModel.selectedYear, currentYear)
    }
    
    func testNavigateYearForward() {
        let initialYear = viewModel.selectedYear
        viewModel.navigateYear(forward: true)
        XCTAssertEqual(viewModel.selectedYear, initialYear + 1)
    }
    
    func testNavigateYearBackward() {
        let initialYear = viewModel.selectedYear
        viewModel.navigateYear(forward: false)
        XCTAssertEqual(viewModel.selectedYear, initialYear - 1)
    }
    
    func testGetStreakInfo() {
        let streakInfo = viewModel.getStreakInfo()
        XCTAssertEqual(streakInfo.currentStreak, 0)
        XCTAssertEqual(streakInfo.longestStreak, 0)
    }
    
    func testGetStreakInfoWithCompletions() {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        let streakInfo = viewModel.getStreakInfo()
        XCTAssertEqual(streakInfo.currentStreak, 2)
        XCTAssertEqual(streakInfo.longestStreak, 2)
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
        return habit
    }
}