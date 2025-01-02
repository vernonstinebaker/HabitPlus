import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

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
    func testMonthName() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12, errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel.monthName, "December")
    }
    
    @MainActor
    func testDayForWeekAndWeekday() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12, errorHandler: errorHandler, dateUtils: dateUtils)
        
        let calendar = Calendar.current
        let firstDate = dateUtils.dateFromComponents(year: 2023, month: 12, day: 1)!
        let lastDate = dateUtils.dateFromComponents(year: 2023, month: 12, day: 31)!
        
        let firstWeekOfMonth = calendar.component(.weekOfMonth, from: firstDate) - 1  // Convert to 0-based
        let firstWeekday = calendar.component(.weekday, from: firstDate)
        
        let lastWeekOfMonth = calendar.component(.weekOfMonth, from: lastDate) - 1  // Convert to 0-based
        let lastWeekday = calendar.component(.weekday, from: lastDate)
        
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: firstWeekOfMonth, weekday: firstWeekday), 1)
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: lastWeekOfMonth, weekday: lastWeekday), 31)
        XCTAssertNil(viewModel.dayForWeekAndWeekday(week: lastWeekOfMonth + 1, weekday: 1))
    }
    
    @MainActor
    func testDaysInMonth() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 2, errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel.daysInMonth, 28)
        
        let viewModel2 = MonthGridViewModel(habit: habit, year: 2024, month: 2, errorHandler: errorHandler, dateUtils: dateUtils)
        XCTAssertEqual(viewModel2.daysInMonth, 29)
    }
    
    @MainActor
    func testCompletionPercentage() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12, errorHandler: errorHandler, dateUtils: dateUtils)
        
        let date = dateUtils.dateFromComponents(year: 2023, month: 12, day: 1)!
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
