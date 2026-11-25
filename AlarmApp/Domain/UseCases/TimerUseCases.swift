import Foundation

/// Schedules / cancels the "timer finished" notification so it fires even when the app is closed.
struct TimerNotificationUseCase {
    let scheduler: NotificationScheduler

    func schedule(after seconds: TimeInterval, sound: AlarmSound) async {
        await scheduler.scheduleTimerEnd(after: seconds, sound: sound)
    }

    func cancel() { scheduler.cancelTimerEnd() }
}
