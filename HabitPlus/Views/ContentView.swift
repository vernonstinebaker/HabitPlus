import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var date = Date()

    var body: some View {
        ZStack {
            AppBackgroundGradient()
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                NavigationStack {
                    HabitListView(date: date)
                        .navigationTitle("Habits")
                        .toolbar {
                            ToolbarItem(placement: .primaryAction) {
                                Button(action: { showingAddHabit = true }) {
                                    Label("Add Habit", systemImage: "plus")
                                }
                            }
                        }
                }
                .tabItem {
                    Label("Habits", systemImage: "list.bullet")
                }
                .tag(0)

                NavigationStack {
                    CalendarView()
                }
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            HabitFormView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                date = Date()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
