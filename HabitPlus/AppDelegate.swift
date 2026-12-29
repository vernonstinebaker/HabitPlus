import UIKit
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _: UIApplication,
        didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let habitId = response.notification.request.content.userInfo["habitId"] as? String
        if let habitId {
            Task { @MainActor in
                NotificationCenter.default.post(
                    name: .habitReminderTapped,
                    object: nil,
                    userInfo: ["habitId": habitId]
                )
            }
        }
        completionHandler()
    }
}

extension Notification.Name {
    static let habitReminderTapped = Notification.Name("habitReminderTapped")
}
