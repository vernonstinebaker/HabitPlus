import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        HStack {
            Text(habit.name)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture {
                    showingEditForm = true
                }
            
            HabitCompletionIndicator(
                color: Color(hex: habit.color),
                count: habit.completionCountForDate(date),
                target: habit.targetPerDay,
                updateCompletion: { newCount in
                    print("HabitRowView: Updating completion for \(habit.name). New count: \(newCount)")
                    habit.updateCompletionForDate(date, count: newCount)
                    try? modelContext.save()
                    print("HabitRowView: After update, completion count: \(habit.completionCountForDate(date))")
                }
            )
        }
        .sheet(isPresented: $showingEditForm) {
            HabitFormView(habit: habit)
        }
        .onChange(of: habit.completions) { _, _ in
            print("HabitRowView: Habit completions changed for \(habit.name)")
        }
    }
}
