import SwiftData
import SwiftUI

struct CalendarView: View {
    @Environment(AppSettings.self) private var settings
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    private var habits: [Habit]

    @State private var viewModel: CalendarViewModel
    @State private var errorHandler = ErrorHandler()

    let referenceDate: Date

    init(referenceDate: Date = Date()) {
        self.referenceDate = referenceDate
        _viewModel = State(
            wrappedValue: DependencyContainer.shared.makeCalendarViewModel()
        )
    }

    var body: some View {
        VStack(spacing: 4) {
            CustomCalendarView(
                selectedDate: $viewModel.selectedDate,
                onLongPress: viewModel.handleLongPress
            )
            .padding(.horizontal, 16)
            .padding(.top, 8)

            CalendarHabitList(
                habits: viewModel.filteredHabits(for: habits),
                selectedDate: viewModel.selectedDate,
                errorHandler: errorHandler
            )
        }
        .appBackground()
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $viewModel.showingAddHabit) {
            if let startDate = viewModel.selectedStartDate {
                HabitFormView(startDate: startDate)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
        .errorAlert(errorHandler: errorHandler)
        .onAppear {
            viewModel.dateUtils = settings.dateUtils
        }
        .onChange(of: settings.firstWeekday) { _, _ in
            viewModel.dateUtils = settings.dateUtils
        }
        .onChange(of: referenceDate) { _, newDay in
            if settings.dateUtils.isFutureDate(viewModel.selectedDate, asOf: newDay) {
                viewModel.selectedDate = settings.dateUtils.startOfDay(for: newDay)
            }
        }
        .onChange(of: viewModel.showingAddHabit) { _, isShowing in
            if !isShowing {
                viewModel.selectedStartDate = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: [Habit.self, HabitEntry.self], inMemory: true)
    .environment(AppSettings())
}
