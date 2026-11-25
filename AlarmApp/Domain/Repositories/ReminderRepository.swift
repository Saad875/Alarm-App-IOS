import Foundation

protocol ReminderRepository {
    func fetchAll() throws -> [Reminder]
    func save(_ reminder: Reminder) throws
    func delete(id: UUID) throws
}
