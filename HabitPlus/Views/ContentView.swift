import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppSettings.self) private var settings

    @State private var showingAddHabit = false
    @State private var showingExport = false
    @State private var showingArchived = false
    @State private var selectedTab = 0
    @State private var today = Date()

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HabitListView(
                    date: today,
                    showingArchived: $showingArchived,
                    onAddHabit: { showingAddHabit = true }
                )
                .navigationTitle(showingArchived ? "Archived" : "Habits")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            showingExport = true
                        } label: {
                            Label("Export", systemImage: "square.and.arrow.up")
                        }
                        .accessibilityIdentifier("export_button")
                    }

                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            showingArchived.toggle()
                        } label: {
                            Label(
                                showingArchived ? "Show Active" : "Show Archived",
                                systemImage: showingArchived ? "archivebox.fill" : "archivebox"
                            )
                        }
                        .accessibilityIdentifier("toggle_archived_view")

                        Button {
                            showingAddHabit = true
                        } label: {
                            Label("Add Habit", systemImage: "plus")
                        }
                        .accessibilityIdentifier("add_habit_button")
                    }
                }
            }
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
            .tag(0)

            NavigationStack {
                CalendarView(referenceDate: today)
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(1)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
            .tag(2)
        }
        .sheet(isPresented: $showingAddHabit) {
            HabitFormView()
        }
        .sheet(isPresented: $showingExport) {
            ExportView()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            let now = Date()
            if !settings.dateUtils.isDate(today, inSameDayAs: now) {
                today = now
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .habitReminderTapped)) { _ in
            showingArchived = false
            selectedTab = 0
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Habit.self, HabitEntry.self], inMemory: true)
        .environment(AppSettings())
        .environment(ErrorHandler())
        .environment(NotificationManager.shared)
}
