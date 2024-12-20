import SwiftUI
import SwiftData

struct HabitRowView: View {
    // MARK: - Properties
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditForm = false
    let date: Date
    
    // MARK: - Body
    var body: some View {
        HabitRowContent(
            habit: habit,
            date: date,
            showingEditForm: $showingEditForm
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            deleteButton
        }
        .swipeActions(edge: .trailing) {
            editButton
        }
        .sheet(isPresented: $showingEditForm) {
            HabitFormView(habit: habit)
        }
    }
    
    // MARK: - View Components
    private var deleteButton: some View {
        Button(role: .destructive) {
            deleteHabit()
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
    
    private var editButton: some View {
        Button {
            showingEditForm = true
        } label: {
            Label("Edit", systemImage: "pencil")
        }
        .tint(.blue)
    }
    
    // MARK: - Actions
    private func deleteHabit() {
        withAnimation {
            habit.deletionDate = date
            try? modelContext.save()
        }
    }
}

// MARK: - HabitRowContent
struct HabitRowContent: View {
    // MARK: - Properties
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    let date: Date
    @Binding var showingEditForm: Bool
    
    // MARK: - Body
    var body: some View {
        HStack {
            habitName
            completionIndicator
        }
    }
    
    // MARK: - View Components
    private var habitName: some View {
        Text(habit.name)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundColor(habit.deletionDate == nil ? .primary : .secondary)
    }
    
    private var completionIndicator: some View {
        HabitCompletionIndicator(
            color: Color(hex: habit.color),
            count: habit.completionCountForDate(date),
            target: habit.targetPerDay
        ) { newCount in
            updateCompletion(with: newCount)
        }
    }
    
    // MARK: - Actions
    private func updateCompletion(with newCount: Int) {
        withAnimation {
            habit.updateCompletionForDate(date, count: newCount)
            try? modelContext.save()
        }
    }
}

// MARK: - Preview
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    let habit = Habit(
        name: "Sample Habit",
        desc: "A sample habit for preview",
        color: .blue,
        type: .oneAndDone,
        targetPerDay: 1,
        allowsNote: false
    )
    
    return HabitRowView(habit: habit, date: Date())
        .modelContainer(container)
}
