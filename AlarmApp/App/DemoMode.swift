#if DEBUG
import Foundation

/// Debug-only "demo mode" used to capture App Store / README screenshots.
///
/// Launch the app with `-demoMode YES` to start with sample alarms and reminders
/// (stored in a temporary folder, so your real data is untouched) and without the
/// notification permission prompt. Add `-demoTab <0-4>` to open a specific tab.
enum DemoMode {
    static var isEnabled: Bool { UserDefaults.standard.bool(forKey: "demoMode") }
    static var initialTab: Int { UserDefaults.standard.integer(forKey: "demoTab") }

    /// A fresh temporary folder filled with sample data.
    static func makeDataDirectory() -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("demo-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? JSONFileStore<Alarm>(fileName: "alarms.json", directory: folder).save(sampleAlarms)
        try? JSONFileStore<Reminder>(fileName: "reminders.json", directory: folder).save(sampleReminders)
        return folder
    }

    static let sampleAlarms: [Alarm] = [
        Alarm(hour: 6, minute: 30, label: "Morning run", repeatDays: Weekday.weekdays, sound: .beacon),
        Alarm(hour: 7, minute: 15, label: "Wake up", repeatDays: Weekday.everyDay),
        Alarm(hour: 9, minute: 0, label: "Weekend lie-in", repeatDays: Weekday.weekend, sound: .chimes, isEnabled: false),
        Alarm(hour: 13, minute: 45, label: "Team meeting", sound: .digital),
        Alarm(hour: 22, minute: 30, label: "Wind down", repeatDays: [.sunday, .monday, .tuesday, .wednesday, .thursday], sound: .classic, isEnabled: false),
    ]

    static var sampleReminders: [Reminder] {
        let now = Date()
        func at(days: Int, hour: Int, minute: Int = 0) -> Date {
            let day = Calendar.current.date(byAdding: .day, value: days, to: now) ?? now
            return Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }
        return [
            Reminder(title: "Call the dentist", notes: "Book a check-up", dueDate: at(days: 0, hour: 17, minute: 30)),
            Reminder(title: "Pay electricity bill", dueDate: at(days: 1, hour: 10)),
            Reminder(title: "Pick up groceries", notes: "Milk, eggs, bread", dueDate: at(days: 2, hour: 18)),
            Reminder(title: "Water the plants", dueDate: at(days: -1, hour: 9), isCompleted: true),
        ]
    }
}

/// Notification scheduler that does nothing and always reports permission as granted.
final class DemoNotificationScheduler: NotificationScheduler {
    func requestAuthorization() async -> Bool { true }
    func isAuthorized() async -> Bool { true }
    func schedule(alarm: Alarm, snoozeMinutes: Int) async {}
    func cancel(alarmID: UUID) {}
    func pendingAlarmIDs() async -> Set<UUID> { Set(DemoMode.sampleAlarms.map(\.id)) }
    func schedule(reminder: Reminder) async {}
    func cancel(reminderID: UUID) {}
    func scheduleTimerEnd(after seconds: TimeInterval, sound: AlarmSound) async {}
    func cancelTimerEnd() {}
}
#endif
