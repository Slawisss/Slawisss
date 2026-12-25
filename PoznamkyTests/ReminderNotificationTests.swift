import SwiftData
import SwiftUI
import XCTest
@testable import Poznamky

@MainActor
final class ReminderNotificationTests: XCTestCase {
    private var container: ModelContainer!
    private var window: UIWindow?
    private var synced: [ReminderSnapshot]?
    private var context: ModelContext { container.mainContext }
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Prague")!
        return calendar
    }()

    override func setUp() async throws {
        container = try ModelContainer(for: Reminder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        synced = nil
    }

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
    }

    private func date(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2027, month: month, day: day, hour: hour, minute: minute))!
    }

    private func snapshot(due: Date?, hasTime: Bool, isCompleted: Bool = false) -> ReminderSnapshot {
        ReminderSnapshot(id: UUID(), title: "Nájem", notes: "", dueDate: due, hasTime: hasTime, isCompleted: isCompleted)
    }

    private func upcoming(_ reminders: [ReminderSnapshot], now: Date) -> [ReminderNotificationPlan.Item] {
        ReminderNotificationPlan.upcomingItems(for: reminders, now: now, calendar: calendar)
    }

    // MARK: - Plán

    func testFireDateUsesTimeOrDefaultHour() {
        let now = date(3, 1, 8)
        XCTAssertEqual(upcoming([snapshot(due: date(3, 1, 14, 30), hasTime: true)], now: now).first?.fireDate, date(3, 1, 14, 30))
        XCTAssertEqual(upcoming([snapshot(due: date(3, 1, 23), hasTime: false)], now: now).first?.fireDate, date(3, 1, 9))
    }

    func testPastCompletedAndUndatedRemindersAreNotPlanned() {
        let reminders = [
            snapshot(due: date(3, 1, 23), hasTime: false),
            snapshot(due: date(4, 1, 9), hasTime: true, isCompleted: true),
            snapshot(due: nil, hasTime: false)
        ]
        XCTAssertTrue(upcoming(reminders, now: date(3, 1, 10)).isEmpty)
    }

    func testOnlyNearestNotificationsWithinSystemLimitArePlanned() {
        let reminders = (0..<80).reversed().map { snapshot(due: date(4, 1, 0).addingTimeInterval(Double($0) * 3600), hasTime: true) }
        let items = upcoming(reminders, now: date(3, 1, 8))
        XCTAssertEqual(items.count, 64)
        XCTAssertEqual(items.first?.fireDate, date(4, 1, 0))
    }

    // MARK: - Synchronizace s opakováním

    /// Zobrazí skutečný modifikátor nad testovacím úložištěm a zachytává, co by předal plánovači.
    private func startSync() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let view = Color.clear
            .modifier(ReminderNotificationSync { [weak self] in self?.synced = $0 })
            .modelContainer(container)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        self.window = window
    }

    private func assertPlanned(_ expected: [Reminder], file: StaticString = #filePath, line: UInt = #line) async throws {
        let expectedIDs = Set(expected.map { ReminderNotificationPlan.identifier(for: $0.id) })
        var planned: Set<String>?
        for _ in 0..<100 {
            planned = synced.map { Set(ReminderNotificationPlan.upcomingItems(for: $0).map(\.identifier)) }
            if planned == expectedIDs { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("Naplánováno \(String(describing: planned)), očekáváno \(expectedIDs)", file: file, line: line)
    }

    private func insertRepeatingReminder() -> Reminder {
        let reminder = Reminder(title: "Nájem", dueDate: Date().adding(days: 1), hasTime: true, repeatRule: .weekly)
        context.insert(reminder)
        return reminder
    }

    private func nextOccurrence(of reminder: Reminder) throws -> Reminder {
        try XCTUnwrap(context.fetch(FetchDescriptor<Reminder>()).first { $0.id == reminder.nextOccurrenceID })
    }

    func testCompletingRepeatingReminderMovesNotificationToNextOccurrenceAndBack() async throws {
        let reminder = insertRepeatingReminder()
        try startSync()
        try await assertPlanned([reminder])

        reminder.toggleCompletion()
        let next = try nextOccurrence(of: reminder)
        try await assertPlanned([next])

        reminder.toggleCompletion()
        try await assertPlanned([reminder])
    }

    func testReopeningKeepsNotificationOfEditedNextOccurrence() async throws {
        let reminder = insertRepeatingReminder()
        try startSync()
        reminder.toggleCompletion()
        let next = try nextOccurrence(of: reminder)
        next.notes = "Nová částka"
        try await assertPlanned([next])

        reminder.toggleCompletion()
        try await assertPlanned([reminder, next])
    }
}
