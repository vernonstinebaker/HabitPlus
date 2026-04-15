@testable import HabitPlus
import SwiftData
import SwiftUI
import XCTest

@MainActor
final class MonthGridViewModelTests: XCTestCase {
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

    @MainActor
    func testMonthName() {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(
            habit: habit, year: 2023, month: 12,
            errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel.monthName, "December")
    }

    @MainActor
    func testDayForWeekAndWeekday() {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(
            habit: habit, year: 2023, month: 12,
            errorHandler: errorHandler, dateUtils: dateUtils)

        // Use fixed, known values for December 2023, assuming Sunday is weekday 1
        // December 1, 2023 is a Friday (weekday 6)
        XCTAssertEqual(
            viewModel.dayForWeekAndWeekday(week: 0, weekday: 5), 1,
            "December 1st should be at week 0, weekday 5 (Friday)")

        // December 31, 2023 is a Sunday (weekday 1)
        XCTAssertEqual(
            viewModel.dayForWeekAndWeekday(week: 5, weekday: 0), 31,
            "December 31st should be at week 5, weekday 0 (Sunday)")

        // Check a day in the middle
        XCTAssertEqual(
            viewModel.dayForWeekAndWeekday(week: 2, weekday: 3), 13,
            "December 13th should be at week 2, weekday 3 (Wednesday)")

        // Check for a day that doesn't exist
        XCTAssertNil(viewModel.dayForWeekAndWeekday(week: 0, weekday: 0), "This cell should be empty")
    }

    @MainActor
    func testDaysInMonth() {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(
            habit: habit, year: 2023, month: 2,
            errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel.daysInMonth, 28)

        let viewModel2 = MonthGridViewModel(
            habit: habit, year: 2024, month: 2,
            errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel2.daysInMonth, 29)
    }

    @MainActor
    func testCompletionPercentage() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(
            habit: habit, year: 2023, month: 12,
            errorHandler: errorHandler, dateUtils: dateUtils)

        let date = try XCTUnwrap(dateUtils.dateFromComponents(year: 2023, month: 12, day: 1))
        habit.addCompletion(date: date)

        XCTAssertEqual(viewModel.completionPercentage(for: 1), 1.0)
        XCTAssertEqual(viewModel.completionPercentage(for: 2), 0.0)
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
