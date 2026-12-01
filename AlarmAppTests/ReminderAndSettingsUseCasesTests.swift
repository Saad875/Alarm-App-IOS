import XCTest
@testable import AlarmApp

final class ReminderUseCasesTests: XCTestCase {
    func testFetchRemindersAreSortedByDueDate() throws {
        let now = Date()
        let later = Reminder(title: "Later", dueDate: now.addingTimeInterval(3600))
        let sooner = Reminder(title: "Sooner", dueDate: now.addingTimeInterval(60))
        let repository = InMemoryReminderRepository([later, sooner])

        let reminders = try FetchRemindersUseCase(repository: repository).execute()

        XCTAssertEqual(reminders.map(\.title), ["Sooner", "Later"])
    }

    func testToggleCompletionSavesAndReschedules() async throws {
        let reminder = Reminder(title: "Call mum", dueDate: Date().addingTimeInterval(600))
        let repository = InMemoryReminderRepository([reminder])
        let scheduler = SpyNotificationScheduler()
        let save = SaveReminderUseCase(repository: repository, scheduler: scheduler)

        try await ToggleReminderCompletionUseCase(saveReminder: save).execute(reminder)

        XCTAssertEqual(repository.reminders.first?.isCompleted, true)
        XCTAssertEqual(scheduler.scheduledReminders.first?.isCompleted, true)
    }

    func testDeleteReminderCancelsNotification() throws {
        let reminder = Reminder(title: "Pay bill", dueDate: Date())
        let repository = InMemoryReminderRepository([reminder])
        let scheduler = SpyNotificationScheduler()

        try DeleteReminderUseCase(repository: repository, scheduler: scheduler).execute(id: reminder.id)

        XCTAssertTrue(repository.reminders.isEmpty)
        XCTAssertEqual(scheduler.cancelledReminderIDs, [reminder.id])
    }

    func testOverdueOnlyForOpenRemindersInThePast() {
        let past = Date().addingTimeInterval(-60)
        XCTAssertTrue(Reminder(title: "A", dueDate: past).isOverdue)
        XCTAssertFalse(Reminder(title: "B", dueDate: past, isCompleted: true).isOverdue)
        XCTAssertFalse(Reminder(title: "C", dueDate: Date().addingTimeInterval(60)).isOverdue)
    }
}

final class SettingsUseCasesTests: XCTestCase {
    func testChangingSnoozeReschedulesEnabledAlarms() async throws {
        let alarms = InMemoryAlarmRepository([Alarm(hour: 7, minute: 0)])
        let scheduler = SpyNotificationScheduler()
        let settings = InMemorySettingsRepository()
        let reschedule = RescheduleAllAlarmsUseCase(repository: alarms, scheduler: scheduler, settingsRepository: settings)

        try await UpdateSettingsUseCase(repository: settings, rescheduleAlarms: reschedule)
            .execute(AppSettings(snoozeMinutes: 15))

        XCTAssertEqual(settings.settings.snoozeMinutes, 15)
        XCTAssertEqual(scheduler.scheduledAlarms.count, 1)
        XCTAssertEqual(scheduler.scheduledAlarms.first?.snoozeMinutes, 15)
    }

    func testChangingOtherSettingsDoesNotReschedule() async throws {
        let alarms = InMemoryAlarmRepository([Alarm(hour: 7, minute: 0)])
        let scheduler = SpyNotificationScheduler()
        let settings = InMemorySettingsRepository()
        let reschedule = RescheduleAllAlarmsUseCase(repository: alarms, scheduler: scheduler, settingsRepository: settings)

        try await UpdateSettingsUseCase(repository: settings, rescheduleAlarms: reschedule)
            .execute(AppSettings(use24HourClock: true))

        XCTAssertTrue(settings.settings.use24HourClock)
        XCTAssertTrue(scheduler.scheduledAlarms.isEmpty)
    }

    func testTimerNotificationSchedulesAndCancels() async {
        let scheduler = SpyNotificationScheduler()
        let useCase = TimerNotificationUseCase(scheduler: scheduler)

        await useCase.schedule(after: 90, sound: .chimes)
        useCase.cancel()

        XCTAssertEqual(scheduler.timerEnds, [90])
        XCTAssertEqual(scheduler.timerCancelCount, 1)
    }
}
