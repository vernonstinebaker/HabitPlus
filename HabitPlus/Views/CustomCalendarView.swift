import SwiftUI

struct CustomCalendarView: View {
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private let dateUtils = DateUtils.shared
    private let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        VStack {
            HStack {
                Button(action: {
                    selectedDate = dateUtils.calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
                }) {
                    Image(systemName: "chevron.left")
                }

                Spacer()

                Text(dateUtils.monthYearString(for: selectedDate))
                    .font(.headline)

                Spacer()

                Button(action: {
                    let nextMonth = dateUtils.calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
                    if !dateUtils.isFutureMonth(nextMonth) {
                        selectedDate = nextMonth
                    }
                }) {
                    Image(systemName: "chevron.right")
                }
                .disabled(dateUtils.isFutureMonth(dateUtils.calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate))
            }
            .padding(.bottom, 10)

            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(dateUtils.datesInMonth(for: selectedDate), id: \.self) { date in
                    DateCell(date: date, selectedDate: $selectedDate, onLongPress: onLongPress)
                }
            }
        }
    }
}

struct DateCell: View {
    let date: Date
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private let dateUtils = DateUtils.shared

    private var isSelected: Bool {
        dateUtils.isDate(date, inSameDayAs: selectedDate)
    }

    private var isEmptyDate: Bool {
        date == Date.distantPast
    }

    private var isFutureDate: Bool {
        date > Date()
    }

    var body: some View {
        if isEmptyDate {
            Text("")
                .frame(maxWidth: .infinity, minHeight: 40)
        } else {
            Text("\(dateUtils.calendar.component(.day, from: date))")
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(isSelected ? Color.blue : Color.clear)
                .foregroundColor(isSelected ? .white : (isFutureDate ? .gray : .primary))
                .clipShape(Circle())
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
                .disabled(isFutureDate)
        }
    }
}
