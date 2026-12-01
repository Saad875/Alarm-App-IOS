import Foundation
@testable import AlarmApp

final class InMemoryAlarmRepository: AlarmRepository {
    var alarms: [Alarm]
    init(_ alarms: [Alarm] = []) { self.alarms = alarms }

    func fetchAll() throws -> [Alarm] { alarms }
    func save(_ alarm: Alarm) throws {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm
        } else {
            alarms.append(alarm)
        }
    }
    func delete(id: UUID) throws { alarms.removeAll { $0.id == id } }
}

final class InMemoryReminderRepository: ReminderRepository {
    var reminders: [Reminder]
    init(_ reminders: [Reminder] = []) { self.reminders = reminders }

    func fetchAll() throws -> [Reminder] { reminders }
    func save(_ reminder: Reminder) throws {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
        } else {
            reminders.append(reminder)
        }
    }
    func delete(id: UUID) throws { reminders.removeAll { $0.id == id } }
}

final class InMemorySettingsRepository: SettingsRepository {
    var settings: AppSettings
    init(_ settings: AppSettings = .default) { self.settings = settings }

    func load() -> AppSettings { settings }
    func save(_ settings: AppSettings) { self.settings = settings }
}

/// Records every call so tests can check what was scheduled or cancelled.
final class SpyNotificationScheduler: NotificationScheduler {
    var authorized = true
    var pending: Set<UUID> = []

    private(set) var scheduledAlarms: [(alarm: Alarm, snoozeMinutes: Int)] = []
    private(set) var cancelledAlarmIDs: [UUID] = []
    private(set) var scheduledReminders: [Reminder] = []
    private(set) var cancelledReminderIDs: [UUID] = []
    private(set) var timerEnds: [TimeInterval] = []
    private(set) var timerCancelCount = 0

    func requestAuthorization() async -> Bool { authorized }
    func isAuthorized() async -> Bool { authorized }
    func schedule(alarm: Alarm, snoozeMinutes: Int) async { scheduledAlarms.append((alarm, snoozeMinutes)) }
    func cancel(alarmID: UUID) { cancelledAlarmIDs.append(alarmID) }
    func pendingAlarmIDs() async -> Set<UUID> { pending }
    func schedule(reminder: Reminder) async { scheduledReminders.append(reminder) }
    func cancel(reminderID: UUID) { cancelledReminderIDs.append(reminderID) }
    func scheduleTimerEnd(after seconds: TimeInterval, sound: AlarmSound) async { timerEnds.append(seconds) }
    func cancelTimerEnd() { timerCancelCount += 1 }
}
