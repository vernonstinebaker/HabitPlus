//
//  CustomCalendarView.swift
//  HabitPlus
//
//  Created by Vernon Stinebaker on 12/30/24.
//


import SwiftUI

struct CustomCalendarView: View {
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private let calendar = Calendar.current
    private let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        VStack {
            HStack {
                Button(action: {
                    selectedDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
                }) {
                    Image(systemName: "chevron.left")
                }

                Spacer()

                Text(selectedDate.formatted(.dateTime.year().month(.wide)))
                    .font(.headline)

                Spacer()

                Button(action: {
                    let nextMonth = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
                    if !isFutureMonth(nextMonth) {
                        selectedDate = nextMonth
                    }
                }) {
                    Image(systemName: "chevron.right")
                }
                .disabled(isFutureMonth(calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate))
            }
            .padding(.bottom, 10)

            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(datesInMonth(for: selectedDate), id: \.self) { date in
                    DateCell(date: date, selectedDate: $selectedDate, onLongPress: onLongPress)
                }
            }
        }
    }

    private func datesInMonth(for date: Date) -> [Date] {
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        
        var dates: [Date] = []
        
        for _ in 1..<firstWeekday {
            dates.append(Date.distantPast)
        }
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                dates.append(date)
            }
        }
        
        return dates
    }

    private func isFutureMonth(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())
        let targetMonth = calendar.component(.month, from: date)
        let targetYear = calendar.component(.year, from: date)
        
        return targetYear > currentYear || (targetYear == currentYear && targetMonth > currentMonth)
    }
}

struct DateCell: View {
    let date: Date
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void

    private var isSelected: Bool {
        Calendar.current.isDate(date, inSameDayAs: selectedDate)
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
            Text("\(Calendar.current.component(.day, from: date))")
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