import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    var habits: [Habit]
  
    @State private var selectedDate = Self.defaultDate
    @State private var showingAddHabit = false
    @State private var selectedStartDate: Date?
    @StateObject private var errorHandler = ErrorHandler()
    @State private var showDateAlert = false
  
    private static var defaultDate: Date {
        Calendar.current.startOfDay(for: .now)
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
                onLongPress: { date in
                    selectedStartDate = date
                    showDateAlert = true
                }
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
        .alert("Selected Date", isPresented: $showDateAlert) {
            Button("Add Habit") {
                showingAddHabit = true
            }
            Button("Cancel", role: .cancel) {
                selectedStartDate = nil
            }
        } message: {
            if let date = selectedStartDate {
                Text("Add a habit for \(dateFormatter.string(from: date))?")
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            NavigationStack {
                if let startDate = selectedStartDate {
                    HabitFormView(startDate: startDate)
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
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
            // Month and Year Header with Navigation Buttons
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
                    selectedDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
                }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding(.bottom, 10)
          
            // Days of the Week
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .frame(maxWidth: .infinity)
                }
            }
          
            // Dates Grid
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
        return range.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: startOfMonth)
        }
    }
}

struct DateCell: View {
    let date: Date
    @Binding var selectedDate: Date
    var onLongPress: (Date) -> Void
  
    private var isSelected: Bool {
        Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }
  
    var body: some View {
        Text("\(Calendar.current.component(.day, from: date))")
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(isSelected ? Color.blue : Color.clear)
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Circle())
            .onTapGesture {
                selectedDate = date
            }
            .onLongPressGesture {
                onLongPress(date)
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
