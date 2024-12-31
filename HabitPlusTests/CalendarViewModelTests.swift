import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class CalendarViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var viewModel: CalendarViewModel!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        
        errorHandler = ErrorHandler()
        dateUtils = DateUtils.shared
        viewModel = CalendarViewModel(errorHandler: errorHandler, dateUtils: dateUtils)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        viewModel = nil
        errorHandler = nil
        dateUtils = nil
    }
    
    // MARK: - Initialization Tests
    func testInitialization() {
        XCTAssertEqual(viewModel.selectedDate, dateUtils.startOfDay(for: .now))
        XCTAssertNil(viewModel.selectedStartDate)
        XCTAssertFalse(viewModel.showingAddHabit)
    }
    
    // MARK: - Date Handling Tests
    func testHandleLongPress() {
        let testDate = Date()
        viewModel.handleLongPress(testDate)
        
        XCTAssertEqual(viewModel.selectedDate, testDate)
        XCTAssertEqual(viewModel.selectedStartDate, testDate)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    func testHandleLongPressOnFutureDate() {
        let futureDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        viewModel.handleLongPress(futureDate)
        
        XCTAssertEqual(viewModel.selectedDate, futureDate)
        XCTAssertEqual(viewModel.selectedStartDate, futureDate)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    func testHandleLongPressOnPastDate() {
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        viewModel.handleLongPress(pastDate)
        
        XCTAssertEqual(viewModel.selectedDate, pastDate)
        XCTAssertEqual(viewModel.selectedStartDate, pastDate)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    // MARK: - Filtered Habits Tests
    func testFilteredHabits() {
        let habit1 = createTestHabit(creationDate: Date())
        let habit2 = createTestHabit(creationDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        let habit3 = createTestHabit(creationDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
        
        let habits = [habit1, habit2, habit3]
        let filteredHabits = viewModel.filteredHabits(for: habits)
        
        XCTAssertEqual(filteredHabits.count, 2)
        XCTAssertTrue(filteredHabits.contains(habit1))
        XCTAssertTrue(filteredHabits.contains(habit2))
        XCTAssertFalse(filteredHabits.contains(habit3))
    }
    
    func testFilteredHabitsWithEmptyList() {
        let habits: [Habit] = []
        let filteredHabits = viewModel.filteredHabits(for: habits)
        
        XCTAssertTrue(filteredHabits.isEmpty)
    }
    
    func testFilteredHabitsWithFutureHabits() {
        let habit = createTestHabit(creationDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
        let filteredHabits = viewModel.filteredHabits(for: [habit])
        
        XCTAssertTrue(filteredHabits.isEmpty)
    }
    
    func testFilteredHabitsWithPastHabits() {
        let habit = createTestHabit(creationDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        let filteredHabits = viewModel.filteredHabits(for: [habit])
        
        XCTAssertEqual(filteredHabits.count, 1)
        XCTAssertTrue(filteredHabits.contains(habit))
    }
    
    // MARK: - Edge Cases
    func testHandleLongPressOnDistantPast() {
        let distantPast = Date.distantPast
        viewModel.handleLongPress(distantPast)
        
        XCTAssertEqual(viewModel.selectedDate, distantPast)
        XCTAssertEqual(viewModel.selectedStartDate, distantPast)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    func testHandleLongPressOnDistantFuture() {
        let distantFuture = Date.distantFuture
        viewModel.handleLongPress(distantFuture)
        
        XCTAssertEqual(viewModel.selectedDate, distantFuture)
        XCTAssertEqual(viewModel.selectedStartDate, distantFuture)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    func testFilteredHabitsWithDistantPastHabit() {
        let habit = createTestHabit(creationDate: Date.distantPast)
        let filteredHabits = viewModel.filteredHabits(for: [habit])
        
        XCTAssertEqual(filteredHabits.count, 1)
        XCTAssertTrue(filteredHabits.contains(habit))
    }
    
    func testFilteredHabitsWithDistantFutureHabit() {
        let habit = createTestHabit(creationDate: Date.distantFuture)
        let filteredHabits = viewModel.filteredHabits(for: [habit])
        
        XCTAssertTrue(filteredHabits.isEmpty)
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
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        return habit
    }
}
