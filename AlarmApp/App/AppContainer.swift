import Foundation

/// Dependency container: creates the Data layer objects once and wires use cases into view models.
@MainActor
final class AppContainer {
    private let alarmRepository: AlarmRepository
    private let reminderRepository: ReminderRepository
    private let settingsRepository: SettingsRepository
    private let notificationService: NotificationScheduler
    private let soundPlayer: SoundPlayer

    init() {
        let settings = UserDefaultsSettingsRepository()
        settingsRepository = settings
        alarmRepository = LocalAlarmRepository()
        reminderRepository = LocalReminderRepository()
        // Created at launch so it becomes the notification delegate (handles Snooze).
        notificationService = LocalNotificationService(settingsRepository: settings)
        soundPlayer = SystemSoundPlayer()
    }

    // MARK: - Use cases

    private var saveAlarm: SaveAlarmUseCase {
        SaveAlarmUseCase(repository: alarmRepository, scheduler: notificationService, settingsRepository: settingsRepository)
    }

    private var rescheduleAlarms: RescheduleAllAlarmsUseCase {
        RescheduleAllAlarmsUseCase(repository: alarmRepository, scheduler: notificationService, settingsRepository: settingsRepository)
    }

    private var saveReminder: SaveReminderUseCase {
        SaveReminderUseCase(repository: reminderRepository, scheduler: notificationService)
    }

    private var getSettings: GetSettingsUseCase { GetSettingsUseCase(repository: settingsRepository) }
    private var permission: NotificationPermissionUseCase { NotificationPermissionUseCase(scheduler: notificationService) }

    // MARK: - View models

    func makeAlarmListViewModel() -> AlarmListViewModel {
        AlarmListViewModel(
            fetchAlarms: FetchAlarmsUseCase(repository: alarmRepository),
            saveAlarm: saveAlarm,
            toggleAlarm: ToggleAlarmUseCase(saveAlarm: saveAlarm),
            deleteAlarm: DeleteAlarmUseCase(repository: alarmRepository, scheduler: notificationService),
            syncFiredAlarms: SyncFiredAlarmsUseCase(repository: alarmRepository, scheduler: notificationService),
            getSettings: getSettings,
            permission: permission,
            soundPlayer: soundPlayer
        )
    }

    func makeTimerViewModel() -> TimerViewModel {
        TimerViewModel(
            timerNotification: TimerNotificationUseCase(scheduler: notificationService),
            getSettings: getSettings,
            soundPlayer: soundPlayer
        )
    }

    func makeStopwatchViewModel() -> StopwatchViewModel {
        StopwatchViewModel()
    }

    func makeReminderListViewModel() -> ReminderListViewModel {
        ReminderListViewModel(
            fetchReminders: FetchRemindersUseCase(repository: reminderRepository),
            saveReminder: saveReminder,
            toggleCompletion: ToggleReminderCompletionUseCase(saveReminder: saveReminder),
            deleteReminder: DeleteReminderUseCase(repository: reminderRepository, scheduler: notificationService)
        )
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            getSettings: getSettings,
            updateSettings: UpdateSettingsUseCase(repository: settingsRepository, rescheduleAlarms: rescheduleAlarms),
            permission: permission,
            soundPlayer: soundPlayer
        )
    }
}
