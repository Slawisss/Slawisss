import Foundation
import SwiftData

@Model
final class CalendarEvent {
    var id: UUID
    var title: String
    var notes: String
    var location: String
    var startDate: Date
    var endDate: Date
    var isAllDay: Bool
    var colorHex: String
    var createdAt: Date

    init(title: String, notes: String = "", location: String = "", startDate: Date, endDate: Date, isAllDay: Bool = false, colorHex: String = "#0A84FF") {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.location = location
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.colorHex = colorHex
        self.createdAt = Date()
    }
}
