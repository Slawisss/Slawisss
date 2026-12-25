import Foundation
import SwiftData

enum Priority: Int, Codable, CaseIterable, Comparable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3

    var label: String {
        switch self {
        case .none: return "Bez priority"
        case .low: return "Nízká"
        case .medium: return "Střední"
        case .high: return "Vysoká"
        }
    }

    var colorHex: String {
        switch self {
        case .none: return "#8E8E93"
        case .low: return "#34C759"
        case .medium: return "#FF9F0A"
        case .high: return "#FF3B30"
        }
    }

    static func < (lhs: Priority, rhs: Priority) -> Bool { lhs.rawValue < rhs.rawValue }
}

@Model
final class Reminder {
    var id: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var hasTime: Bool
    var isCompleted: Bool
    var completedAt: Date?
    var priorityRaw: Int
    var repeatRuleRaw: String
    var createdAt: Date
    /// Zamýšlený den v měsíci, když je termín zkrácený na konec kratšího měsíce.
    var repeatAnchorDay: Int?
    /// `id` dalšího výskytu, který vznikl splněním této připomínky.
    var nextOccurrenceID: UUID?

    init(title: String, notes: String = "", dueDate: Date? = nil, hasTime: Bool = false, priority: Priority = .none, repeatRule: RepeatRule = .none) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.hasTime = hasTime
        self.isCompleted = false
        self.completedAt = nil
        self.priorityRaw = priority.rawValue
        self.repeatRuleRaw = repeatRule.rawValue
        self.createdAt = Date()
        self.repeatAnchorDay = nil
        self.nextOccurrenceID = nil
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .none }
        set { priorityRaw = newValue.rawValue }
    }

    var repeatRule: RepeatRule {
        get { RepeatRule(rawValue: repeatRuleRaw) ?? .none }
        set { repeatRuleRaw = newValue.rawValue }
    }

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < Calendar.current.startOfDay(for: Date())
    }
}
