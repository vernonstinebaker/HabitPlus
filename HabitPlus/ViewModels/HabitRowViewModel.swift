import SwiftData
import SwiftUI

@Observable @MainActor
final class HabitRowViewModel {
    var habit: Habit
    private(set) var date: Date

    private(set) var completedCount: Int = 0
    private(set) var isCompletedForToday: Bool = false
    private(set) var isFutureDate: Bool = false

    private let modelContext: ModelContext
    private let errorHandler: ErrorHandler
    private let dateUtils: DateUtils

    init(
        habit: Habit,
        date: Date,
        modelContext: ModelContext,
        errorHandler: ErrorHandler,
        dateUtils: DateUtils
    ) {
        self.habit = habit
        self.date = date
        self.modelContext = modelContext
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
        updateState()
    }

    var habitColor: Color {
        Color(hex: habit.color)
    }

    func updateDate(_ newDate: Date) {
        date = newDate
        updateState()
    }

    func toggleCompletion(withNote note: String? = nil) {
        guard !isFutureDate else { return }

        do {
            if isCompletedForToday {
                habit.completion.removeAll { dateUtils.isDate($0.date, inSameDayAs: date) }
            } else {
                let normalizedDate = dateUtils.startOfDay(for: date)
                let cleanedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
                let entryNote = cleanedNote?.isEmpty == false ? cleanedNote : nil
                habit.completion.append(HabitEntry(date: normalizedDate, note: entryNote))
            }
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }

    func incrementCompletion(withNote note: String? = nil) {
        guard !isFutureDate, case let .multipleTimesPerDay(target) = habit.type, completedCount < target else { return }

        do {
            let normalizedDate = dateUtils.startOfDay(for: date)
            let cleanedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
            let entryNote = cleanedNote?.isEmpty == false ? cleanedNote : nil
            habit.completion.append(HabitEntry(date: normalizedDate, note: entryNote))
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }

    func decrementCompletion() {
        guard !isFutureDate, case .multipleTimesPerDay = habit.type, completedCount > 0 else { return }

        do {
            if let lastCompletedIndex = habit.completion.lastIndex(where: {
                dateUtils.isDate($0.date, inSameDayAs: date)
            }) {
                habit.completion.remove(at: lastCompletedIndex)
                try modelContext.save()
                updateState()
            }
        } catch {
            errorHandler.show(error)
        }
    }

    func deleteHabit() {
        Task {
            await NotificationManager.shared.removeNotifications(for: habit)
        }
        do {
            modelContext.delete(habit)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }

    func archiveHabit() {
        habit.isArchived = true
        Task {
            await NotificationManager.shared.removeNotifications(for: habit)
        }
        do {
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }

    func unarchiveHabit() {
        habit.isArchived = false
        Task {
            await NotificationManager.shared.scheduleNotification(for: habit)
        }
        do {
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }

    func updateState() {
        completedCount = habit.completion.count { dateUtils.isDate($0.date, inSameDayAs: date) }
        isCompletedForToday = completedCount > 0
        isFutureDate = dateUtils.isFutureDate(date)
    }
}
