import SwiftData
import XCTest
@testable import Poznamky

@MainActor
final class ReminderCompletionTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Prague")!
        return calendar
    }()

    override func setUp() async throws {
        container = try ModelContainer(for: Reminder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 9))!
    }

    private func insertReminder(due: Date?, rule: RepeatRule) -> Reminder {
        let reminder = Reminder(title: "Nájem", notes: "Účet", dueDate: due, hasTime: true, priority: .high, repeatRule: rule)
        context.insert(reminder)
        return reminder
    }

    private func others(than reminder: Reminder) throws -> [Reminder] {
        try context.fetch(FetchDescriptor<Reminder>()).filter { $0.id != reminder.id }
    }

    func testCompletingRepeatingReminderCreatesNextOne() throws {
        let reminder = insertReminder(due: date(2027, 1, 31), rule: .monthly)
        reminder.toggleCompletion(now: date(2027, 1, 31), calendar: calendar)

        XCTAssertTrue(reminder.isCompleted)
        XCTAssertEqual(reminder.completedAt, date(2027, 1, 31))
        let next = try XCTUnwrap(others(than: reminder).first)
        XCTAssertEqual(next.dueDate, date(2027, 2, 28))
        XCTAssertFalse(next.isCompleted)
        XCTAssertEqual(next.title, "Nájem")
        XCTAssertEqual(next.notes, "Účet")
        XCTAssertTrue(next.hasTime)
        XCTAssertEqual(next.priority, .high)
        XCTAssertEqual(next.repeatRule, .monthly)

        next.toggleCompletion(now: date(2027, 2, 28), calendar: calendar)
        XCTAssertTrue(try others(than: reminder).contains { $0.dueDate == date(2027, 3, 31) })
    }

    func testNonRepeatingOrUndatedReminderCreatesNothing() throws {
        let single = insertReminder(due: date(2027, 1, 31), rule: .none)
        single.toggleCompletion(now: date(2027, 1, 31), calendar: calendar)
        XCTAssertTrue(try others(than: single).isEmpty)
        context.delete(single)

        let undated = insertReminder(due: nil, rule: .daily)
        undated.toggleCompletion(now: date(2027, 1, 31), calendar: calendar)
        XCTAssertTrue(undated.isCompleted)
        XCTAssertTrue(try others(than: undated).isEmpty)
    }

    func testUndoRemovesUntouchedNextOccurrence() throws {
        let reminder = insertReminder(due: date(2027, 1, 4), rule: .weekly)
        reminder.toggleCompletion(now: date(2027, 1, 4), calendar: calendar)
        reminder.toggleCompletion(now: date(2027, 1, 4), calendar: calendar)

        XCTAssertFalse(reminder.isCompleted)
        XCTAssertNil(reminder.completedAt)
        XCTAssertEqual(reminder.repeatRule, .weekly)
        XCTAssertTrue(try others(than: reminder).isEmpty)
    }

    func testUndoKeepsEditedNextOccurrenceWithoutDoublingTheSeries() throws {
        let reminder = insertReminder(due: date(2027, 1, 4), rule: .weekly)
        reminder.toggleCompletion(now: date(2027, 1, 4), calendar: calendar)
        let next = try XCTUnwrap(others(than: reminder).first)
        next.notes = "Nová částka"
        reminder.toggleCompletion(now: date(2027, 1, 4), calendar: calendar)

        XCTAssertEqual(reminder.repeatRule, .none)
        XCTAssertEqual(try others(than: reminder).map(\.notes), ["Nová částka"])
        reminder.toggleCompletion(now: date(2027, 1, 4), calendar: calendar)
        XCTAssertEqual(try others(than: reminder).count, 1)
    }
}
