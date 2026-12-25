import Foundation
import UserNotifications

/// Udržuje čekající místní notifikace ve shodě s uloženými připomínkami.
@MainActor
final class ReminderNotificationScheduler {
    static let shared = ReminderNotificationScheduler()

    private let center = UNUserNotificationCenter.current()
    private var latestReminders: [ReminderSnapshot] = []
    private var generation = 0

    private init() {}

    /// Zobrazí systémovou žádost o povolení, pokud o něm uživatel ještě nerozhodl.
    func requestAuthorizationIfNeeded() async {
        guard await center.notificationSettings().authorizationStatus == .notDetermined else { return }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        if granted {
            // Bez povolení systém požadavky odmítá, proto je po udělení pošleme znovu.
            await sync(latestReminders)
        }
    }

    /// Naplánuje, přeplánuje a zruší notifikace tak, aby odpovídaly předaným připomínkám.
    func sync(_ reminders: [ReminderSnapshot]) async {
        latestReminders = reminders
        generation += 1
        let currentGeneration = generation

        let pending = await center.pendingNotificationRequests().map(\.identifier)
        let delivered = await center.deliveredNotifications().map(\.request.identifier)

        // Mezitím začala novější synchronizace, ta už pracuje s aktuálními daty.
        guard currentGeneration == generation else { return }
        apply(pending: pending, delivered: delivered)
    }

    private func apply(pending: [String], delivered: [String]) {
        let now = Date()
        let items = ReminderNotificationPlan.upcomingItems(for: latestReminders, now: now)
        let upcoming = Set(items.map(\.identifier))
        let due = ReminderNotificationPlan.dueIdentifiers(for: latestReminders, now: now)

        center.removePendingNotificationRequests(withIdentifiers: pending.filter { isReminder($0) && !upcoming.contains($0) })
        center.removeDeliveredNotifications(withIdentifiers: delivered.filter { isReminder($0) && !due.contains($0) })

        for item in items {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: item.dateComponents, repeats: false)
            // Požadavek se stejným identifikátorem nahradí ten předchozí.
            center.add(UNNotificationRequest(identifier: item.identifier, content: content, trigger: trigger))
        }
    }

    private func isReminder(_ identifier: String) -> Bool {
        identifier.hasPrefix(ReminderNotificationPlan.identifierPrefix)
    }
}

/// Zajistí, že se upozornění ukáže i tehdy, když je aplikace právě otevřená.
final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationPresenter()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
