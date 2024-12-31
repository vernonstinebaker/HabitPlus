import SwiftUI
import SwiftData

class HabitRowViewModel: ObservableObject {
    @Bindable var habit: Habit
    let date: Date
    
    @Published private(set) var completedCount: Int = 0
    @Published private(set) var isCompletedForToday: Bool = false
    @Published private(set) var isFutureDate: Bool = false
    
    private let modelContext: ModelContext
    private let errorHandler: ErrorHandler
    private let dateUtils = DateUtils.shared
    
    init(habit: Habit, date: Date, modelContext: ModelContext) {
        self.habit = habit
        self.date = date
        self.modelContext = modelContext
        self.errorHandler = ErrorHandler()
        updateState()
    }
    
    func toggleCompletion() {
        guard !isFutureDate else { return } // Prevent toggling for future dates
        
        do {
            if isCompletedForToday {
                habit.completion.removeAll { entry in
                    dateUtils.isDate(entry.date, inSameDayAs: date) &&
                    entry.completed
                }
            } else {
                let newEntry = HabitEntry(date: date, completed: true)
                habit.completion.append(newEntry)
            }
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func incrementCompletion() {
        guard case let .multipleTimesPerDay(target) = habit.type,
              completedCount < target,
              !isFutureDate else { return } // Prevent incrementing for future dates
        
        do {
            let newEntry = HabitEntry(date: date, completed: true)
            habit.completion.append(newEntry)
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func decrementCompletion() {
        guard case .multipleTimesPerDay = habit.type,
              completedCount > 0,
              !isFutureDate else { return } // Prevent decrementing for future dates
        
        do {
            if let lastCompletedIndex = habit.completion.lastIndex(where: { entry in
                dateUtils.isDate(entry.date, inSameDayAs: date) &&
                entry.completed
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
        do {
            modelContext.delete(habit)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func updateState() {
        completedCount = habit.completion.filter { entry in
            dateUtils.isDate(entry.date, inSameDayAs: date) &&
            entry.completed
        }.count
        
        isCompletedForToday = habit.completion.contains { entry in
            dateUtils.isDate(entry.date, inSameDayAs: date) &&
            entry.completed
        }
        
        isFutureDate = date > Date()
    }
}
