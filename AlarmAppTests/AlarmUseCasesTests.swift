import XCTest
@testable import AlarmApp

final class AlarmUseCasesTests: XCTestCase {
    private var repository: InMemoryAlarmRepository!
    private var scheduler: SpyNotificationScheduler!
    private var settings: InMemorySettingsRepository!

    override func setUp() {
        super.setUp()
        repository = InMemoryAlarmRepository()
        scheduler = SpyNotificationScheduler()
        settings = InMemorySettingsRepository(AppSettings(snoozeMinutes: 5))
    }

    private var saveAlarm: SaveAlarmUseCase {
        SaveAlarmUseCase(repository: repository, scheduler: scheduler, settingsRepository: settings)
    }

    func testFetchAlarmsAreSortedByTimeOfDay() throws {
        repository.alarms = [
            Alarm(hour: 22, minute: 0),
            Alarm(hour: 6, minute: 45),
            Alarm(hour: 6, minute: 30),
        ]

        let alarms = try FetchAlarmsUseCase(repository: repository).execute()

        XCTAssertEqual(alarms.map(\.minutesOfDay), [390, 405, 1320])
    }

    func testSavingEnabledAlarmSchedulesItWithSnoozeFromSettings() async throws {
        let alarm = Alarm(hour: 7, minute: 0)

        try await saveAlarm.execute(alarm)

        XCTAssertEqual(repository.alarms, [alarm])
        XCTAssertEqual(scheduler.scheduledAlarms.map { $0.alarm }, [alarm])
        XCTAssertEqual(scheduler.scheduledAlarms.first?.snoozeMinutes, 5)
        XCTAssertTrue(scheduler.cancelledAlarmIDs.isEmpty)
    }

    func testSavingDisabledAlarmCancelsItsNotifications() async throws {
        let alarm = Alarm(hour: 7, minute: 0, isEnabled: false)

        try await saveAlarm.execute(alarm)

        XCTAssertEqual(repository.alarms, [alarm])
        XCTAssertTrue(scheduler.scheduledAlarms.isEmpty)
        XCTAssertEqual(scheduler.cancelledAlarmIDs, [alarm.id])
    }

    func testToggleAlarmUpdatesStoredAlarm() async throws {
        let alarm = Alarm(hour: 8, minute: 15)
        repository.alarms = [alarm]

        try await ToggleAlarmUseCase(saveAlarm: saveAlarm).execute(alarm, isEnabled: false)

        XCTAssertEqual(repository.alarms.first?.isEnabled, false)
        XCTAssertEqual(scheduler.cancelledAlarmIDs, [alarm.id])
    }

    func testDeleteAlarmRemovesItAndCancelsNotifications() throws {
        let keep = Alarm(hour: 6, minute: 0)
        let remove = Alarm(hour: 7, minute: 0)
        repository.alarms = [keep, remove]

        try DeleteAlarmUseCase(repository: repository, scheduler: scheduler).execute(id: remove.id)

        XCTAssertEqual(repository.alarms, [keep])
        XCTAssertEqual(scheduler.cancelledAlarmIDs, [remove.id])
    }

    func testSyncTurnsOffOneTimeAlarmsThatAlreadyRang() async throws {
        let rang = Alarm(hour: 6, minute: 0)
        let upcoming = Alarm(hour: 7, minute: 0)
        let repeating = Alarm(hour: 8, minute: 0, repeatDays: Weekday.weekdays)
        repository.alarms = [rang, upcoming, repeating]
        scheduler.pending = [upcoming.id]

        try await SyncFiredAlarmsUseCase(repository: repository, scheduler: scheduler).execute()

        let byID = Dictionary(uniqueKeysWithValues: repository.alarms.map { ($0.id, $0.isEnabled) })
        XCTAssertEqual(byID[rang.id], false)
        XCTAssertEqual(byID[upcoming.id], true)
        XCTAssertEqual(byID[repeating.id], true, "Repeating alarms are never switched off")
    }

    func testSyncDoesNothingWithoutNotificationPermission() async throws {
        let alarm = Alarm(hour: 6, minute: 0)
        repository.alarms = [alarm]
        scheduler.authorized = false

        try await SyncFiredAlarmsUseCase(repository: repository, scheduler: scheduler).execute()

        XCTAssertEqual(repository.alarms.first?.isEnabled, true)
    }

    func testRescheduleAllOnlySchedulesEnabledAlarms() async throws {
        let on = Alarm(hour: 6, minute: 0)
        let off = Alarm(hour: 7, minute: 0, isEnabled: false)
        repository.alarms = [on, off]

        try await RescheduleAllAlarmsUseCase(repository: repository, scheduler: scheduler, settingsRepository: settings).execute()

        XCTAssertEqual(scheduler.scheduledAlarms.map { $0.alarm.id }, [on.id])
    }
}
