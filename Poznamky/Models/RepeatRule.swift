import Foundation

enum RepeatRule: String, Codable, CaseIterable {
    case none = "Nikdy"
    case daily = "Denně"
    case weekly = "Týdně"
    case monthly = "Měsíčně"
    case yearly = "Ročně"
}

extension RepeatRule {
    /// Nejbližší další výskyt: vždy po `dueDate` a nikdy dřív než v den `now`,
    /// takže zmeškané výskyty připomínky po termínu se přeskočí.
    ///
    /// `anchorDay` je původně zamýšlený den v měsíci. Díky němu řada 31. 1. → 28. 2.
    /// pokračuje 31. 3. a roční připomínka z 29. 2. se v přestupném roce vrátí na 29. 2.
    func nextOccurrence(after dueDate: Date, anchorDay: Int? = nil, now: Date, calendar: Calendar = .current) -> Date? {
        guard self != .none else { return nil }

        let today = calendar.startOfDay(for: now)
        // Přeskočí celé uplynulé periody najednou, cyklus pak doladí nejvýš pár kroků.
        var step = max(1, elapsedPeriods(from: calendar.startOfDay(for: dueDate), to: today, calendar: calendar))
        while let candidate = occurrence(step, from: dueDate, anchorDay: anchorDay, calendar: calendar) {
            if candidate > dueDate && candidate >= today { return candidate }
            step += 1
        }
        return nil
    }

    /// Den v měsíci, na který řada míří. Uložená kotva platí jen tehdy, když je termín
    /// zkrácený na konec měsíce; jinak termín někdo změnil a rozhoduje jeho vlastní den.
    func effectiveAnchorDay(for dueDate: Date, storedAnchorDay: Int?, calendar: Calendar = .current) -> Int? {
        guard self == .monthly || self == .yearly else { return nil }
        let day = calendar.component(.day, from: dueDate)
        guard let storedAnchorDay, storedAnchorDay > day,
              let days = calendar.range(of: .day, in: .month, for: dueDate), day == days.count else { return day }
        return storedAnchorDay
    }

    private func elapsedPeriods(from start: Date, to end: Date, calendar: Calendar) -> Int {
        switch self {
        case .none: return 0
        case .daily: return calendar.dateComponents([.day], from: start, to: end).day ?? 0
        case .weekly: return (calendar.dateComponents([.day], from: start, to: end).day ?? 0) / 7
        case .monthly: return calendar.dateComponents([.month], from: start, to: end).month ?? 0
        case .yearly: return calendar.dateComponents([.year], from: start, to: end).year ?? 0
        }
    }

    private func occurrence(_ step: Int, from dueDate: Date, anchorDay: Int?, calendar: Calendar) -> Date? {
        switch self {
        case .none: return nil
        case .daily: return calendar.date(byAdding: .day, value: step, to: dueDate)
        case .weekly: return calendar.date(byAdding: .day, value: 7 * step, to: dueDate)
        case .monthly: return clampedDate(adding: .month, value: step, to: dueDate, anchorDay: anchorDay, calendar: calendar)
        case .yearly: return clampedDate(adding: .year, value: step, to: dueDate, anchorDay: anchorDay, calendar: calendar)
        }
    }

    /// Posune termín o měsíce nebo roky a den zkrátí na poslední den cílového měsíce.
    private func clampedDate(adding component: Calendar.Component, value: Int, to dueDate: Date, anchorDay: Int?, calendar: Calendar) -> Date? {
        let day = calendar.component(.day, from: dueDate)
        guard let anchor = effectiveAnchorDay(for: dueDate, storedAnchorDay: anchorDay, calendar: calendar),
              let firstOfMonth = calendar.date(byAdding: .day, value: 1 - day, to: dueDate),
              let targetMonth = calendar.date(byAdding: component, value: value, to: firstOfMonth),
              let days = calendar.range(of: .day, in: .month, for: targetMonth) else { return nil }
        return calendar.date(byAdding: .day, value: min(anchor, days.count) - 1, to: targetMonth)
    }
}
