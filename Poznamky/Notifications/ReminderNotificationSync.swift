import SwiftUI
import SwiftData

/// Sleduje všechny připomínky a po každé změně (uložení, úprava, splnění, smazání) srovná naplánované notifikace.
private struct ReminderNotificationSync: ViewModifier {
    @Query private var reminders: [Reminder]
    @Environment(\.scenePhase) private var scenePhase

    private var snapshots: [ReminderSnapshot] {
        reminders.map(\.notificationSnapshot)
    }

    func body(content: Content) -> some View {
        let snapshots = self.snapshots
        content
            .task(id: snapshots) {
                // Krátká prodleva, aby se při psaní neplánovalo po každém písmenu.
                try? await Task.sleep(for: .milliseconds(300))
                guard !Task.isCancelled else { return }
                await ReminderNotificationScheduler.shared.sync(snapshots)
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase != .inactive else { return }
                Task { await ReminderNotificationScheduler.shared.sync(snapshots) }
            }
    }
}

extension View {
    func syncsReminderNotifications() -> some View {
        modifier(ReminderNotificationSync())
    }
}

private extension Reminder {
    var notificationSnapshot: ReminderSnapshot {
        ReminderSnapshot(id: id, title: title, notes: notes, dueDate: dueDate, hasTime: hasTime, isCompleted: isCompleted)
    }
}
