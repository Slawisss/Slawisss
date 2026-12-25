import Foundation
import SwiftData

extension Reminder {
    /// Jediné místo, kde se připomínka označuje jako splněná nebo nesplněná.
    ///
    /// Splněná opakovaná připomínka zůstane v historii a vedle ní vznikne další výskyt.
    func toggleCompletion(now: Date = Date(), calendar: Calendar = .current) {
        if isCompleted {
            reopen(calendar: calendar)
        } else {
            complete(now: now, calendar: calendar)
        }
    }

    private func complete(now: Date, calendar: Calendar) {
        isCompleted = true
        completedAt = now

        guard let modelContext, let next = makeNextOccurrence(now: now, calendar: calendar) else { return }
        modelContext.insert(next)
        nextOccurrenceID = next.id
    }

    /// Vrátí splnění zpět. Nedotčený další výskyt se odstraní. Pokud ho uživatel mezitím
    /// upravil nebo splnil, zůstane a řada pokračuje jen v něm, aby se nezdvojila.
    private func reopen(calendar: Calendar) {
        if let next = fetchNextOccurrence() {
            if isUntouched(next, calendar: calendar) {
                modelContext?.delete(next)
            } else {
                repeatRule = .none
            }
        }
        nextOccurrenceID = nil
        isCompleted = false
        completedAt = nil
    }

    private func makeNextOccurrence(now: Date, calendar: Calendar) -> Reminder? {
        guard let dueDate,
              let nextDate = repeatRule.nextOccurrence(after: dueDate, anchorDay: repeatAnchorDay, now: now, calendar: calendar)
        else { return nil }

        let next = Reminder(title: title, notes: notes, dueDate: nextDate, hasTime: hasTime, priority: priority, repeatRule: repeatRule)
        next.repeatAnchorDay = repeatRule.effectiveAnchorDay(for: dueDate, storedAnchorDay: repeatAnchorDay, calendar: calendar)
        return next
    }

    private func fetchNextOccurrence() -> Reminder? {
        guard let modelContext, let nextID = nextOccurrenceID else { return nil }
        let descriptor = FetchDescriptor<Reminder>(predicate: #Predicate { $0.id == nextID })
        return try? modelContext.fetch(descriptor).first
    }

    private func isUntouched(_ next: Reminder, calendar: Calendar) -> Bool {
        guard !next.isCompleted, let completedAt,
              let expected = makeNextOccurrence(now: completedAt, calendar: calendar) else { return false }
        return next.title == expected.title
            && next.notes == expected.notes
            && next.dueDate == expected.dueDate
            && next.hasTime == expected.hasTime
            && next.priorityRaw == expected.priorityRaw
            && next.repeatRuleRaw == expected.repeatRuleRaw
    }
}
