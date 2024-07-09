//
//  EditHabitView.swift
//  HabitTracker
//
//  Created by Vernon Stinebaker on 7/9/24.
//


import SwiftUI

struct EditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @Bindable var habit: Habit
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Habit Name", text: $habit.name)
                TextField("Description", text: $habit.desc)
                ColorPicker("Color", selection: Binding(
                    get: { Color(hex: habit.color) },
                    set: { habit.color = $0.toHex() ?? "#000000" }
                ))
                Picker("Type", selection: $habit.type) {
                    Text("One and Done").tag(HabitType.oneAndDone)
                    Text("Multiple Per Day").tag(HabitType.multiplePerDay)
                }
                if habit.type == .multiplePerDay {
                    Stepper("Target per day: \(habit.targetPerDay)", value: $habit.targetPerDay, in: 1...10)
                }
                Toggle("Allow Notes", isOn: $habit.allowsNote)
            }
            .navigationTitle("Edit Habit")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        try? modelContext.save()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        modelContext.rollback()
                        dismiss()
                    }
                }
            }
        }
    }
}