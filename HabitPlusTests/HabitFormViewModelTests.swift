import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitFormViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - Initialization Tests

    func testInitialization_ForNewHabit() {
        let startDate = Date()
        let viewModel = HabitFormViewModel(startDate: startDate)
        
        XCTAssertFalse(viewModel.isEditing)
        XCTAssertTrue(viewModel.name.isEmpty)
        XCTAssertFalse(viewModel.isValid)
    }

    func testInitialization_ForEditingHabit() {
        let habit = createTestHabit(name: "Existing Habit", type: .multipleTimesPerDay(count: 5))
        let viewModel = HabitFormViewModel(habit: habit)
        
        XCTAssertTrue(viewModel.isEditing)
        XCTAssertEqual(viewModel.name, "Existing Habit")
        XCTAssertTrue(viewModel.isMultiplePerDay)
        XCTAssertEqual(viewModel.targetCount, 5)
        XCTAssertTrue(viewModel.isValid)
    }

    // MARK: - Validation Tests

    func testIsValid_WithEmptyName() {
        let viewModel = HabitFormViewModel()
        viewModel.name = "   "
        XCTAssertFalse(viewModel.isValid, "isValid should be false for a name with only whitespace.")
    }

    func testIsValid_WithValidName() {
        let viewModel = HabitFormViewModel()
        viewModel.name = "Valid Name"
        XCTAssertTrue(viewModel.isValid)
    }

    // MARK: - Save Logic Tests

    func testSave_CreatesNewHabit() {
        let viewModel = HabitFormViewModel()
        viewModel.name = "New Habit"
        viewModel.desc = "New Desc"
        viewModel.isMultiplePerDay = true
        viewModel.targetCount = 3
        
        viewModel.save(modelContext: modelContext)
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        
        XCTAssertEqual(habits?.count, 1)
        let savedHabit = habits?.first
        XCTAssertEqual(savedHabit?.name, "New Habit")
        XCTAssertEqual(savedHabit?.desc, "New Desc")
        
        if case let .multipleTimesPerDay(count) = savedHabit?.type {
            XCTAssertEqual(count, 3)
        } else {
            XCTFail("Habit type was not saved correctly.")
        }
    }

    func testSave_UpdatesExistingHabit() {
        let habit = createTestHabit(name: "Old Name")
        let viewModel = HabitFormViewModel(habit: habit)
        
        viewModel.name = "Updated Name"
        viewModel.isMultiplePerDay = false
        
        viewModel.save(modelContext: modelContext)
        
        XCTAssertEqual(habit.name, "Updated Name")
        XCTAssertEqual(habit.type, .oncePerDay)
    }
    
    func testSave_WithSpecificStartDate() {
        let specificDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        let viewModel = HabitFormViewModel(startDate: specificDate)
        viewModel.name = "Dated Habit"
        
        viewModel.save(modelContext: modelContext)
        
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try? modelContext.fetch(fetchDescriptor)
        let savedHabit = habits?.first
        
        XCTAssertNotNil(savedHabit)
        XCTAssertTrue(Calendar.current.isDate(savedHabit!.creationDate, inSameDayAs: specificDate))
    }

    // MARK: - Helper
    
    private func createTestHabit(
        name: String = "Test Habit",
        type: HabitType = .oncePerDay
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: "Desc",
            color: .blue,
            type: type,
            targetPerDay: 1,
            allowsNote: false
        )
        modelContext.insert(habit)
        return habit
    }
}
