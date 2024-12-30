import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitRowViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }
    
    // MARK: - Initialization Tests
    func testInitialization() {
        let habit = createTestHabit()
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext)
        
        XCTAssertEqual(viewModel.habit, habit)
        XCTAssertEqual(viewModel.date, today)
        XCTAssertEqual(viewModel.completedCount, 0)
        XCTAssertFalse(viewModel.isCompletedForToday)
        XCTAssertFalse(viewModel.isFutureDate)
    }
    
    // MARK: - Toggle Completion Tests
    func testToggleCompletion() {
        let habit = createTestHabit()
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext)
        
        XCTAssertFalse(viewModel.isCompletedForToday)
        
        viewModel.toggleCompletion()
        XCTAssertTrue(viewModel.isCompletedForToday)
        
        viewModel.toggleCompletion()
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    func testToggleCompletionOnFutureDate() {
        let habit = createTestHabit()
        let futureDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let viewModel = HabitRowViewModel(habit: habit, date: futureDate, modelContext: modelContext)
        
        XCTAssertTrue(viewModel.isFutureDate)
        
        viewModel.toggleCompletion()
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    // MARK: - Increment Completion Tests
    func testIncrementCompletion() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext)
        
        XCTAssertEqual(viewModel.completedCount, 0)
        
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 2)
        
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 3)
        
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 3)
    }
    
    // MARK: - Decrement Completion Tests
    func testDecrementCompletion() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext)
        
        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        
        XCTAssertEqual(viewModel.completedCount, 3)
        
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 2)
        
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
        
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
    }
    
    // MARK: - Delete Habit Tests
    func testDeleteHabit() {
        let habit = createTestHabit()
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext)
        
        viewModel.deleteHabit()
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        XCTAssertTrue(habits?.isEmpty ?? false)
    }
    
    // MARK: - Helper Methods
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
