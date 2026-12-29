import SwiftUI

struct CustomCalendarView: View {
    @Environment(AppSettings.self) private var settings
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private var dateUtils: DateUtils {
        settings.dateUtils
    }

    private var daysOfWeek: [String] {
        dateUtils.shortWeekdaySymbols
    }

    private var isViewingToday: Bool {
        dateUtils.isDate(selectedDate, inSameDayAs: Date())
    }

    private var canGoNextMonth: Bool {
        guard let nextMonth = dateUtils.calendar.date(byAdding: .month, value: 1, to: selectedDate) else {
            return false
        }
        return !dateUtils.isFutureMonth(nextMonth)
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    if let prev = dateUtils.calendar.date(byAdding: .month, value: -1, to: selectedDate) {
                        selectedDate = prev
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel("Previous month")
                .accessibilityIdentifier("previous_month_button")

                Spacer()

                VStack(spacing: 2) {
                    Text(dateUtils.monthYearString(for: selectedDate))
                        .font(.headline)
                        .accessibilityIdentifier("month_year_label")

                    if !isViewingToday {
                        Button("Today") {
                            selectedDate = dateUtils.startOfDay(for: Date())
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                    }
                }

                Spacer()

                Button {
                    if
                        let nextMonth = dateUtils.calendar.date(byAdding: .month, value: 1, to: selectedDate),
                        !dateUtils.isFutureMonth(nextMonth)
                    {
                        selectedDate = nextMonth
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .frame(width: 36, height: 36)
                }
                .disabled(!canGoNextMonth)
                .accessibilityLabel("Next month")
                .accessibilityIdentifier("next_month_button")
            }

            HStack(spacing: 0) {
                ForEach(Array(daysOfWeek.enumerated()), id: \.offset) { _, day in
                    Text(day)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            let monthDates = dateUtils.datesInMonth(for: selectedDate)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                ForEach(Array(monthDates.enumerated()), id: \.offset) { _, date in
                    DateCell(date: date, selectedDate: $selectedDate, onLongPress: onLongPress)
                }
            }
        }
        .padding(14)
        .glassCard()
    }
}

struct DateCell: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppSettings.self) private var settings
    let date: Date
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private var dateUtils: DateUtils {
        settings.dateUtils
    }

    private var isSelected: Bool {
        dateUtils.isDate(date, inSameDayAs: selectedDate)
    }

    private var isToday: Bool {
        dateUtils.isDate(date, inSameDayAs: Date())
    }

    private var isEmptyDate: Bool {
        date == Date.distantPast
    }

    private var isFutureDate: Bool {
        dateUtils.isFutureDate(date)
    }

    private var cellIdentifier: String {
        let components = dateUtils.calendar.dateComponents([.year, .month, .day], from: date)
        return "day_cell_\(components.year ?? 0)_\(components.month ?? 0)_\(components.day ?? 0)"
    }

    var body: some View {
        if isEmptyDate {
            Color.clear
                .frame(maxWidth: .infinity, minHeight: 38)
        } else {
            let dayNumber = dateUtils.calendar.component(.day, from: date)
            Text("\(dayNumber)")
                .font(.subheadline.weight(isSelected || isToday ? .bold : .regular))
                .monospacedDigit()
                .frame(maxWidth: .infinity, minHeight: 38)
                .background {
                    if isSelected {
                        Circle().fill(Color.accentColor)
                    } else if isToday {
                        Circle().strokeBorder(Color.accentColor, lineWidth: 1.5)
                    }
                }
                .foregroundStyle(
                    isSelected
                        ? (colorScheme == .dark ? Color(red: 0.04, green: 0.14, blue: 0.10) : Color.white)
                        : (isFutureDate ? Color.secondary.opacity(0.45) : Color.primary)
                )
                .contentShape(Circle())
                .onTapGesture {
                    if !isFutureDate {
                        selectedDate = date
                    }
                }
                .onLongPressGesture(minimumDuration: 0.5) {
                    if !isFutureDate {
                        onLongPress(date)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
                .accessibilityValue(isSelected ? "Selected" : (isFutureDate ? "Future date" : ""))
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier(cellIdentifier)
        }
    }
}
