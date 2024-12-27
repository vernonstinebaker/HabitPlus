import SwiftUI
import SwiftData

struct HabitFormView: View {
    // Environment properties
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    // State management
    @StateObject private var errorHandler = ErrorHandler()
    @State private var formData = FormData()
    
    // View properties
    private let habit: Habit?
    private let isEditing: Bool
    
    // Initialization
    init() {
        self.habit = nil
        self.isEditing = false
    }
    
    init(habit: Habit) {
        self.habit = habit
        self.isEditing = true
        _formData = State(initialValue: FormData(from: habit))
    }
    
    var body: some View {
        NavigationView {
            // Form content
            Form {
                basicInfoSection
                configurationSection
                if formData.type == .multiplePerDay {
                    targetSection
                }
                additionalOptionsSection
            }
            // Navigation styling
            .navigationTitle(isEditing ? "Edit Habit" : "Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                toolbarButtons
            }
        }
        .errorAlert(errorHandler: errorHandler)
    }
    
    // Form sections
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
            Picker("Type", selection: $formData.type) {
                ForEach(HabitType.allCases, id: \.self) { type in
                    Text(type.rawValue)
                        .tag(type)
                }
            }
        }
    }
    
    private var targetSection: some View {
        Section("Daily Target") {
            Stepper(
                "Target per day: \(formData.targetPerDay)",
                value: $formData.targetPerDay,
                in: 1...10
            )
        }
    }
    
    private var additionalOptionsSection: some View {
        Section("Additional Options") {
            Toggle("Allow Notes", isOn: $formData.allowsNote)
        }
    }
    
    // Toolbar content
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
    
    // Validation
    private var isValid: Bool {
        !formData.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // Actions
    private func saveHabit() {
        do {
            if let existingHabit = habit {
                formData.updateExistingHabit(existingHabit)
            } else {
                let newHabit = formData.createNewHabit()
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

// Form data model
private struct FormData {
    // Default values
    var name = ""
    var desc = ""
    var color = Color.blue
    var type = HabitType.oncePerDay
    var targetPerDay = 1
    var allowsNote = false
    
    // Initialization
    init() {}
    
    init(from habit: Habit) {
        self.name = habit.name
        self.desc = habit.desc
        self.color = Color(hex: habit.color)
        self.type = habit.type
        self.targetPerDay = habit.targetPerDay
        self.allowsNote = habit.allowsNote
    }
    
    // Habit creation/update methods
    func createNewHabit() -> Habit {
        Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            desc: desc.trimmingCharacters(in: .whitespacesAndNewlines),
            color: color,
            type: type,
            targetPerDay: targetPerDay,
            allowsNote: allowsNote
        )
    }
    
    func updateExistingHabit(_ habit: Habit) {
        habit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.desc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.color = color.toHex() ?? "#000000"
        habit.type = type
        habit.targetPerDay = targetPerDay
        habit.allowsNote = allowsNote
    }
}
