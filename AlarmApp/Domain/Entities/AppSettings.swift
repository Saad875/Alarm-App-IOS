import Foundation

struct AppSettings: Codable, Equatable {
    var snoozeMinutes: Int = 9
    var defaultSound: AlarmSound = .radar
    var use24HourClock: Bool = false
    var showBannerInForeground: Bool = true

    static let `default` = AppSettings()
}
