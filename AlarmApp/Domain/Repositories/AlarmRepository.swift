import Foundation

protocol AlarmRepository {
    func fetchAll() throws -> [Alarm]
    func save(_ alarm: Alarm) throws
    func delete(id: UUID) throws
}
