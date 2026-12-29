import SwiftData
import SwiftUI

@main
struct HabitPlusApp: App {
    private let container: ModelContainer?
    private let containerErrorMessage: String?
    @State private var errorHandler = ErrorHandler()
    @State private var appSettings = AppSettings()
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        let schema = Schema([Habit.self, HabitEntry.self])
        let arguments = ProcessInfo.processInfo.arguments
        let isUITesting = arguments.contains("UITesting") || arguments.contains("-UITesting")
        let isDemoData = arguments.contains("--demo-data")
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isUITesting || isDemoData)

        do {
            let modelContainer = try ModelContainer(for: schema, configurations: configuration)
            if isDemoData {
                DemoDataSeeder.seedIfNeeded(in: modelContainer.mainContext)
            }
            container = modelContainer
            containerErrorMessage = nil
        } catch {
            container = nil
            containerErrorMessage = error.localizedDescription
        }

        if !arguments.contains("--skip-notifications"), !isDemoData {
            NotificationManager.registerNotificationCategories()
        }
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                ContentView()
                    .modelContainer(container)
                    .environment(errorHandler)
                    .environment(appSettings)
                    .environment(NotificationManager.shared)
                    .preferredColorScheme(appSettings.preferredColorScheme)
                    .alert("Error", isPresented: $errorHandler.isShowing) {
                        Button("OK") { errorHandler.dismiss() }
                    } message: {
                        Text(errorHandler.message ?? "An unknown error occurred")
                    }
            } else {
                ContentUnavailableView(
                    "Unable to Open Habits",
                    systemImage: "exclamationmark.triangle",
                    description: Text(
                        containerErrorMessage
                            ?? "HabitPlus could not open its local data store."
                    )
                )
            }
        }
    }
}

#if DEBUG
    @MainActor
    let previewContainer: ModelContainer? = {
        let schema = Schema([Habit.self, HabitEntry.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try? ModelContainer(for: schema, configurations: config)
    }()
#endif
