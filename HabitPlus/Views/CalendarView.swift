import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    var habits: [Habit]

    @State private var selectedDate = Self.defaultDate
    @State private var showingAddHabit = false
    @State private var selectedStartDate: Date?
    @StateObject private var errorHandler = ErrorHandler()

    private static var defaultDate: Date {
        Calendar.current.startOfDay(for: .now)
    }

    private func handleLongPress(_ date: Date) {
        selectedStartDate = date
        selectedDate = date
        showingAddHabit = true
    }

    private var filteredHabits: [Habit] {
        let calendar = Calendar.current
        let startOfSelectedDay = calendar.startOfDay(for: selectedDate)
      
        return habits.filter { habit in
            let startOfCreationDay = calendar.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter
    }

    var body: some View {
        VStack(spacing: 0) {
            CustomCalendarView(
                selectedDate: $selectedDate,
                onLongPress: handleLongPress
            )
            .padding()

            CalendarHabitList(
                habits: filteredHabits,
                selectedDate: selectedDate,
                errorHandler: errorHandler
            )
        }
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingAddHabit) {
            if let startDate = selectedStartDate {
                HabitFormView(startDate: startDate)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
        .errorAlert(errorHandler: errorHandler)
        .onChange(of: showingAddHabit) { _, isShowing in
            if !isShowing {
                selectedStartDate = nil
            }
        }
    }
}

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

struct CalendarHabitList: View {
    let habits: [Habit]
    let selectedDate: Date
    let errorHandler: ErrorHandler

    var body: some View {
        Group {
            if habits.isEmpty {
                ContentUnavailableView(
                    "No Habits",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("No habits to track for this date")
                )
                .transition(.opacity)
            } else {
                List(habits) { habit in
                    HabitRowView(habit: habit, date: selectedDate)
                        .transition(.slide)
                }
                .animation(.easeInOut, value: habits)
            }
        }
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: Habit.self, inMemory: true)
}
