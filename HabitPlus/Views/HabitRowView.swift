import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @StateObject private var errorHandler = DependencyContainer.shared.errorHandler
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
                    if case let .multipleTimesPerDay(target) = habit.type {
                        HStack(spacing: 8) {
                            Button {
                                decrementCompletion()
                            } label: {
                                Image(systemName: "minus.circle")
                                    .imageScale(.large)
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            .disabled(getCompletedCount() == 0 || isFutureDate())
                            .simultaneousGesture(TapGesture().onEnded { })
                            .accessibility(identifier: "minus.circle")
                            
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
                            
                            Button {
                                incrementCompletion()
                            } label: {
                                Image(systemName: "plus.circle")
                                    .imageScale(.large)
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(.plain)
                            .disabled(getCompletedCount() >= target || isFutureDate())
                            .simultaneousGesture(TapGesture().onEnded { })
                            .accessibility(identifier: "plus.circle")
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
                                                .accessibilityIdentifier("completion_checkmark")
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .disabled(isFutureDate())
                            .simultaneousGesture(TapGesture().onEnded { })
                            .accessibilityIdentifier("completion_button_\(habit.name)")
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

    private func getCompletedCount() -> Int {
        return habit.completion.filter { entry in
            Calendar.current.isDate(entry.date, inSameDayAs: date) &&
            entry.completed
        }.count
    }
    
    private func isCompletedForToday() -> Bool {
        return habit.completion.contains { entry in
            Calendar.current.isDate(entry.date, inSameDayAs: date) &&
            entry.completed
        }
    }
    
    private func isFutureDate() -> Bool {
        return date > Date()
    }
    
    private func toggleCompletion() {
        do {
            if isCompletedForToday() {
                habit.completion.removeAll { entry in
                    Calendar.current.isDate(entry.date, inSameDayAs: date) &&
                    entry.completed
                }
            } else {
                let newEntry = HabitEntry(date: date, completed: true)
                habit.completion.append(newEntry)
            }
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func incrementCompletion() {
        guard case let .multipleTimesPerDay(target) = habit.type,
              getCompletedCount() < target else { return }
        do {
            let newEntry = HabitEntry(date: date, completed: true)
            habit.completion.append(newEntry)
            try modelContext.save()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func decrementCompletion() {
        guard case .multipleTimesPerDay = habit.type,
              getCompletedCount() > 0 else { return }
        do {
            if let lastCompletedIndex = habit.completion.lastIndex(where: { entry in
                Calendar.current.isDate(entry.date, inSameDayAs: date) &&
                entry.completed
            }) {
                habit.completion.remove(at: lastCompletedIndex)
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
