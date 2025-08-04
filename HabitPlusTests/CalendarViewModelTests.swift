import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

@MainActor
final class CalendarViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    var viewModel: CalendarViewModel!
    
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
        errorHandler = nil
        dateUtils = nil
        viewModel = nil
    }
    
    // MARK: - Initialization Tests
    
    func testInitialization_SetsSelectedDateToToday() {
        XCTAssertTrue(Calendar.current.isDateInToday(viewModel.selectedDate))
        XCTAssertNil(viewModel.selectedStartDate)
        XCTAssertFalse(viewModel.showingAddHabit)
    }
    
    // MARK: - Date Handling Tests
    
    func testHandleLongPress_SetsSelectedDateAndShowsAddHabit() {
        let testDate = dateUtils.dateFromComponents(year: 2025, month: 1, day: 15)!
        viewModel.handleLongPress(testDate)
        
        XCTAssertEqual(viewModel.selectedDate, testDate)
        XCTAssertEqual(viewModel.selectedStartDate, testDate)
        XCTAssertTrue(viewModel.showingAddHabit)
    }
    
    // MARK: - Filtered Habits Tests
    
    func testFilteredHabits_ShowsOnlyHabitsCreatedOnOrBeforeSelectedDate() {
        let today = viewModel.selectedDate
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        let habit1 = createTestHabit(creationDate: today)
        let habit2 = createTestHabit(creationDate: yesterday)
        let habit3 = createTestHabit(creationDate: tomorrow) // Future habit
        
        let allHabits = [habit1, habit2, habit3]
        let filteredHabits = viewModel.filteredHabits(for: allHabits)
        
        XCTAssertEqual(filteredHabits.count, 2, "Should not include habits created after the selected date.")
        XCTAssertTrue(filteredHabits.contains(habit1))
        XCTAssertTrue(filteredHabits.contains(habit2))
        XCTAssertFalse(filteredHabits.contains(habit3))
    }
    
    func testFilteredHabits_WithEmptyList_ReturnsEmptyList() {
        let habits: [Habit] = []
        let filteredHabits = viewModel.filteredHabits(for: habits)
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
    
    private func dateFrom(year: Int, month: Int, day: Int) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
