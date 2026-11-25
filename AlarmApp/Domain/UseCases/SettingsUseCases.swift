import Foundation

struct GetSettingsUseCase {
    let repository: SettingsRepository

    func execute() -> AppSettings { repository.load() }
}

struct UpdateSettingsUseCase {
    let repository: SettingsRepository
    let rescheduleAlarms: RescheduleAllAlarmsUseCase

    func execute(_ settings: AppSettings) async throws {
        let old = repository.load()
        repository.save(settings)
        if old.snoozeMinutes != settings.snoozeMinutes {
            try await rescheduleAlarms.execute()
        }
    }
}

struct NotificationPermissionUseCase {
    let scheduler: NotificationScheduler

    func request() async -> Bool { await scheduler.requestAuthorization() }
    func isAuthorized() async -> Bool { await scheduler.isAuthorized() }
}
