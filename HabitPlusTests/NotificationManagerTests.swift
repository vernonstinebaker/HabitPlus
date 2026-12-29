import Foundation
@testable import HabitPlus
import SwiftUI
import Testing
import UserNotifications

private final class FakeNotificationCenter: NotificationCentering, @unchecked Sendable {
    var status: UNAuthorizationStatus
    var grantRequest: Bool
    private(set) var addedRequests: [UNNotificationRequest] = []
    private(set) var removedIdentifiers: [String] = []
    private(set) var removedAllCount = 0
    private(set) var registeredCategories: Set<UNNotificationCategory> = []

    init(status: UNAuthorizationStatus = .notDetermined, grantRequest: Bool = true) {
        self.status = status
        self.grantRequest = grantRequest
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        status
    }

    func requestAuthorization(options _: UNAuthorizationOptions) async throws -> Bool {
        status = grantRequest ? .authorized : .denied
        return grantRequest
    }

    func add(_ request: UNNotificationRequest) async throws {
        addedRequests.append(request)
    }

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        removedIdentifiers.append(contentsOf: identifiers)
    }

    func removeAllPendingNotificationRequests() {
        removedAllCount += 1
    }

    func setNotificationCategories(_ categories: Set<UNNotificationCategory>) {
        registeredCategories = categories
    }
}

@Suite("Notification Manager Tests")
@MainActor
struct NotificationManagerTests {
    @Test("Authorization status reflects notification center settings")
    func authorizationStatusCheck() async {
        let fake = FakeNotificationCenter(status: .denied)
        let manager = NotificationManager(center: fake, checkOnInit: false)

        await manager.checkAuthorizationStatus()
        #expect(manager.authorizationStatus == .denied)
        #expect(!manager.isAuthorized)

        fake.status = .authorized
        await manager.checkAuthorizationStatus()
        #expect(manager.isAuthorized)
    }

    @Test("Schedules reminders only for active habits with selected days when authorized")
    func scheduleOnlyAuthorizedActiveHabits() async throws {
        let fake = FakeNotificationCenter(status: .authorized)
        let manager = NotificationManager(center: fake, checkOnInit: false)
        await manager.checkAuthorizationStatus()

        let reminder = try #require(Calendar.current.date(bySettingHour: 8, minute: 30, second: 0, of: Date()))
        let activeHabit = Habit(
            name: "Stretch",
            desc: "Morning mobility",
            color: .green,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: [.monday, .wednesday, .friday],
            reminderTime: reminder
        )
        let archivedHabit = Habit(
            name: "Old Habit",
            desc: "Archived",
            color: .gray,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            reminderTime: reminder,
            isArchived: true
        )

        await manager.scheduleAllHabitNotifications(for: [activeHabit, archivedHabit])
        #expect(fake.removedAllCount == 1)
        #expect(fake.addedRequests.count == 3)
        #expect(fake.addedRequests.allSatisfy { $0.content.title == "Time for Stretch!" })
    }

    @Test("Skips scheduling when unauthorized and still clears old identifiers")
    func skipsSchedulingWhenUnauthorized() async throws {
        let fake = FakeNotificationCenter(status: .denied)
        let manager = NotificationManager(center: fake, checkOnInit: false)
        await manager.checkAuthorizationStatus()

        let reminder = try #require(Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()))
        let habit = Habit(
            name: "Read",
            desc: "20 pages",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .weekdays,
            reminderTime: reminder
        )

        await manager.scheduleNotification(for: habit)
        #expect(fake.addedRequests.isEmpty)
        #expect(fake.removedIdentifiers.count == 7)
    }

    @Test("Habit identifier is deterministic across instances with same name and creation date")
    func habitIdentifierIsDeterministic() {
        let fake = FakeNotificationCenter()
        let manager = NotificationManager(center: fake, checkOnInit: false)
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)

        let first = Habit(
            name: "Journal",
            desc: "Evening",
            color: .purple,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            creationDate: fixedDate
        )
        let second = Habit(
            name: "Journal",
            desc: "Updated description",
            color: .orange,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            creationDate: fixedDate
        )

        #expect(manager.habitIdentifier(first) == manager.habitIdentifier(second))
        #expect(manager.habitIdentifier(first).hasPrefix("habit_"))
    }

    @Test("Registers habit_reminder category with mark_complete and dismiss actions")
    func registersNotificationCategory() {
        let fake = FakeNotificationCenter()
        NotificationManager.registerNotificationCategories(center: fake)

        let category = fake.registeredCategories.first { $0.identifier == NotificationManager.categoryIdentifier }
        #expect(category != nil)
        let actionIds = Set(category?.actions.map(\.identifier) ?? [])
        #expect(actionIds == [
            NotificationManager.markCompleteActionIdentifier,
            NotificationManager.dismissActionIdentifier
        ])
    }
}
