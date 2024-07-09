import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        HabitRowContent(habit: habit, date: date, showingEditForm: $showingEditForm)
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                Button(role: .destructive) {
                    deleteHabit()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .swipeActions(edge: .trailing) {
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
    }

    private func deleteHabit() {
        habit.deletionDate = date
        try? modelContext.save()
    }
}

struct HabitRowContent: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    let date: Date
    @Binding var showingEditForm: Bool

    var body: some View {
        HStack {
            Text(habit.name)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HabitCompletionIndicator(
                color: Color(hex: habit.color),
                count: habit.completionCountForDate(date),
                target: habit.targetPerDay,
                updateCompletion: { newCount in
                    print("HabitRowContent: Updating completion for \(habit.name). New count: \(newCount)")
                    habit.updateCompletionForDate(date, count: newCount)
                    try? modelContext.save()
                    print("HabitRowContent: After update, completion count: \(habit.completionCountForDate(date))")
                }
            )
        }
        .onChange(of: habit.completions) { _, _ in
            print("HabitRowContent: Habit completions changed for \(habit.name)")
        }
    }
}
