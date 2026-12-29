import Foundation
@testable import HabitPlus
import Testing

@Suite("Habit Form Validation Tests")
struct HabitFormValidationTests {
    @Test("DaySelection.none is never scheduled on any weekday")
    func noDaysNeverScheduled() throws {
        let monday = try #require(Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1)))
        let friday = try #require(Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 5)))

        #expect(!DaySelection.none.contains(monday))
        #expect(!DaySelection.none.contains(friday))
        #expect(DaySelection.none.isEmpty)
    }

    @Test("DaySelection toggle adds and removes individual days cleanly")
    func toggleAddsAndRemoves() {
        var days: DaySelection = .none
        days.toggle(.monday)
        #expect(days.contains(.monday))
        #expect(days.count == 1)

        days.toggle(.wednesday)
        days.toggle(.friday)
        #expect(days.count == 3)
        #expect(!days.contains(.tuesday))

        days.toggle(.monday)
        days.toggle(.wednesday)
        days.toggle(.friday)
        #expect(days == .none)
    }

    @Test("Weekdays and all presets have accurate day counts")
    func presetCounts() {
        #expect(DaySelection.all.count == 7)
        #expect(DaySelection.weekdays.count == 5)
        #expect(DaySelection.weekdays.contains(.monday))
        #expect(DaySelection.weekdays.contains(.friday))
        #expect(!DaySelection.weekdays.contains(.saturday))
        #expect(!DaySelection.weekdays.contains(.sunday))
    }
}
