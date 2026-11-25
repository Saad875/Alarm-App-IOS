import Foundation

struct FetchRemindersUseCase {
    let repository: ReminderRepository

    func execute() throws -> [Reminder] {
        try repository.fetchAll().sorted { $0.dueDate < $1.dueDate }
    }
}

struct SaveReminderUseCase {
    let repository: ReminderRepository
    let scheduler: NotificationScheduler

    func execute(_ reminder: Reminder) async throws {
        try repository.save(reminder)
        // The scheduler only schedules if the reminder is open, has an alert and is in the future.
        await scheduler.schedule(reminder: reminder)
    }
}

struct ToggleReminderCompletionUseCase {
    let saveReminder: SaveReminderUseCase

    func execute(_ reminder: Reminder) async throws {
        var updated = reminder
        updated.isCompleted.toggle()
        try await saveReminder.execute(updated)
    }
}

struct DeleteReminderUseCase {
    let repository: ReminderRepository
    let scheduler: NotificationScheduler

    func execute(id: UUID) throws {
        scheduler.cancel(reminderID: id)
        try repository.delete(id: id)
    }
}
