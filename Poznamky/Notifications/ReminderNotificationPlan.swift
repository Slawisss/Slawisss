import Foundation

/// Neměnná kopie dat připomínky, která stačí k naplánování notifikace.
struct ReminderSnapshot: Equatable {
    var id: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var hasTime: Bool
    var isCompleted: Bool
}

/// Čistá logika „kdy a na co upozornit“ – bez závislosti na UserNotifications.
enum ReminderNotificationPlan {
    /// Hodina, ve kterou se upozorní na připomínky s datem, ale bez času.
    static let defaultHour = 9

    /// iOS drží nejvýš 64 čekajících místních notifikací na aplikaci.
    static let maxPendingCount = 64

    static let identifierPrefix = "reminder-"

    struct Item: Equatable {
        var identifier: String
        var title: String
        var body: String
        var fireDate: Date
        var dateComponents: DateComponents
    }

    static func identifier(for id: UUID) -> String {
        identifierPrefix + id.uuidString
    }

    /// Okamžik upozornění, nebo `nil`, pokud připomínka nemá termín nebo už je splněná.
    static func fireDate(for reminder: ReminderSnapshot, calendar: Calendar = .current) -> Date? {
        guard let dueDate = reminder.dueDate, !reminder.isCompleted else { return nil }
        var components = calendar.dateComponents([.era, .year, .month, .day, .hour, .minute], from: dueDate)
        if !reminder.hasTime {
            components.hour = defaultHour
            components.minute = 0
        }
        return calendar.date(from: components)
    }

    /// Nejbližší budoucí notifikace seřazené podle času, omezené limitem systému.
    static func upcomingItems(for reminders: [ReminderSnapshot], now: Date = Date(), calendar: Calendar = .current) -> [Item] {
        let items = reminders.compactMap { reminder -> Item? in
            guard let fireDate = fireDate(for: reminder, calendar: calendar), fireDate > now else { return nil }
            let title = reminder.title.trimmingCharacters(in: .whitespacesAndNewlines)
            return Item(
                identifier: identifier(for: reminder.id),
                title: title.isEmpty ? "Bez názvu" : title,
                body: reminder.notes,
                fireDate: fireDate,
                dateComponents: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            )
        }
        return Array(items.sorted { $0.fireDate < $1.fireDate }.prefix(maxPendingCount))
    }

    /// Identifikátory nesplněných připomínek, jejichž termín už nastal. Jejich doručená notifikace má zůstat v centru oznámení.
    static func dueIdentifiers(for reminders: [ReminderSnapshot], now: Date = Date(), calendar: Calendar = .current) -> Set<String> {
        Set(reminders.compactMap { reminder in
            guard let fireDate = fireDate(for: reminder, calendar: calendar), fireDate <= now else { return nil }
            return identifier(for: reminder.id)
        })
    }
}
