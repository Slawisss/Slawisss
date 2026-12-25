import XCTest
@testable import Poznamky

final class RepeatRuleTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Prague")!
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private func next(_ rule: RepeatRule, _ due: Date, anchor: Int? = nil, now: Date? = nil) -> Date? {
        rule.nextOccurrence(after: due, anchorDay: anchor, now: now ?? due, calendar: calendar)
    }

    func testNoneHasNoNextOccurrence() {
        XCTAssertNil(next(.none, date(2026, 1, 1)))
    }

    func testBasicSteps() {
        XCTAssertEqual(next(.daily, date(2026, 12, 31)), date(2027, 1, 1))
        XCTAssertEqual(next(.weekly, date(2026, 12, 28)), date(2027, 1, 4))
        XCTAssertEqual(next(.monthly, date(2026, 12, 15)), date(2027, 1, 15))
        XCTAssertEqual(next(.yearly, date(2026, 5, 10)), date(2027, 5, 10))
    }

    func testMonthEndIsClampedAndThenRestored() {
        XCTAssertEqual(next(.monthly, date(2027, 1, 31)), date(2027, 2, 28))
        XCTAssertEqual(next(.monthly, date(2028, 1, 31)), date(2028, 2, 29))
        XCTAssertEqual(next(.monthly, date(2027, 2, 28), anchor: 31), date(2027, 3, 31))
        XCTAssertEqual(next(.monthly, date(2027, 3, 31), anchor: 31), date(2027, 4, 30))
        XCTAssertEqual(next(.monthly, date(2027, 2, 28)), date(2027, 3, 28))
    }

    func testAnchorIsIgnoredWhenUserMovedTheDate() {
        XCTAssertEqual(next(.monthly, date(2027, 3, 10), anchor: 31), date(2027, 4, 10))
        XCTAssertEqual(RepeatRule.monthly.effectiveAnchorDay(for: date(2027, 3, 10), storedAnchorDay: 31, calendar: calendar), 10)
        XCTAssertEqual(RepeatRule.monthly.effectiveAnchorDay(for: date(2027, 2, 28), storedAnchorDay: 31, calendar: calendar), 31)
    }

    func testLeapDayFallsBackAndReturns() {
        XCTAssertEqual(next(.yearly, date(2028, 2, 29)), date(2029, 2, 28))
        XCTAssertEqual(next(.yearly, date(2031, 2, 28), anchor: 29), date(2032, 2, 29))
    }

    func testOverdueSkipsMissedOccurrences() {
        let now = date(2026, 12, 25, 18)
        // Dnešní výskyt ještě čeká na splnění, i když jeho hodina už uplynula.
        XCTAssertEqual(next(.daily, date(2026, 12, 20), now: now), date(2026, 12, 25))
        XCTAssertEqual(next(.weekly, date(2026, 12, 7), now: now), date(2026, 12, 28))
        XCTAssertEqual(next(.monthly, date(2026, 8, 31), now: now), date(2026, 12, 31))
        XCTAssertEqual(next(.yearly, date(2020, 2, 29), now: now), date(2027, 2, 28))
    }

    func testCompletingEarlyMovesPastTheOriginalDate() {
        XCTAssertEqual(next(.weekly, date(2026, 12, 28), now: date(2026, 12, 25)), date(2027, 1, 4))
    }

    func testWallClockTimeSurvivesDaylightSavingChange() {
        // 28. 3. 2027 začíná v Praze letní čas.
        XCTAssertEqual(next(.daily, date(2027, 3, 27, 8, 30)), date(2027, 3, 28, 8, 30))
        XCTAssertEqual(next(.monthly, date(2027, 3, 15, 8, 30)), date(2027, 4, 15, 8, 30))
    }
}
