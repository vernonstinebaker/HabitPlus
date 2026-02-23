import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitRowViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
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
    
    func testInitialization() {
        let habit = createTestHabit()
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        XCTAssertEqual(viewModel.habit, habit)
        XCTAssertEqual(viewModel.date, date)
        XCTAssertEqual(viewModel.completedCount, 0)
        XCTAssertFalse(viewModel.isCompletedForToday)
        XCTAssertFalse(viewModel.isFutureDate)
    }
    
    func testToggleCompletion() {
        let habit = createTestHabit()
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Toggle completion on
        viewModel.toggleCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        XCTAssertTrue(viewModel.isCompletedForToday)
        
        // Toggle completion off
        viewModel.toggleCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    func testIncrementCompletion() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Increment completion
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        
        // Increment again
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 2)
        
        // Increment to max
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 3)
        
        // Cannot increment beyond max
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 3)
    }
    
    func testDecrementCompletion() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Add completions
        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 3)
        
        // Decrement completion
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 2)
        
        // Decrement again
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        
        // Decrement to zero
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
        
        // Cannot decrement below zero
        viewModel.decrementCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
    }
    
    func testDeleteHabit() {
        let habit = createTestHabit()
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Delete habit
        viewModel.deleteHabit()
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        XCTAssertEqual(habits?.count, 0)
    }
    
    func testIsFutureDate() {
        let habit = createTestHabit()
        let futureDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: futureDate,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        XCTAssertTrue(viewModel.isFutureDate)
        
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let viewModelPast = HabitRowViewModel(
            habit: habit,
            date: pastDate,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        XCTAssertFalse(viewModelPast.isFutureDate)
    }
    
    func testUpdateState() {
        let habit = createTestHabit()
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Add a completion entry
        let entry = HabitEntry(date: date, completed: true)
        habit.completion.append(entry)
        viewModel.updateState()
        
        XCTAssertEqual(viewModel.completedCount, 1)
        XCTAssertTrue(viewModel.isCompletedForToday)
        
        // Remove the completion entry
        habit.completion.removeAll()
        viewModel.updateState()
        
        XCTAssertEqual(viewModel.completedCount, 0)
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    func testToggleCompletionForMultipleTimesPerDay() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Toggle completion on
        viewModel.toggleCompletion()
        XCTAssertEqual(viewModel.completedCount, 1)
        XCTAssertTrue(viewModel.isCompletedForToday)
        
        // Toggle completion off
        viewModel.toggleCompletion()
        XCTAssertEqual(viewModel.completedCount, 0)
        XCTAssertFalse(viewModel.isCompletedForToday)
    }
    
    func testDeleteHabitWithMultipleHabits() {
        let habit1 = createTestHabit(name: "Habit 1")
        let _ = createTestHabit(name: "Habit 2")

        let date = Date()
        let viewModel = HabitRowViewModel(
            habit: habit1,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Delete habit1
        viewModel.deleteHabit()
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        XCTAssertEqual(habits?.count, 1)
        XCTAssertEqual(habits?.first?.name, "Habit 2")
    }
    
    func testHabitNotCreatedYet() {
        let futureCreationDate = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        let habit = createTestHabit(creationDate: futureCreationDate)
        let dateBeforeCreation = Calendar.current.date(byAdding: .day, value: -1, to: futureCreationDate)!
        
        let viewModel = HabitRowViewModel(
            habit: habit,
            date: dateBeforeCreation,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        XCTAssertTrue(viewModel.isFutureDate, "A date before the habit's creation should be considered a future date for that habit.")
    }
    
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
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        modelContext.insert(habit)
        return habit
    }
}
