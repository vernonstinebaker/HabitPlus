import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class MonthDetailViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var habit: Habit!
    var viewModel: MonthDetailViewModel!
    var errorHandler: ErrorHandler!
    var dateUtils: DateUtils!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        
        habit = createTestHabit()
        errorHandler = ErrorHandler()
        dateUtils = DateUtils.shared
        
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        
        viewModel = await MonthDetailViewModel(
            habit: habit,
            year: currentYear,
            month: currentMonth,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        habit = nil
        viewModel = nil
        errorHandler = nil
        dateUtils = nil
    }
    
    @MainActor
    func testInitialState() {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        XCTAssertEqual(viewModel.selectedYear, currentYear)
        XCTAssertEqual(viewModel.selectedMonth, currentMonth)
    }
    
    @MainActor
    func testNavigateMonthForward() {
        // Ensure the ViewModel is properly initialized
        let habit = createTestHabit()
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: currentYear,
            month: currentMonth,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Capture the initial month
        let initialMonth = viewModel.selectedMonth
        
        // Navigate forward
        viewModel.navigateMonth(forward: true)
        
        // Handle month wrap-around (December -> January)
        let expectedMonth = initialMonth == 12 ? 1 : initialMonth + 1
        
        // Assert the month has incremented or wrapped around
        XCTAssertEqual(viewModel.selectedMonth, expectedMonth)
    }
    
    @MainActor
    func testNavigateMonthForwardFromDecember() {
        // Initialize ViewModel with December
        let habit = createTestHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2023,
            month: 12,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        // Navigate forward
        viewModel.navigateMonth(forward: true)
        
        // Assert the month is January and the year has incremented
        XCTAssertEqual(viewModel.selectedMonth, 1)
        XCTAssertEqual(viewModel.selectedYear, 2024)
    }
    
    @MainActor
    func testNavigateMonthBackward() {
        let initialMonth = viewModel.selectedMonth
        viewModel.navigateMonth(forward: false)
        XCTAssertEqual(viewModel.selectedMonth, initialMonth - 1)
    }
    
    @MainActor
    func testGetCompletedDays() {
        let completedDays = viewModel.getCompletedDays()
        XCTAssertTrue(completedDays.isEmpty)
    }
    
    @MainActor
    func testGetCompletedDaysWithCompletions() {
        let today = Date()
        habit.addCompletion(date: today)
        
        let completedDays = viewModel.getCompletedDays()
        XCTAssertEqual(completedDays.count, 1)
    }
    
    @MainActor
    func testGetMaxSequence() {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        let maxSequence = viewModel.getMaxSequence(from: [yesterday, today])
        XCTAssertEqual(maxSequence, 2)
    }
    
    @MainActor
    func testMonthYearString() {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let expectedString = formatter.string(from: date)
        XCTAssertEqual(viewModel.monthYearString, expectedString)
    }
    
    @MainActor
    func testFirstWeekdayOffset() {
        let calendar = Calendar.current
        let dateComponents = DateComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        XCTAssertEqual(viewModel.firstWeekdayOffset, firstWeekday - 1)
    }
    
    @MainActor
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
