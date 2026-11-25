import Foundation

/// Day of the week. Raw values match `Calendar` weekday numbers (1 = Sunday).
enum Weekday: Int, Codable, CaseIterable, Identifiable, Comparable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    var shortName: String { Calendar.current.shortWeekdaySymbols[rawValue - 1] }
    var veryShortName: String { Calendar.current.veryShortWeekdaySymbols[rawValue - 1] }

    static func < (lhs: Weekday, rhs: Weekday) -> Bool { lhs.rawValue < rhs.rawValue }

    static let weekdays: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    static let weekend: Set<Weekday> = [.saturday, .sunday]
    static let everyDay: Set<Weekday> = Set(Weekday.allCases)
}

extension Set where Element == Weekday {
    /// Human readable summary, e.g. "Weekdays", "Every day", "Mon Wed".
    var summary: String {
        if isEmpty { return "Never" }
        if self == Weekday.everyDay { return "Every day" }
        if self == Weekday.weekdays { return "Weekdays" }
        if self == Weekday.weekend { return "Weekends" }
        return sorted().map(\.shortName).joined(separator: " ")
    }
}
