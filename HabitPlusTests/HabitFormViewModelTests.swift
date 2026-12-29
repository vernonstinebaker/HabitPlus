import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("HabitFormViewModel Tests")
@MainActor
struct HabitFormViewModelTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Initializes cleanly for creating a new habit")
    func initForNewHabit() {
        let viewModel = HabitFormViewModel(startDate: Date())
        #expect(!viewModel.isEditing)
        #expect(viewModel.name.isEmpty)
        #expect(!viewModel.isValid)
    }

    @Test("Initializes from existing habit for editing")
    func initForEditingHabit() {
        let habit = makeHabit(name: "Existing Habit", type: .multipleTimesPerDay(count: 5))
        let viewModel = HabitFormViewModel(habit: habit)

        #expect(viewModel.isEditing)
        #expect(viewModel.name == "Existing Habit")
        #expect(viewModel.isMultiplePerDay)
        #expect(viewModel.targetCount == 5)
        #expect(viewModel.isValid)
    }

    @Test("Rejects blank names and empty day selections")
    func validationRejectsBlankAndEmptyDays() {
        let viewModel = HabitFormViewModel()
        viewModel.name = "   "
        #expect(!viewModel.isValid)

        viewModel.name = "Valid Name"
        viewModel.selectedDays = .none
        #expect(!viewModel.isValid)

        viewModel.selectedDays = .weekdays
        #expect(viewModel.isValid)
    }

    @Test("Saves new habit and updates existing habit")
    func saveCreatesAndUpdates() throws {
        let creator = HabitFormViewModel()
        creator.name = "  New Habit  "
        creator.desc = "  New Desc  "
        creator.isMultiplePerDay = true
        creator.targetCount = 3
        creator.save(modelContext: modelContext)

        let saved = try #require(try modelContext.fetch(FetchDescriptor<Habit>()).first)
        #expect(saved.name == "New Habit")
        #expect(saved.desc == "New Desc")
        #expect(saved.type == .multipleTimesPerDay(count: 3))

        let editor = HabitFormViewModel(habit: saved)
        editor.name = "Updated Name"
        editor.isMultiplePerDay = false
        editor.save(modelContext: modelContext)

        #expect(saved.name == "Updated Name")
        #expect(saved.type == .oncePerDay)
    }

    @Test("Saves new habit with specific start date")
    func saveWithSpecificStartDate() throws {
        let specificDate = try #require(Calendar.current.date(byAdding: .day, value: -10, to: Date()))
        let viewModel = HabitFormViewModel(startDate: specificDate)
        viewModel.name = "Dated Habit"
        viewModel.save(modelContext: modelContext)

        let saved = try #require(try modelContext.fetch(FetchDescriptor<Habit>()).first)
        #expect(Calendar.current.isDate(saved.creationDate, inSameDayAs: specificDate))
    }

    private func makeHabit(name: String, type: HabitType = .oncePerDay) -> Habit {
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
