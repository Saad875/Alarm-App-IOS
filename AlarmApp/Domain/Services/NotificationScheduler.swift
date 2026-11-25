import Foundation

/// Abstraction over local notifications so the Domain layer does not depend on UserNotifications.
protocol NotificationScheduler {
    func requestAuthorization() async -> Bool
    func isAuthorized() async -> Bool

    func schedule(alarm: Alarm, snoozeMinutes: Int) async
    func cancel(alarmID: UUID)
    /// IDs of alarms that still have a pending (future) notification.
    func pendingAlarmIDs() async -> Set<UUID>

    func schedule(reminder: Reminder) async
    func cancel(reminderID: UUID)

    func scheduleTimerEnd(after seconds: TimeInterval, sound: AlarmSound) async
    func cancelTimerEnd()
}
