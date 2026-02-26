import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    var habits: [Habit]

    @State private var viewModel: CalendarViewModel
    @State private var errorHandler = ErrorHandler()

    init() {
        let dependencyContainer = DependencyContainer.shared
        _viewModel = State(
            wrappedValue: dependencyContainer.makeCalendarViewModel()
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            CustomCalendarView(
                selectedDate: $viewModel.selectedDate,
                onLongPress: viewModel.handleLongPress
            )
            .padding()

            CalendarHabitList(
                habits: viewModel.filteredHabits(for: habits),
                selectedDate: viewModel.selectedDate,
                errorHandler: errorHandler
            )
        }
        .background(Color.clear)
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
    .modelContainer(for: Habit.self, inMemory: true)
}
