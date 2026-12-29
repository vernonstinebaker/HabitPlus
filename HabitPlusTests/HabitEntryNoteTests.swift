import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("Habit Entry Note Tests")
@MainActor
struct HabitEntryNoteTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Entry stores optional note values accurately")
    func entryInitializationWithNote() {
        let date = Date()
        let withNote = HabitEntry(date: date, note: "Great workout today!")
        let withoutNote = HabitEntry(date: date)
        let nilNote = HabitEntry(date: date, note: nil)
        let emptyNote = HabitEntry(date: date, note: "")

        #expect(withNote.note == "Great workout today!")
        #expect(withoutNote.note == nil)
        #expect(nilNote.note == nil)
        #expect(emptyNote.note == "")
    }

    @Test("Multiple completions preserve individual notes in order")
    func multipleCompletionsWithNotes() {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 3), allowsNote: true)
        let date = Date()

        habit.addCompletion(date: date, note: "First")
        habit.addCompletion(date: date, note: "Second")
        habit.addCompletion(date: date, note: "Third")

        #expect(habit.completion.count == 3)
        #expect(habit.completion.map(\.note) == ["First", "Second", "Third"])
    }

    @Test("Special characters, emoji, and long notes persist in SwiftData")
    func specialCharactersAndLongNotesPersist() throws {
        let habit = makeHabit(allowsNote: true)
        let specialNote = "Completed with emojis & accents: cafe\u{0301} — " + String(repeating: "A", count: 500)
        habit.addCompletion(date: Date(), note: specialNote)
        try modelContext.save()

        let fetched = try modelContext.fetch(FetchDescriptor<Habit>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.completion.first?.note == specialNote)
    }

    @Test("Once-per-day ignores duplicate completions on same day")
    func oncePerDayPreventsDuplicateNoteOverwrite() {
        let habit = makeHabit(type: .oncePerDay, allowsNote: true)
        let date = Date()

        habit.addCompletion(date: date, note: "First")
        habit.addCompletion(date: date, note: "Second")

        #expect(habit.completion.count == 1)
        #expect(habit.completion.first?.note == "First")
    }

    private func makeHabit(
        name: String = "Test Habit",
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: "Test Description",
            color: .blue,
            type: type,
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        modelContext.insert(habit)
        return habit
    }
}
