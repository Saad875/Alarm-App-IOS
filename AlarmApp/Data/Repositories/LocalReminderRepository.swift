import Foundation

final class LocalReminderRepository: ReminderRepository {
    private let store: JSONFileStore<Reminder>

    init(store: JSONFileStore<Reminder> = JSONFileStore(fileName: "reminders.json")) {
        self.store = store
    }

    func fetchAll() throws -> [Reminder] { try store.load() }
    func save(_ reminder: Reminder) throws { try store.upsert(reminder) }
    func delete(id: UUID) throws { try store.remove(id: id) }
}
