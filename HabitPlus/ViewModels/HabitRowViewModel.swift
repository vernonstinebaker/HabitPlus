import SwiftUI
import SwiftData

@Observable @MainActor
class HabitRowViewModel {
    var habit: Habit
    let date: Date
    
    private(set) var completedCount: Int = 0
    private(set) var isCompletedForToday: Bool = false
    private(set) var isFutureDate: Bool = false
    
    private let modelContext: ModelContext
    private let errorHandler: ErrorHandler
    private let dateUtils: DateUtils
    
    init(habit: Habit, date: Date, modelContext: ModelContext, errorHandler: ErrorHandler, dateUtils: DateUtils) {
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
    
    func toggleCompletion(withNote note: String? = nil) {
        guard !isFutureDate else { return }
        
        do {
            if isCompletedForToday {
                habit.completion.removeAll { entry in
                    dateUtils.isDate(entry.date, inSameDayAs: date)
                }
            } else {
                let newEntry = HabitEntry(date: date, note: note)
                habit.completion.append(newEntry)
            }
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func incrementCompletion(withNote note: String? = nil) {
        guard !isFutureDate else { return }
        guard case let .multipleTimesPerDay(target) = habit.type,
              completedCount < target else { return }
        
        do {
            let newEntry = HabitEntry(date: date, note: note)
            habit.completion.append(newEntry)
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func decrementCompletion() {
        guard !isFutureDate else { return }
        guard case .multipleTimesPerDay = habit.type,
              completedCount > 0 else { return }
        
        do {
            if let lastCompletedIndex = habit.completion.lastIndex(where: { entry in
                dateUtils.isDate(entry.date, inSameDayAs: date)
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
        completedCount = habit.completion.filter { entry in
            dateUtils.isDate(entry.date, inSameDayAs: date)
        }.count
        
        isCompletedForToday = completedCount > 0
        
        isFutureDate = dateUtils.isFutureDate(date)
    }
}
