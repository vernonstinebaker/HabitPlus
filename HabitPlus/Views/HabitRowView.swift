import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @StateObject private var errorHandler = ErrorHandler()
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        NavigationLink(destination: HabitOverviewView(habit: habit)) {
            HStack(spacing: 16) {
                Text(habit.name)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
                
                Group {
                    if habit.type == .multiplePerDay {
                        HStack(spacing: 8) {
                            // Decrement button
                            Button {
                                decrementCompletion()
                            } label: {
                                Image(systemName: "minus.circle")
                                    .imageScale(.large)
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            .disabled(habit.completionCountForDate(date) == 0)
                            .simultaneousGesture(TapGesture().onEnded { })
                            
                            // Counter indicator
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color(hex: habit.color).opacity(0.2))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Text("\(habit.completionCountForDate(date))/\(habit.targetPerDay)")
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                )
                            
                            // Increment button
                            Button {
                                incrementCompletion()
                            } label: {
                                Image(systemName: "plus.circle")
                                    .imageScale(.large)
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            .disabled(habit.completionCountForDate(date) >= habit.targetPerDay)
                            .simultaneousGesture(TapGesture().onEnded { })
                        }
                        .padding(.trailing, 32) // Increased padding for navigation chevron
                    } else {
                        HStack {
                            Spacer()
                            Button {
                                toggleCompletion()
                            } label: {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color(hex: habit.color))
                                    .opacity(habit.completionCountForDate(date) > 0 ? 1.0 : 0.3)
                                    .frame(width: 40, height: 40)
                                    .overlay {
                                        if habit.completionCountForDate(date) > 0 {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.white)
                                                .symbolEffect(.bounce)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .simultaneousGesture(TapGesture().onEnded { })
                            Spacer()
                        }
                        .padding(.trailing, 24)
                    }
                }
                .frame(width: UIScreen.main.bounds.width * 0.15)
                .allowsHitTesting(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .id("habit_cell_\(habit.name)")
        .accessibilityIdentifier("habit_cell_\(habit.name)")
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
    
    private func toggleCompletion() {
        let currentCount = habit.completionCountForDate(date)
        let newCount = currentCount > 0 ? 0 : 1
        updateCompletion(to: newCount)
    }
    
    private func incrementCompletion() {
        let currentCount = habit.completionCountForDate(date)
        updateCompletion(to: min(currentCount + 1, habit.targetPerDay))
    }
    
    private func decrementCompletion() {
        let currentCount = habit.completionCountForDate(date)
        updateCompletion(to: max(currentCount - 1, 0))
    }
    
    private func updateCompletion(to newCount: Int) {
        do {
            try habit.updateCompletionForDate(date, count: newCount)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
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
