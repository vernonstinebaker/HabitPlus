import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

@MainActor
final class CalendarHabitListViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!

    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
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

    func testInitialization() {
        let habit = createTestHabit()
        let selectedDate = Date()
        
        let viewModel = CalendarHabitListViewModel(
            habits: [habit],
            selectedDate: selectedDate,
            errorHandler: errorHandler
        )
        
        XCTAssertEqual(viewModel.habits.count, 1)
        XCTAssertEqual(viewModel.habits.first, habit)
        XCTAssertEqual(viewModel.selectedDate, selectedDate)
        XCTAssertNotNil(viewModel.errorHandler)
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
