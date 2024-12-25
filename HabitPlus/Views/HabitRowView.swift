import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditForm = false
    @State private var errorMessage: String?
    @State private var showingError = false
    let date: Date

    var body: some View {
        HabitRowContent(
            habit: habit,
            date: date,
            showingEditForm: $showingEditForm,
            errorMessage: $errorMessage,
            showingError: $showingError
        )
        .swipeActions(
            edge: .trailing,
            allowsFullSwipe: false
        ) {
            // Delete button appears after Edit when swiping
            Button(role: .destructive) {
                deleteHabit()
            } label: {
                Label("Delete", systemImage: "trash")
            }
            // Edit button appears first when swiping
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
        .alert("Error", isPresented: $showingError) {
            Button("OK") { showingError = false }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }

    private func deleteHabit() {
        do {
            habit.deletionDate = date
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
}

struct HabitRowContent: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    let date: Date
    @Binding var showingEditForm: Bool
    @Binding var errorMessage: String?
    @Binding var showingError: Bool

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
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }
}
