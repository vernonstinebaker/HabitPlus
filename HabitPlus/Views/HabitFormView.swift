import SwiftUI
import SwiftData

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var errorHandler = ErrorHandler()
    @State private var formData = FormData()
    
    private let habit: Habit?
    private let isEditing: Bool
    private let startDate: Date?
    
    init(startDate: Date? = nil) {
        self.habit = nil
        self.isEditing = false
        self.startDate = startDate
    }
    
    init(habit: Habit) {
        self.habit = habit
        self.isEditing = true
        self.startDate = nil
        _formData = State(initialValue: FormData(from: habit))
    }
    
    var body: some View {
        NavigationView {
            Form {
                basicInfoSection
                configurationSection
                if formData.isMultiplePerDay {
                    targetSection
                }
                additionalOptionsSection
            }
            .navigationTitle(isEditing ? "Edit Habit" : "Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                toolbarButtons
            }
        }
        .errorAlert(errorHandler: errorHandler)
    }
    
    private var basicInfoSection: some View {
        Section("Basic Information") {
            TextField("Habit Name", text: $formData.name)
                .textInputAutocapitalization(.words)
            
            TextField("Description", text: $formData.desc)
                .textInputAutocapitalization(.sentences)
            
            ColorPicker("Color", selection: $formData.color)
        }
    }
    
    private var configurationSection: some View {
        Section("Configuration") {
            Toggle("Multiple times per day", isOn: $formData.isMultiplePerDay)
                .id("multiple_times_switch")
                .buttonStyle(.automatic)
                .accessibilityIdentifier("multiple_times_switch")
        }
    }
    
    private var targetSection: some View {
        Section("Daily Target") {
            Stepper(
                "Target per day: \(formData.targetCount)",
                value: $formData.targetCount,
                in: 1...10
            )
        }
    }
    
    private var additionalOptionsSection: some View {
        Section("Additional Options") {
            Toggle("Allow Notes", isOn: $formData.allowsNote)
                .accessibilityIdentifier("Allow Notes")
        }
    }
    
    private var toolbarButtons: some ToolbarContent {
        Group {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveHabit()
                }
                .disabled(!isValid)
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) {
                    handleCancel()
                }
            }
        }
    }
    
    private var isValid: Bool {
        !formData.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func saveHabit() {
        do {
            if let existingHabit = habit {
                formData.updateExistingHabit(existingHabit)
            } else {
                let newHabit = formData.createNewHabit()
                if let startDate = startDate {
                    newHabit.creationDate = startDate
                }
                modelContext.insert(newHabit)
            }
            try modelContext.save()
            dismiss()
        } catch {
            errorHandler.show(error)
        }
    }
    
    private func handleCancel() {
        if isEditing {
            modelContext.rollback()
        }
        dismiss()
    }
}

private struct FormData {
    var name = ""
    var desc = ""
    var color = Color.blue
    var isMultiplePerDay = false
    var targetCount = 1
    var allowsNote = false
    
    init() {}
    
    init(from habit: Habit) {
        self.name = habit.name
        self.desc = habit.desc
        self.color = Color(hex: habit.color)
        if case let .multipleTimesPerDay(count) = habit.type {
            self.isMultiplePerDay = true
            self.targetCount = count
        }
        self.allowsNote = habit.allowsNote
    }
    
    func createNewHabit() -> Habit {
        let type: HabitType = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        return Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            desc: desc.trimmingCharacters(in: .whitespacesAndNewlines),
            color: color,
            type: type,
            targetPerDay: targetCount,
            allowsNote: allowsNote
        )
    }
    
    func updateExistingHabit(_ habit: Habit) {
        habit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.desc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.color = color.toHex() ?? "#000000"
        habit.type = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        habit.allowsNote = allowsNote
    }
}
