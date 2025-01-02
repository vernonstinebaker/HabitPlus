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
        try await super.setUp()
        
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
        try await super.tearDown()
        
        modelContainer = nil
        modelContext = nil
        habit = nil
        viewModel = nil
        errorHandler = nil
        dateUtils = nil
    }
    
    @MainActor
    func testNavigateMonthBackward() {
        let habit = createTestHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2024,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        
        viewModel.navigateMonth(forward: false)
        
        XCTAssertEqual(viewModel.selectedMonth, 12)
        XCTAssertEqual(viewModel.selectedYear, 2023)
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
        modelContext.insert(habit)
        return habit
    }
}
