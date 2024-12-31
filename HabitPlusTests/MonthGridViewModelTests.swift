import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class MonthGridViewModelTests: XCTestCase {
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
    
    @MainActor
    func testMonthName() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12)
        XCTAssertEqual(viewModel.monthName, "December")
    }
    
    @MainActor
    func testDayForWeekAndWeekday() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12)
        
        // December 2023 starts on a Friday (weekday 5)
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: 0, weekday: 5), 1) // First day
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: 4, weekday: 7), 31) // Last day
        XCTAssertNil(viewModel.dayForWeekAndWeekday(week: 5, weekday: 1)) // Out of range
        
        // Additional test cases
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: 0, weekday: 6), 2)
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: 0, weekday: 7), 3)
        XCTAssertEqual(viewModel.dayForWeekAndWeekday(week: 4, weekday: 6), 30)
        XCTAssertNil(viewModel.dayForWeekAndWeekday(week: 5, weekday: 2)) // Out of range
    }
    
    @MainActor
    func testDaysInMonth() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 2)
        XCTAssertEqual(viewModel.daysInMonth, 28) // February 2023
        
        let viewModel2 = MonthGridViewModel(habit: habit, year: 2024, month: 2)
        XCTAssertEqual(viewModel2.daysInMonth, 29) // February 2024 (leap year)
    }
    
    @MainActor
    func testCompletionPercentage() throws {
        let habit = createTestHabit()
        let viewModel = MonthGridViewModel(habit: habit, year: 2023, month: 12)
        
        let date = Calendar.current.date(from: DateComponents(year: 2023, month: 12, day: 1))!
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
