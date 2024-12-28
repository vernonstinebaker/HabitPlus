// Your imports remain the same
import SwiftUI
import SwiftData

struct HabitRowView: View {
    // Properties remain the same
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @StateObject private var errorHandler = ErrorHandler()
    @State private var showingEditForm = false
    let date: Date

    var body: some View {
        // Use NavigationLink for the whole row but maintain swipe functionality
        NavigationLink(destination: HabitOverviewView(habit: habit)) {
            HStack(spacing: 16) {
                Text(habit.name)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
                
                Group {
                    if case let .multipleTimesPerDay(target) = habit.type {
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
                            .disabled(getCompletedCount() == 0)
                            .simultaneousGesture(TapGesture().onEnded { })
                            
                            // Counter indicator with percentage-based opacity
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color(hex: habit.color))
                                .opacity(Double(getCompletedCount()) / Double(target))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .strokeBorder(Color(hex: habit.color),
                                                    lineWidth: getCompletedCount() == 0 ? 0.5 : 0)
                                )
                                .overlay(
                                    Text("\(getCompletedCount())/\(target)")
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
                            .disabled(getCompletedCount() >= target)
                            .simultaneousGesture(TapGesture().onEnded { })
                        }
                        .padding(.trailing, 32)
                    } else {
                        HStack {
                            Spacer()
                            Button {
                                toggleCompletion()
                            } label: {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color(hex: habit.color))
                                    .opacity(isCompletedForToday() ? 1.0 : 0.3)
                                    .frame(width: 40, height: 40)
                                    .overlay {
                                        if isCompletedForToday() {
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
        .id("habit_cell_\(habit.name)")
        .accessibilityIdentifier("habit_cell_\(habit.name)")
    }
    
    // Helper methods to handle completions
    private func getCompletedCount() -> Int {
        // Get completions for the current date
        return habit.history.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date) &&
            $0.completed
        }.count
    }
    
    private func isCompletedForToday() -> Bool {
        // Check if there's a completed entry for today
        return habit.history.contains {
            Calendar.current.isDate($0.date, inSameDayAs: date) &&
            $0.completed
        }
    }
    
    private func toggleCompletion() {
        do {
            // Create a new entry with opposite completion status
            let newEntry = HabitEntry(date: date, completed: !isCompletedForToday())
            habit.history.append(newEntry)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func incrementCompletion() {
        guard case let .multipleTimesPerDay(target) = habit.type,
              getCompletedCount() < target else { return }
        do {
            // Add a new completed entry
            let newEntry = HabitEntry(date: date, completed: true)
            habit.history.append(newEntry)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func decrementCompletion() {
        guard case .multipleTimesPerDay = habit.type,
              getCompletedCount() > 0 else { return }
        do {
            // Remove one completed entry for today
            if let lastCompletedIndex = habit.history.lastIndex(where: {
                Calendar.current.isDate($0.date, inSameDayAs: date) &&
                $0.completed
            }) {
                habit.history.remove(at: lastCompletedIndex)
                try modelContext.save()
            }
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func deleteHabit() {
        do {
            modelContext.delete(habit)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
}

// End of file. No additional code.
