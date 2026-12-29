import SwiftData
import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(NotificationManager.self) private var notificationManager
    @Environment(\.openURL) private var openURL
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)]) private var habits: [Habit]

    @State private var showingExport = false
    @State private var notificationFeedback: String?

    private let appVersion = AppVersion.current()

    private var archivedCount: Int {
        habits.count(where: \.isArchived)
    }

    private var reminderStatusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            "Enabled"
        case .denied:
            "Disabled in Settings"
        case .notDetermined:
            "Not Requested"
        @unknown default:
            "Unknown"
        }
    }

    var body: some View {
        @Bindable var settings = settings

        Form {
            Section("Preferences") {
                Picker("Theme", selection: $settings.appearance) {
                    ForEach(AppearancePreference.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .accessibilityIdentifier("theme_picker")

                Picker("First Day of Week", selection: $settings.firstWeekday) {
                    ForEach(FirstWeekdayPreference.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .accessibilityIdentifier("first_weekday_picker")
            }
            .glassRow()

            Section("Habits") {
                NavigationLink {
                    ArchivedHabitsView()
                } label: {
                    HStack {
                        Label("Archived Habits", systemImage: "archivebox")
                        Spacer()
                        Text("\(archivedCount)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
                .accessibilityIdentifier("archived_habits_link")
            }
            .glassRow()

            Section("Reminders") {
                HStack {
                    Label("Notification Status", systemImage: "bell.badge")
                    Spacer()
                    Text(reminderStatusText)
                        .foregroundStyle(.secondary)
                }

                if notificationManager.authorizationStatus == .notDetermined {
                    Button {
                        Task { await requestReminders() }
                    } label: {
                        Label("Enable Daily Reminders", systemImage: "bell")
                    }
                } else if notificationManager.isAuthorized {
                    Button {
                        Task { await refreshReminders() }
                    } label: {
                        Label("Reschedule All Reminders", systemImage: "arrow.clockwise")
                    }
                } else if notificationManager.authorizationStatus == .denied {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        Label("Open System Settings", systemImage: "gear")
                    }
                }

                if let notificationFeedback {
                    Text(notificationFeedback)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .glassRow()

            Section("Data") {
                Button {
                    showingExport = true
                } label: {
                    Label("Export Data", systemImage: "square.and.arrow.up")
                }
                .accessibilityIdentifier("settings_export_button")
            }
            .glassRow()

            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(appVersion.displayString)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .textSelection(.enabled)
                        .accessibilityIdentifier("app_version_label")
                }

                HStack {
                    Text("Privacy")
                    Spacer()
                    Text("On-device only")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("License")
                    Spacer()
                    Text("MIT")
                        .foregroundStyle(.secondary)
                }
            }
            .glassRow()
        }
        .listSectionSpacing(.compact)
        .appFormBackground()
        .navigationTitle("Settings")
        .sheet(isPresented: $showingExport) {
            ExportView()
        }
        .task {
            await notificationManager.checkAuthorizationStatus()
        }
    }

    private func requestReminders() async {
        do {
            try await notificationManager.requestAuthorization(habits: habits)
            notificationFeedback = notificationManager.isAuthorized
                ? "Daily reminders are enabled."
                : "Notifications were not enabled."
        } catch {
            notificationFeedback = error.localizedDescription
        }
    }

    private func refreshReminders() async {
        await notificationManager.scheduleAllHabitNotifications(for: habits)
        let activeCount = habits.count(where: { !$0.isArchived && $0.reminderTime != nil })
        notificationFeedback = "Scheduled reminders for \(activeCount) active habit(s)."
    }
}

struct ArchivedHabitsView: View {
    @Query(
        filter: #Predicate<Habit> { $0.isArchived },
        sort: [SortDescriptor<Habit>(\.name, order: .forward)]
    )
    private var archivedHabits: [Habit]
    @Environment(AppSettings.self) private var settings

    var body: some View {
        List {
            if archivedHabits.isEmpty {
                ContentUnavailableView(
                    "No Archived Habits",
                    systemImage: "archivebox",
                    description: Text("Swipe left on a habit to archive it while keeping its history.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(archivedHabits) { habit in
                    NavigationLink(destination: HabitOverviewView(habit: habit)) {
                        HabitRowView(habit: habit, date: settings.dateUtils.startOfDay(for: Date()))
                    }
                    .glassRow()
                }
            }
        }
        .appFormBackground()
        .navigationTitle("Archived")
    }
}
