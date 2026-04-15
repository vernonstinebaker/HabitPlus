@testable import HabitPlus
import SwiftData
import SwiftUI
import XCTest

@MainActor
final class MonthDetailViewModelTests: XCTestCase {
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

    // MARK: - Navigation Tests

    func testNavigateMonth_Forward() {
        let habit = createTestHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2025, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        viewModel.navigateMonth(forward: true)

        XCTAssertEqual(viewModel.selectedYear, 2025)
        XCTAssertEqual(viewModel.selectedMonth, 2)
    }

    func testNavigateMonth_Backward() {
        let habit = createTestHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2025, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        viewModel.navigateMonth(forward: false)

        XCTAssertEqual(viewModel.selectedYear, 2024)
        XCTAssertEqual(viewModel.selectedMonth, 12)
    }

    func testNavigateMonth_ForwardAcrossYear() {
        let habit = createTestHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2024, month: 12,
            errorHandler: errorHandler, dateUtils: dateUtils)

        viewModel.navigateMonth(forward: true)

        XCTAssertEqual(viewModel.selectedYear, 2025)
        XCTAssertEqual(viewModel.selectedMonth, 1)
    }

    // MARK: - Toggle Completion Tests

    func testToggleCompletion_OncePerDay() {
        let habit = createTestHabit(type: .oncePerDay)
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2025, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        // Toggle on
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 1)
        let targetDate = dateFrom(year: 2025, month: 1, day: 15)
        XCTAssertTrue(habit.completion.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: targetDate) }))

        // Toggle off
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 0)
    }

    func testToggleCompletion_MultipleTimesPerDay() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2025, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        // Tap 1
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 1)

        // Tap 2
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 2)

        // Tap 3
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 3)

        // Tap 4 (wraps to 0)
        viewModel.toggleCompletion(for: 15)
        XCTAssertEqual(habit.completion.count, 0)
    }

    func testToggleCompletion_FutureDate() {
        let habit = createTestHabit()
        // Assuming the test runs before 2099
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2099, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        viewModel.toggleCompletion(for: 1)

        XCTAssertEqual(habit.completion.count, 0, "Should not be able to toggle completion for a future date.")
    }

    // MARK: - Statistics Tests

    func testStatistics_AreCorrect() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2))
        let viewModel = MonthDetailViewModel(
            habit: habit, year: 2025, month: 1,
            errorHandler: errorHandler, dateUtils: dateUtils)

        // Jan 1-5: 2/2 completions
        for day in 1 ... 5 {
            let date = dateFrom(year: 2025, month: 1, day: day)
            habit.addCompletion(date: date); habit.addCompletion(date: date)
        }

        // Jan 10: 1/2 completion
        habit.addCompletion(date: dateFrom(year: 2025, month: 1, day: 10))

        // Dec 31, 2024: 2/2 completion (to test streak spanning months)
        let prevDate = dateFrom(year: 2024, month: 12, day: 31)
        habit.addCompletion(date: prevDate); habit.addCompletion(date: prevDate)

        XCTAssertEqual(
            viewModel.getCompletedDays().count, 5,
            "Should only count fully completed days in the current month.")
        XCTAssertEqual(viewModel.maxStreak, 6, "Max streak should include days from previous months.")
        XCTAssertEqual(viewModel.currentStreak, 0, "Current streak should be 0 as today is not completed.")
    }

    // MARK: - Test Helper

    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: {
                if case let .multipleTimesPerDay(count) = type {
                    return count
                }
                return 1
            }(),
            allowsNote: allowsNote
        )
        modelContext.insert(habit)
        return habit
    }

    private func dateFrom(year: Int, month: Int, day: Int) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
