import Foundation

struct FetchAlarmsUseCase {
    let repository: AlarmRepository

    func execute() throws -> [Alarm] {
        try repository.fetchAll().sorted { $0.minutesOfDay < $1.minutesOfDay }
    }
}

struct SaveAlarmUseCase {
    let repository: AlarmRepository
    let scheduler: NotificationScheduler
    let settingsRepository: SettingsRepository

    func execute(_ alarm: Alarm) async throws {
        try repository.save(alarm)
        if alarm.isEnabled {
            await scheduler.schedule(alarm: alarm, snoozeMinutes: settingsRepository.load().snoozeMinutes)
        } else {
            scheduler.cancel(alarmID: alarm.id)
        }
    }
}

struct ToggleAlarmUseCase {
    let saveAlarm: SaveAlarmUseCase

    func execute(_ alarm: Alarm, isEnabled: Bool) async throws {
        var updated = alarm
        updated.isEnabled = isEnabled
        try await saveAlarm.execute(updated)
    }
}

struct DeleteAlarmUseCase {
    let repository: AlarmRepository
    let scheduler: NotificationScheduler

    func execute(id: UUID) throws {
        scheduler.cancel(alarmID: id)
        try repository.delete(id: id)
    }
}

/// One-time alarms switch themselves off after they have rung (like the iOS Clock app).
struct SyncFiredAlarmsUseCase {
    let repository: AlarmRepository
    let scheduler: NotificationScheduler

    func execute() async throws {
        // Without permission nothing is ever pending, so don't switch alarms off.
        guard await scheduler.isAuthorized() else { return }
        let pending = await scheduler.pendingAlarmIDs()
        for alarm in try repository.fetchAll() where alarm.isEnabled && !alarm.isRepeating && !pending.contains(alarm.id) {
            var fired = alarm
            fired.isEnabled = false
            try repository.save(fired)
        }
    }
}

/// Re-creates notifications for all enabled alarms (used when settings such as snooze length change).
struct RescheduleAllAlarmsUseCase {
    let repository: AlarmRepository
    let scheduler: NotificationScheduler
    let settingsRepository: SettingsRepository

    func execute() async throws {
        let snooze = settingsRepository.load().snoozeMinutes
        for alarm in try repository.fetchAll() where alarm.isEnabled {
            await scheduler.schedule(alarm: alarm, snoozeMinutes: snooze)
        }
    }
}
