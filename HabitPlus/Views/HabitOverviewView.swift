import SwiftUI
import SwiftData

struct HabitOverviewView: View {
    @State private var viewModel: HabitOverviewViewModel
    
    init(habit: Habit) {
        _viewModel = State(wrappedValue: DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit))
    }
    
    var body: some View {
        ZStack {
            AppBackgroundGradient()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 8) {
                    HStack {
                        Button(action: { viewModel.navigateYear(forward: false) }) {
                            Image(systemName: "chevron.left")
                        }
                        .accessibility(identifier: "previous_year_button")
                        
                        Text(String(viewModel.selectedYear))
                            .font(.title2)
                            .fontWeight(.bold)
                            .accessibility(identifier: "year_label")
                        
                        Button(action: { viewModel.navigateYear(forward: true) }) {
                            Image(systemName: "chevron.right")
                        }
                        .disabled(viewModel.selectedYear >= Calendar.current.component(.year, from: Date()))
                        .accessibility(identifier: "next_year_button")
                    }
                    .padding(.top, 8)
                    
                    VStack(spacing: 4) {
                        ForEach(0..<4) { quarterIndex in
                            HStack(spacing: 6) {
                                ForEach(1...3, id: \.self) { monthOffset in
                                    let month = quarterIndex * 3 + monthOffset
                                    MonthGridView(habit: viewModel.habit,
                                                 year: viewModel.selectedYear,
                                                 month: month)
                                        .frame(height: 130)
                                        .id("\(viewModel.selectedYear)_\(month)_\(viewModel.habit.id)")
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                    .background(Color.clear)
                    .animation(.easeInOut, value: viewModel.selectedYear)
                    
                    VStack(spacing: 12) {
                        let streakInfo = viewModel.getStreakInfo()
                        HStack(spacing: 40) {
                            VStack(spacing: 4) {
                                Text("\(streakInfo.currentStreak)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                Text("Current Streak")
                                    .font(.caption)
                            }
                            
                            VStack(spacing: 4) {
                                Text("\(streakInfo.longestStreak)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                Text("Longest Streak")
                                    .font(.caption)
                            }
                        }
                        .padding()
                        .glassCard()
                    }
                    .padding(.bottom, 8)
                }
                .padding(2)
            }
        }
        .navigationTitle(viewModel.habit.name)
    }
}

