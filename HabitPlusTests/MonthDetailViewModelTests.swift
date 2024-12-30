import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class MonthDetailViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var habit: Habit!
    var viewModel: MonthDetailViewModel!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        
        habit = createTestHabit()
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        viewModel = MonthDetailViewModel(habit: habit, year: currentYear, month: currentMonth)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        habit = nil
        viewModel = nil
    }
    
    func testInitialState() {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        XCTAssertEqual(viewModel.selectedYear, currentYear)
        XCTAssertEqual(viewModel.selectedMonth, currentMonth)
    }
    
    func testNavigateMonthForward() {
        let initialMonth = viewModel.selectedMonth
        viewModel.navigateMonth(forward: true)
        XCTAssertEqual(viewModel.selectedMonth, initialMonth + 1)
    }
    
    func testNavigateMonthBackward() {
        let initialMonth = viewModel.selectedMonth
        viewModel.navigateMonth(forward: false)
        XCTAssertEqual(viewModel.selectedMonth, initialMonth - 1)
    }
    
    func testGetCompletedDays() {
        let completedDays = viewModel.getCompletedDays()
        XCTAssertTrue(completedDays.isEmpty)
    }
    
    func testGetCompletedDaysWithCompletions() {
        let today = Date()
        habit.addCompletion(date: today)
        
        let completedDays = viewModel.getCompletedDays()
        XCTAssertEqual(completedDays.count, 1)
    }
    
    func testGetMaxSequence() {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        let maxSequence = viewModel.getMaxSequence(from: [yesterday, today])
        XCTAssertEqual(maxSequence, 2)
    }
    
    func testMonthYearString() {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let expectedString = formatter.string(from: date)
        XCTAssertEqual(viewModel.monthYearString, expectedString)
    }
    
    func testFirstWeekdayOffset() {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        XCTAssertEqual(viewModel.firstWeekdayOffset, firstWeekday - 1)
    }
    
    func testDaysInMonth() {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let daysInMonth = calendar.range(of: .day, in: .month, for: date)?.count ?? 0
        XCTAssertEqual(viewModel.daysInMonth, daysInMonth)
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