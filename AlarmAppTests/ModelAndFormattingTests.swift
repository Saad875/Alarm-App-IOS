import XCTest
@testable import AlarmApp

final class ModelTests: XCTestCase {
    func testAlarmMinutesOfDayAndRepeating() {
        let alarm = Alarm(hour: 13, minute: 45)
        XCTAssertEqual(alarm.minutesOfDay, 825)
        XCTAssertFalse(alarm.isRepeating)
        XCTAssertTrue(Alarm(hour: 6, minute: 0, repeatDays: [.monday]).isRepeating)
    }

    func testAlarmIsCodable() throws {
        let alarm = Alarm(hour: 6, minute: 30, label: "Run", repeatDays: Weekday.weekend, sound: .beacon, snoozeEnabled: false)
        let decoded = try JSONDecoder().decode(Alarm.self, from: JSONEncoder().encode(alarm))
        XCTAssertEqual(decoded, alarm)
    }

    func testWeekdaySummaries() {
        XCTAssertEqual(Set<Weekday>().summary, "Never")
        XCTAssertEqual(Weekday.everyDay.summary, "Every day")
        XCTAssertEqual(Weekday.weekdays.summary, "Weekdays")
        XCTAssertEqual(Weekday.weekend.summary, "Weekends")
        let custom: Set<Weekday> = [.wednesday, .monday]
        XCTAssertEqual(custom.summary, "\(Weekday.monday.shortName) \(Weekday.wednesday.shortName)")
    }

    func testWeekdayRawValuesMatchCalendar() {
        XCTAssertEqual(Weekday.sunday.rawValue, 1)
        XCTAssertEqual(Weekday.saturday.rawValue, 7)
        XCTAssertLessThan(Weekday.monday, Weekday.friday)
    }
}

final class TimeFormattingTests: XCTestCase {
    func testTwelveHourClock() {
        XCTAssertEqual(TimeFormatting.clock(hour: 0, minute: 5, use24Hour: false).time, "12:05")
        XCTAssertEqual(TimeFormatting.clock(hour: 0, minute: 5, use24Hour: false).period, "AM")
        XCTAssertEqual(TimeFormatting.clock(hour: 12, minute: 0, use24Hour: false).period, "PM")
        XCTAssertEqual(TimeFormatting.clock(hour: 19, minute: 30, use24Hour: false).time, "7:30")
    }

    func testTwentyFourHourClock() {
        let result = TimeFormatting.clock(hour: 7, minute: 5, use24Hour: true)
        XCTAssertEqual(result.time, "07:05")
        XCTAssertNil(result.period)
    }

    func testStopwatchFormat() {
        XCTAssertEqual(TimeFormatting.stopwatch(0), "00:00.00")
        XCTAssertEqual(TimeFormatting.stopwatch(83.456), "01:23.45")
        XCTAssertEqual(TimeFormatting.stopwatch(-5), "00:00.00")
    }

    func testCountdownFormat() {
        XCTAssertEqual(TimeFormatting.countdown(123), "02:03")
        XCTAssertEqual(TimeFormatting.countdown(3723), "1:02:03")
        XCTAssertEqual(TimeFormatting.countdown(0.2), "00:01", "Partial seconds round up")
    }
}
