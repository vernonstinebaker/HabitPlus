import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitFormViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var errorHandler: ErrorHandler!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self])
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
    
    func testInitializationWithStartDate() {
        let startDate = Date()
        let viewModel = HabitFormViewModel(startDate: startDate, errorHandler: errorHandler)
        
        XCTAssertEqual(viewModel.name, "")
        XCTAssertEqual(viewModel.desc, "")
        XCTAssertEqual(viewModel.color, Color.blue)
        XCTAssertFalse(viewModel.isMultiplePerDay)
        XCTAssertEqual(viewModel.targetCount, 1)
        XCTAssertFalse(viewModel.allowsNote)
        XCTAssertFalse(viewModel.isEditing)
        XCTAssertFalse(viewModel.isValid)
    }
    
    func testInitializationWithHabit() {
        let habit = createTestHabit()
        let viewModel = HabitFormViewModel(habit: habit, errorHandler: errorHandler)
        
        XCTAssertEqual(viewModel.name, habit.name)
        XCTAssertEqual(viewModel.desc, habit.desc)
        XCTAssertEqual(viewModel.color, Color(hex: habit.color))
        XCTAssertFalse(viewModel.isMultiplePerDay)
        XCTAssertEqual(viewModel.targetCount, 1)
        XCTAssertFalse(viewModel.allowsNote)
        XCTAssertTrue(viewModel.isEditing)
        XCTAssertTrue(viewModel.isValid)
    }
    
    func testSaveNewHabit() {
        let viewModel = HabitFormViewModel(startDate: Date(), errorHandler: errorHandler)
        viewModel.name = "Test Habit"
        viewModel.desc = "Test Description"
        viewModel.color = .red
        viewModel.isMultiplePerDay = true
        viewModel.targetCount = 3
        viewModel.allowsNote = true
        
        viewModel.save(modelContext: modelContext)
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        XCTAssertEqual(habits?.count, 1)
        XCTAssertEqual(habits?.first?.name, "Test Habit")
        XCTAssertEqual(habits?.first?.desc, "Test Description")
        XCTAssertEqual(habits?.first?.color, Color.red.toHex())
        XCTAssertEqual(habits?.first?.type, .multipleTimesPerDay(count: 3))
        XCTAssertTrue(habits?.first?.allowsNote ?? false)
    }
    
    func testSaveEditedHabit() {
        let habit = createTestHabit()
        let viewModel = HabitFormViewModel(habit: habit, errorHandler: errorHandler)
        viewModel.name = "Edited Habit"
        viewModel.desc = "Edited Description"
        viewModel.color = .green
        viewModel.isMultiplePerDay = true
        viewModel.targetCount = 2
        viewModel.allowsNote = true
        
        viewModel.save(modelContext: modelContext)
        
        XCTAssertEqual(habit.name, "Edited Habit")
        XCTAssertEqual(habit.desc, "Edited Description")
        XCTAssertEqual(habit.color, Color.green.toHex())
        XCTAssertEqual(habit.type, .multipleTimesPerDay(count: 2))
        XCTAssertTrue(habit.allowsNote)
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
