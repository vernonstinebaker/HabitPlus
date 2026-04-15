import SwiftUI

struct WeekdayPicker: View {
    @Binding var selectedDays: DaySelection
    @State private var hoveredDay: DaySelection = []

    private struct Day {
        let selection: DaySelection
        let label: String
        let fullName: String
    }

    private let days: [Day] = [
        Day(selection: .sunday, label: "S", fullName: "Sunday"),
        Day(selection: .monday, label: "M", fullName: "Monday"),
        Day(selection: .tuesday, label: "T", fullName: "Tuesday"),
        Day(selection: .wednesday, label: "W", fullName: "Wednesday"),
        Day(selection: .thursday, label: "T", fullName: "Thursday"),
        Day(selection: .friday, label: "F", fullName: "Friday"),
        Day(selection: .saturday, label: "S", fullName: "Saturday")
    ]

    var body: some View {
        VStack(alignment: .center, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(days, id: \.selection.rawValue) { day in
                    DayButton(
                        label: day.label,
                        fullName: day.fullName,
                        identifier: "day_button_\(day.fullName.lowercased())",
                        isSelected: selectedDays.contains(day.selection),
                        isHovered: hoveredDay.contains(day.selection)
                    ) {
                        selectedDays.toggle(day.selection)
                    }
                    .onHover { isHovered in
                        if isHovered {
                            hoveredDay.insert(day.selection)
                        } else {
                            hoveredDay.remove(day.selection)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)

            if selectedDays != .all {
                HStack {
                    Spacer()
                    Text("\(selectedDays.count) days per week")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }

                Button("All Days") {
                    selectedDays = .all
                }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
                .accessibilityIdentifier("day_button_all")
            }
        }
        .accessibilityIdentifier("weekday_picker")
    }
}

// MARK: - Day Button

struct DayButton: View {
    let label: String
    let fullName: String
    var identifier: String = ""
    let isSelected: Bool
    let isHovered: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .frame(width: 40, height: 40)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .strokeBorder(Color.accentColor, lineWidth: isSelected ? 2 : 0)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fullName)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityHint("Double tap to \(isSelected ? "deselect" : "select")")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier.isEmpty ? "day_button_\(fullName.lowercased())" : identifier)
    }

    private var backgroundColor: Color {
        if isSelected {
            return Color.accentColor
        } else if isHovered {
            return Color.accentColor.opacity(0.15)
        } else {
            return Color.secondary.opacity(0.1)
        }
    }

    private var foregroundColor: Color {
        isSelected ? .white : .primary
    }
}

// MARK: - Preview

#Preview {
    struct PreviewWrapper: View {
        @State var selectedDays: DaySelection = .weekdays

        var body: some View {
            Form {
                Section("Schedule") {
                    WeekdayPicker(selectedDays: $selectedDays)
                }
            }
            .padding()
        }
    }

    return PreviewWrapper()
}
