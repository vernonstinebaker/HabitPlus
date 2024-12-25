import SwiftUI
import SwiftData

struct HabitFormView: View {
    // MARK: - Environment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    // MARK: - Form State
    @State private var formData = FormData()
    @State private var showingError = false
    @State private var errorMessage: String?
    
    // MARK: - Properties
    private let habit: Habit?
    private let isEditing: Bool
    
    // MARK: - Initialization
    init() {
        self.habit = nil
        self.isEditing = false
    }
    
    init(habit: Habit) {
        self.habit = habit
        self.isEditing = true
        _formData = State(initialValue: FormData(from: habit))
    }
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            Form {
                basicInfoSection
                configurationSection
                if formData.type == .multiplePerDay {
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
        .alert("Error", isPresented: $showingError) {
            Button("OK") { showingError = false }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    // MARK: - View Components
    private var basicInfoSection: some View {
        Section {
            TextField("Habit Name", text: $formData.name)
                .textInputAutocapitalization(.words)
            TextField("Description", text: $formData.desc)
                .textInputAutocapitalization(.sentences)
            ColorPicker("Color", selection: $formData.color)
        } header: {
            Text("Basic Information")
        }
    }
    
    private var configurationSection: some View {
        Section {
            Picker("Type", selection: $formData.type) {
                ForEach(HabitType.allCases, id: \.self) { type in
                    Text(type.rawValue)
                        .tag(type)
                }
            }
        } header: {
            Text("Configuration")
        }
    }
    
    private var targetSection: some View {
        Section {
            Stepper("Target per day: \(formData.targetPerDay)",
                   value: $formData.targetPerDay,
                   in: 1...10)
        } header: {
            Text("Daily Target")
        }
    }
    
    private var additionalOptionsSection: some View {
        Section {
            Toggle("Allow Notes", isOn: $formData.allowsNote)
        } header: {
            Text("Additional Options")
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
    
    // MARK: - Validation
    private var isValid: Bool {
        !formData.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // MARK: - Actions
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
            errorMessage = "Failed to save habit: \(error.localizedDescription)"
            showingError = true
        }
    }
    
    private func handleCancel() {
        if isEditing {
            modelContext.rollback()
        }
        dismiss()
    }
}

// MARK: - Form Data Model
private struct FormData {
    var name: String = ""
    var desc: String = ""
    var color: Color = .blue
    var type: HabitType = .oncePerDay
    var targetPerDay: Int = 1
    var allowsNote: Bool = false
    
    init() {}
    
    init(from habit: Habit) {
        self.name = habit.name
        self.desc = habit.desc
        self.color = Color(hex: habit.color)
        self.type = habit.type
        self.targetPerDay = habit.targetPerDay
        self.allowsNote = habit.allowsNote
    }
    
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

// MARK: - Preview
#Preview {
    HabitFormView()
        .modelContainer(for: Habit.self, inMemory: true)
}
