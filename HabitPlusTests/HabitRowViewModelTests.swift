import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitRowViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        errorHandler = ErrorHandler()
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        errorHandler = nil
    }
    
    func testToggleCompletion() throws {
        let habit = createTestHabit()
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext, errorHandler: errorHandler)
        
        XCTAssertFalse(viewModel.isCompletedForToday)
        
        viewModel.toggleCompletion()
        XCTAssertTrue(viewModel.isCompletedForToday)
        
        viewModel.toggleCompletion()
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    func testIncrementCompletion() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext, errorHandler: errorHandler)
        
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
    
    func testDecrementCompletion() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext, errorHandler: errorHandler)
        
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
    
    func testDeleteHabit() throws {
        let habit = createTestHabit()
        let today = Date()
        let viewModel = HabitRowViewModel(habit: habit, date: today, modelContext: modelContext, errorHandler: errorHandler)
        
        viewModel.deleteHabit()
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(fetchDescriptor)
        XCTAssertTrue(habits.isEmpty)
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