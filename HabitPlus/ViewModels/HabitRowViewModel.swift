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
    private let dateUtils: DateUtils
    
    init(habit: Habit, date: Date, modelContext: ModelContext, errorHandler: ErrorHandler, dateUtils: DateUtils) {
        self.habit = habit
        self.date = date
        self.modelContext = modelContext
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
        updateState()
    }
    
    func toggleCompletion() {
        guard !isFutureDate else { return }
        
        do {
            HabitCompletionUtils.toggleCompletion(for: habit, on: date)
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func incrementCompletion() {
        guard !isFutureDate else { return }
        
        do {
            HabitCompletionUtils.incrementCompletion(for: habit, on: date)
            try modelContext.save()
            updateState()
        } catch {
            errorHandler.show(error)
        }
    }
    
    func decrementCompletion() {
        guard !isFutureDate else { return }
        
        do {
            HabitCompletionUtils.decrementCompletion(for: habit, on: date)
            try modelContext.save()
            updateState()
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
    
    func updateState() {
        completedCount = habit.completion.filter { entry in
            dateUtils.isDate(entry.date, inSameDayAs: date) && entry.completed
        }.count
        
        isCompletedForToday = habit.completion.contains { entry in
            dateUtils.isDate(entry.date, inSameDayAs: date) && entry.completed
        }
        
        isFutureDate = dateUtils.isFutureDate(date)
    }
}
