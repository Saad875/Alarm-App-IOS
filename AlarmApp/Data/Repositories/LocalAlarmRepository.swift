import Foundation

final class LocalAlarmRepository: AlarmRepository {
    private let store: JSONFileStore<Alarm>

    init(store: JSONFileStore<Alarm> = JSONFileStore(fileName: "alarms.json")) {
        self.store = store
    }

    func fetchAll() throws -> [Alarm] { try store.load() }
    func save(_ alarm: Alarm) throws { try store.upsert(alarm) }
    func delete(id: UUID) throws { try store.remove(id: id) }
}
