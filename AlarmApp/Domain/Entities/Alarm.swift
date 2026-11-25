import Foundation

struct Alarm: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var hour: Int
    var minute: Int
    var label: String = "Alarm"
    var repeatDays: Set<Weekday> = []
    var sound: AlarmSound = .radar
    var snoozeEnabled: Bool = true
    var isEnabled: Bool = true

    var isRepeating: Bool { !repeatDays.isEmpty }

    /// Today's date at the alarm's hour and minute (handy for pickers and formatting).
    var timeDate: Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }

    /// Minutes since midnight, used for sorting.
    var minutesOfDay: Int { hour * 60 + minute }
}
