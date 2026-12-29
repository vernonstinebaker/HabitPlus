import Foundation
@testable import HabitPlus
import SwiftData
import Testing

@Suite("Habit Duplicate Name Tests")
@MainActor
struct HabitDuplicateNameTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Detects duplicate names case-insensitively with whitespace trimming")
    func detectsCaseInsensitiveTrimmedDuplicate() throws {
        let existing = makeHabit(name: "morning exercise")
        modelContext.insert(existing)
        try modelContext.save()

        let vm = HabitFormViewModel()
        vm.name = "  MORNING EXERCISE  "
        #expect(vm.hasDuplicateName(in: [existing]))
        #expect(!vm.isValid(existingHabits: [existing]))

        vm.name = "Evening Exercise"
        #expect(!vm.hasDuplicateName(in: [existing]))
        #expect(vm.isValid(existingHabits: [existing]))
    }

    @Test("Edit mode excludes the habit being edited from duplicate detection")
    func editModeExcludesSelf() throws {
        let habit = makeHabit(name: "Morning Exercise")
        let other = makeHabit(name: "Reading")
        modelContext.insert(habit)
        modelContext.insert(other)
        try modelContext.save()

        let vm = HabitFormViewModel(habit: habit)
        vm.name = "morning exercise"
        #expect(!vm.hasDuplicateName(in: [habit, other]))
        #expect(vm.isValid(existingHabits: [habit, other]))

        vm.name = "reading"
        #expect(vm.hasDuplicateName(in: [habit, other]))
        #expect(!vm.isValid(existingHabits: [habit, other]))
    }

    private func makeHabit(name: String) -> Habit {
        Habit(
            name: name,
            desc: "Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false
        )
    }
}
