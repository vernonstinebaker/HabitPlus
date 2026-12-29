import CryptoKit
import Foundation
import Observation
import UserNotifications

// MARK: - Notification Center Abstraction

protocol NotificationCentering: Sendable {
    func authorizationStatus() async -> UNAuthorizationStatus
    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool
    func add(_ request: UNNotificationRequest) async throws
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
    func removeAllPendingNotificationRequests()
    func setNotificationCategories(_ categories: Set<UNNotificationCategory>)
}

struct SystemNotificationCenter: NotificationCentering {
    func authorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }

    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: options)
    }

    func add(_ request: UNNotificationRequest) async throws {
        try await UNUserNotificationCenter.current().add(request)
    }

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func removeAllPendingNotificationRequests() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func setNotificationCategories(_ categories: Set<UNNotificationCategory>) {
        UNUserNotificationCenter.current().setNotificationCategories(categories)
    }
}

// MARK: - Notification Manager

@MainActor
@Observable
final class NotificationManager {
    static let shared = NotificationManager()
    static let categoryIdentifier = "habit_reminder"
    static let markCompleteActionIdentifier = "mark_complete"
    static let dismissActionIdentifier = "dismiss"

    var authorizationStatus: UNAuthorizationStatus = .notDetermined
    private(set) var lastErrorMessage: String?

    private let center: any NotificationCentering

    init(center: any NotificationCentering = SystemNotificationCenter(), checkOnInit: Bool = true) {
        self.center = center
        if checkOnInit {
            Task {
                await checkAuthorizationStatus()
            }
        }
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorized || authorizationStatus == .provisional
    }

    func requestAuthorization(habits: [Habit] = []) async throws {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        let granted = try await center.requestAuthorization(options: options)
        await checkAuthorizationStatus()

        if granted, !habits.isEmpty {
            await scheduleAllHabitNotifications(for: habits)
        }
    }

    func checkAuthorizationStatus() async {
        authorizationStatus = await center.authorizationStatus()
    }

    /// Generates a stable identifier for a habit based on its name and creation date.
    /// Uses SHA-256 instead of `hashValue`, which is not stable across launches.
    func habitIdentifier(_ habit: Habit) -> String {
        let input = "\(habit.name)_\(habit.creationDate.timeIntervalSince1970)"
        let digest = SHA256.hash(data: Data(input.utf8))
        let hashString = digest.prefix(8).map { String(format: "%02x", $0) }.joined()
        return "habit_\(hashString)"
    }

    func scheduleNotification(for habit: Habit) async {
        await removeNotifications(for: habit)

        guard isAuthorized, !habit.isArchived, let reminderTime = habit.reminderTime else {
            return
        }

        let habitId = habitIdentifier(habit)
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: reminderTime)
        let minute = calendar.component(.minute, from: reminderTime)

        for day in habit.selectedDays.selectedDays {
            guard let weekday = day.weekday else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Time for \(habit.name)!"

            let streak = habit.currentStreak
            if streak > 0 {
                content.body = "Keep your \(streak)-day streak going!"
            } else {
                content.body = "Take a moment to check this one off today."
            }

            content.sound = .default
            content.userInfo = ["habitId": habitId, "habitName": habit.name]
            content.categoryIdentifier = Self.categoryIdentifier

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = minute
            dateComponents.weekday = weekday

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let identifier = "\(habitId)_\(weekday)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            do {
                try await center.add(request)
                lastErrorMessage = nil
            } catch {
                lastErrorMessage = error.localizedDescription
            }
        }
    }

    func removeNotifications(for habit: Habit) async {
        let habitId = habitIdentifier(habit)
        let identifiers = DaySelection.allCases.compactMap { day -> String? in
            guard let weekday = day.weekday else { return nil }
            return "\(habitId)_\(weekday)"
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func scheduleAllHabitNotifications(for habits: [Habit]) async {
        guard isAuthorized else { return }
        center.removeAllPendingNotificationRequests()
        for habit in habits where !habit.isArchived && habit.reminderTime != nil {
            await scheduleNotification(for: habit)
        }
    }

    func removeAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    static func registerNotificationCategories(center: any NotificationCentering = SystemNotificationCenter()) {
        let markCompleteAction = UNNotificationAction(
            identifier: markCompleteActionIdentifier,
            title: "Mark Complete",
            options: .foreground
        )

        let dismissAction = UNNotificationAction(
            identifier: dismissActionIdentifier,
            title: "Dismiss",
            options: .destructive
        )

        let category = UNNotificationCategory(
            identifier: categoryIdentifier,
            actions: [markCompleteAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        center.setNotificationCategories([category])
    }
}
