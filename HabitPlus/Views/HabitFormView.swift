import SwiftUI
import SwiftData

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @State private var viewModel: HabitFormViewModel
    
    init(startDate: Date? = nil) {
        _viewModel = State(initialValue: DependencyContainer.shared.makeHabitFormViewModel(startDate: startDate))
    }
    
    init(habit: Habit) {
        _viewModel = State(initialValue: DependencyContainer.shared.makeHabitFormViewModel(habit: habit))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    TextField("Habit Name", text: $viewModel.name)
                    TextField("Description", text: $viewModel.desc)
                    ColorPicker("Color", selection: $viewModel.color)
                }
                
                Section("Configuration") {
                    Toggle("Multiple times per day", isOn: $viewModel.isMultiplePerDay)
                        .accessibilityIdentifier("multiple_times_toggle")
                }
                
                if viewModel.isMultiplePerDay {
                    Section("Daily Target") {
                        Stepper("Target per day: \(viewModel.targetCount)", value: $viewModel.targetCount, in: 1...10)
                    }
                }
                
                Section("Schedule") {
                    Toggle("Specific days", isOn: $viewModel.hasSpecificDays)
                }
                
                if viewModel.hasSpecificDays {
                    Section {
                        WeekdayPicker(selectedDays: $viewModel.selectedDays)
                    }
                }
                
                Section("Additional Options") {
                    Toggle("Allow Notes", isOn: $viewModel.allowsNote)
                }
            }
            .appFormBackground()
            .navigationTitle(viewModel.isEditing ? "Edit Habit" : "Add Habit")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.save(modelContext: modelContext)
                        dismiss()
                    }
                    .disabled(!viewModel.isValid)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        if viewModel.isEditing {
                            modelContext.rollback()
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    HabitFormView()
        .modelContainer(for: Habit.self, inMemory: true)
}