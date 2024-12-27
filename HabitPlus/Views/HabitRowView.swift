import SwiftUI
import SwiftData

struct HabitRowView: View {
    // Properties organized by purpose
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @StateObject private var errorHandler = ErrorHandler()
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        // Primary content
        HStack {
            Text(habit.name)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Completion indicator
            HabitCompletionIndicator(
                color: Color(hex: habit.color),
                count: habit.completionCountForDate(date),
                target: habit.targetPerDay
            ) { newCount in
                do {
                    try habit.updateCompletionForDate(date, count: newCount)
                    try modelContext.save()
                } catch {
                    errorHandler.show(error)
                }
            }
        }
        // Interaction modifiers
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                deleteHabit()
            } label: {
                Label("Delete", systemImage: "trash")
            }
            Button {
                showingEditForm = true
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
        // Presentation modifiers
        .sheet(isPresented: $showingEditForm) {
            HabitFormView(habit: habit)
        }
        .errorAlert(errorHandler: errorHandler)
    }

    // Helper methods
    private func deleteHabit() {
        do {
            habit.deletionDate = date
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
}
