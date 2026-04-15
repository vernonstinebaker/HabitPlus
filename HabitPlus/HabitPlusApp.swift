import SwiftUI
import SwiftData
import UserNotifications
import CryptoKit

// MARK: - Notification Manager

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    private init() {
        checkAuthorizationStatus()
    }
    
    func requestAuthorization() async throws {
        let center = UNUserNotificationCenter.current()
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        
        let granted = try await center.requestAuthorization(options: options)
        checkAuthorizationStatus()
        
        if granted {
            await scheduleAllHabitNotifications()
        }
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
    }
    
    var isAuthorized: Bool {
        authorizationStatus == .authorized
    }
    
    /// Generate a stable identifier for a habit based on its name and creation date.
    /// Uses a deterministic hash (SHA256) instead of `hashValue` which is not stable across launches.
    private func habitIdentifier(_ habit: Habit) -> String {
        let input = "\(habit.name)_\(habit.creationDate.timeIntervalSince1970)"
        let digest = SHA256.hash(data: Data(input.utf8))
        let hashString = digest.prefix(8).map { String(format: "%02x", $0) }.joined()
        return "habit_\(hashString)"
    }
    
    func scheduleNotification(for habit: Habit) async {
        guard isAuthorized, let reminderTime = habit.reminderTime else {
            return
        }
        
        let center = UNUserNotificationCenter.current()
        await removeNotifications(for: habit)
        
        let habitId = habitIdentifier(habit)
        
        for day in habit.selectedDays.selectedDays {
            let content = UNMutableNotificationContent()
            content.title = "Time for \(habit.name)!"
            
            let streak = habit.currentStreak
            if streak > 0 {
                content.body = "Keep your \(streak)-day streak going! 💪"
            } else {
                content.body = "Let's build this habit together! 🚀"
            }
            
            content.sound = .default
            content.userInfo = ["habitId": habitId, "habitName": habit.name]
            content.categoryIdentifier = "habit_reminder"
            
            var dateComponents = DateComponents()
            dateComponents.hour = Calendar.current.component(.hour, from: reminderTime)
            dateComponents.minute = Calendar.current.component(.minute, from: reminderTime)
            dateComponents.weekday = day.weekday
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let identifier = "\(habitId)_\(day.weekday ?? 0)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            do {
                try await center.add(request)
            } catch {
                print("Failed to schedule notification: \(error)")
            }
        }
    }
    
    func removeNotifications(for habit: Habit) async {
        let center = UNUserNotificationCenter.current()
        let habitId = habitIdentifier(habit)
        let identifiers = DaySelection.allCases.map { "\(habitId)_\($0.weekday ?? 0)" }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    func scheduleAllHabitNotifications() async {
        guard isAuthorized else { return }
    }
    
    func removeAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    static func registerNotificationCategories() {
        let markCompleteAction = UNNotificationAction(
            identifier: "mark_complete",
            title: "Mark Complete",
            options: .foreground
        )
        
        let dismissAction = UNNotificationAction(
            identifier: "dismiss",
            title: "Dismiss",
            options: .destructive
        )
        
        let category = UNNotificationCategory(
            identifier: "habit_reminder",
            actions: [markCompleteAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        if let habitId = userInfo["habitId"] as? String {
            NotificationCenter.default.post(
                name: .habitReminderTapped,
                object: nil,
                userInfo: ["habitId": habitId]
            )
        }
        
        completionHandler()
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let habitReminderTapped = Notification.Name("habitReminderTapped")
}

// MARK: - Main App

@main
struct HabitPlusApp: App {
    let container: ModelContainer
    @State private var errorHandler = ErrorHandler()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
let schema = Schema([Habit.self, HabitEntry.self])
        let isUITesting = ProcessInfo.processInfo.arguments.contains("UITesting")
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isUITesting)
        
        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error.localizedDescription)")
        }
        
        NotificationManager.registerNotificationCategories()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .environment(errorHandler)
                .task {
                    await requestNotificationPermission()
                }
                .alert("Error", isPresented: $errorHandler.isShowing) {
                    Button("OK") { errorHandler.isShowing = false }
                } message: {
                    Text(errorHandler.message ?? "An unknown error occurred")
                }
        }
    }
    
    private func requestNotificationPermission() async {
        do {
            try await NotificationManager.shared.requestAuthorization()
        } catch {
            print("Failed to request notification permission: \(error)")
        }
    }
}

#if DEBUG
@MainActor
let previewContainer: ModelContainer = {
    let schema = Schema([Habit.self, HabitEntry.self])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    
    do {
        let container = try ModelContainer(for: schema, configurations: config)
        return container
    } catch {
        fatalError("Failed to create preview container: \(error.localizedDescription)")
    }
}()
#endif
