import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @StateObject private var errorHandler = ErrorHandler()
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        HStack {
            Text(habit.name)
                .frame(maxWidth: .infinity, alignment: .leading)
            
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
        .id("habit_cell_\(habit.name)")
        .accessibilityIdentifier("habit_cell_\(habit.name)")
        .accessibilityElement(children: .contain)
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
        .sheet(isPresented: $showingEditForm) {
            HabitFormView(habit: habit)
        }
        .errorAlert(errorHandler: errorHandler)
    }

    private func deleteHabit() {
        do {
            habit.deletionDate = date
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
}
