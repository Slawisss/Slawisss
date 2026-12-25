import SwiftUI
import SwiftData
import UserNotifications

@main
struct PoznamkyApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Note.self,
            Folder.self,
            Reminder.self,
            CalendarEvent.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Nepodařilo se vytvořit ModelContainer: \(error)")
        }
    }()

    init() {
        UNUserNotificationCenter.current().delegate = NotificationPresenter.shared
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .syncsReminderNotifications()
        }
        .modelContainer(sharedModelContainer)
    }
}
