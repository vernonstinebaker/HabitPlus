import SwiftUI

struct WeekdayPicker: View {
    @Environment(AppSettings.self) private var settings
    @Binding var selectedDays: DaySelection
    @State private var hoveredDay: DaySelection = []

    private struct Day {
        let selection: DaySelection
        let label: String
        let fullName: String
    }

    private let baseDays: [Day] = [
        Day(selection: .sunday, label: "S", fullName: "Sunday"),
        Day(selection: .monday, label: "M", fullName: "Monday"),
        Day(selection: .tuesday, label: "T", fullName: "Tuesday"),
        Day(selection: .wednesday, label: "W", fullName: "Wednesday"),
        Day(selection: .thursday, label: "T", fullName: "Thursday"),
        Day(selection: .friday, label: "F", fullName: "Friday"),
        Day(selection: .saturday, label: "S", fullName: "Saturday")
    ]

    private var orderedDays: [Day] {
        let shift = (settings.dateUtils.calendar.firstWeekday - 1) % baseDays.count
        return Array(baseDays[shift...] + baseDays[..<shift])
    }

    var body: some View {
        VStack(alignment: .center, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(orderedDays, id: \.selection.rawValue) { day in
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
                HStack(spacing: 16) {
                    Text("\(selectedDays.count) days per week")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()

                    Button("All Days") {
                        selectedDays = .all
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accentColor)
                    .accessibilityIdentifier("day_button_all")
                }
            }
        }
        .accessibilityIdentifier("weekday_picker")
    }
}

struct DayButton: View {
    @Environment(\.colorScheme) private var colorScheme
    let label: String
    let fullName: String
    var identifier: String = ""
    let isSelected: Bool
    let isHovered: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .frame(width: 38, height: 38)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .strokeBorder(Color.accentColor, lineWidth: isSelected ? 2 : 0)
                }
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
            Color.accentColor
        } else if isHovered {
            Color.accentColor.opacity(0.18)
        } else {
            Color.secondary.opacity(0.14)
        }
    }

    private var foregroundColor: Color {
        guard isSelected else { return .primary }
        return colorScheme == .dark ? Color(red: 0.04, green: 0.14, blue: 0.10) : .white
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State var selectedDays: DaySelection = .weekdays

        var body: some View {
            Form {
                Section("Schedule") {
                    WeekdayPicker(selectedDays: $selectedDays)
                }
            }
            .environment(AppSettings())
            .padding()
        }
    }

    return PreviewWrapper()
}
