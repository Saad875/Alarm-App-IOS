import Foundation

enum TimeFormatting {
    /// "7:05" + "AM", or "19:05" + nil in 24-hour mode.
    static func clock(hour: Int, minute: Int, use24Hour: Bool) -> (time: String, period: String?) {
        if use24Hour {
            return (String(format: "%02d:%02d", hour, minute), nil)
        }
        let displayHour = hour % 12 == 0 ? 12 : hour % 12
        return (String(format: "%d:%02d", displayHour, minute), hour < 12 ? "AM" : "PM")
    }

    /// "01:23.45" (minutes:seconds.hundredths)
    static func stopwatch(_ interval: TimeInterval) -> String {
        let hundredths = Int((max(0, interval) * 100).rounded(.down))
        let minutes = hundredths / 6000
        let seconds = (hundredths / 100) % 60
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths % 100)
    }

    /// "1:02:03" or "02:03"
    static func countdown(_ interval: TimeInterval) -> String {
        let total = Int(max(0, interval).rounded(.up))
        let hours = total / 3600
        let minutes = (total / 60) % 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
