import Foundation
import UserNotifications

/// `NotificationScheduler` built on `UNUserNotificationCenter`.
/// Also acts as the notification delegate, so it handles the Snooze button.
final class LocalNotificationService: NSObject, NotificationScheduler, UNUserNotificationCenterDelegate {
    private enum Key {
        static let alarmCategory = "ALARM"
        static let alarmNoSnoozeCategory = "ALARM_NO_SNOOZE"
        static let snoozeAction = "SNOOZE"
        static let stopAction = "STOP"
        static let alarmID = "alarmID"
        static let snoozeMinutes = "snoozeMinutes"
        static let timerRequest = "timer.end"
    }

    private let center: UNUserNotificationCenter
    private let settingsRepository: SettingsRepository

    init(center: UNUserNotificationCenter = .current(), settingsRepository: SettingsRepository) {
        self.center = center
        self.settingsRepository = settingsRepository
        super.init()
        center.delegate = self
        registerCategories()
    }

    // MARK: - Permission

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func isAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    // MARK: - Alarms

    func schedule(alarm: Alarm, snoozeMinutes: Int) async {
        cancel(alarmID: alarm.id)
        guard alarm.isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = alarm.label.isEmpty ? "Alarm" : alarm.label
        content.body = alarm.isRepeating ? "Repeats: \(alarm.repeatDays.summary)" : "Time to wake up!"
        content.sound = notificationSound(for: alarm.sound)
        content.categoryIdentifier = alarm.snoozeEnabled ? Key.alarmCategory : Key.alarmNoSnoozeCategory
        content.userInfo = [Key.alarmID: alarm.id.uuidString, Key.snoozeMinutes: snoozeMinutes]

        var requests: [UNNotificationRequest] = []
        if alarm.repeatDays.isEmpty {
            var components = DateComponents()
            components.hour = alarm.hour
            components.minute = alarm.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            requests.append(UNNotificationRequest(identifier: requestID(alarm.id, "once"), content: content, trigger: trigger))
        } else {
            for day in alarm.repeatDays {
                var components = DateComponents()
                components.weekday = day.rawValue
                components.hour = alarm.hour
                components.minute = alarm.minute
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                requests.append(UNNotificationRequest(identifier: requestID(alarm.id, "\(day.rawValue)"), content: content, trigger: trigger))
            }
        }

        for request in requests {
            try? await center.add(request)
        }
    }

    func cancel(alarmID: UUID) {
        let suffixes = ["once", "snooze"] + Weekday.allCases.map { "\($0.rawValue)" }
        let ids = suffixes.map { requestID(alarmID, $0) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    func pendingAlarmIDs() async -> Set<UUID> {
        let requests = await center.pendingNotificationRequests()
        let ids = requests.compactMap { request -> UUID? in
            guard let value = request.content.userInfo[Key.alarmID] as? String else { return nil }
            return UUID(uuidString: value)
        }
        return Set(ids)
    }

    // MARK: - Reminders

    func schedule(reminder: Reminder) async {
        cancel(reminderID: reminder.id)
        guard reminder.notifyEnabled, !reminder.isCompleted, reminder.dueDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.notes.isEmpty ? "Reminder" : reminder.notes
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.dueDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: reminderRequestID(reminder.id), content: content, trigger: trigger))
    }

    func cancel(reminderID: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [reminderRequestID(reminderID)])
    }

    // MARK: - Timer

    func scheduleTimerEnd(after seconds: TimeInterval, sound: AlarmSound) async {
        cancelTimerEnd()
        let content = UNMutableNotificationContent()
        content.title = "Timer"
        content.body = "Your timer has finished."
        content.sound = notificationSound(for: sound)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        try? await center.add(UNNotificationRequest(identifier: Key.timerRequest, content: content, trigger: trigger))
    }

    func cancelTimerEnd() {
        center.removePendingNotificationRequests(withIdentifiers: [Key.timerRequest])
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let showBanner = settingsRepository.load().showBannerInForeground
        completionHandler(showBanner ? [.banner, .sound, .list] : [.list])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.actionIdentifier == Key.snoozeAction {
            snooze(response.notification.request.content)
        }
        completionHandler()
    }

    // MARK: - Helpers

    private func snooze(_ content: UNNotificationContent) {
        guard let idString = content.userInfo[Key.alarmID] as? String,
              let alarmID = UUID(uuidString: idString),
              let snoozed = content.mutableCopy() as? UNMutableNotificationContent else { return }

        let minutes = (content.userInfo[Key.snoozeMinutes] as? Int) ?? settingsRepository.load().snoozeMinutes
        snoozed.body = "Snoozed for \(minutes) min"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(minutes * 60), repeats: false)
        let request = UNNotificationRequest(identifier: requestID(alarmID, "snooze"), content: snoozed, trigger: trigger)
        center.add(request, withCompletionHandler: nil)
    }

    private func registerCategories() {
        let snooze = UNNotificationAction(identifier: Key.snoozeAction, title: "Snooze", options: [])
        let stop = UNNotificationAction(identifier: Key.stopAction, title: "Stop", options: [.destructive])
        let withSnooze = UNNotificationCategory(identifier: Key.alarmCategory, actions: [snooze, stop],
                                                intentIdentifiers: [], options: [.customDismissAction])
        let withoutSnooze = UNNotificationCategory(identifier: Key.alarmNoSnoozeCategory, actions: [stop],
                                                   intentIdentifiers: [], options: [.customDismissAction])
        center.setNotificationCategories([withSnooze, withoutSnooze])
    }

    private func notificationSound(for sound: AlarmSound) -> UNNotificationSound {
        if Bundle.main.url(forResource: sound.rawValue, withExtension: "caf") != nil {
            return UNNotificationSound(named: UNNotificationSoundName(sound.fileName))
        }
        return .default
    }

    private func requestID(_ alarmID: UUID, _ suffix: String) -> String { "alarm.\(alarmID.uuidString).\(suffix)" }
    private func reminderRequestID(_ id: UUID) -> String { "reminder.\(id.uuidString)" }
}
