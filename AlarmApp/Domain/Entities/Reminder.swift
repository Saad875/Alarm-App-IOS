import Foundation

struct Reminder: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var dueDate: Date
    var notifyEnabled: Bool = true
    var isCompleted: Bool = false

    var isOverdue: Bool { !isCompleted && dueDate < Date() }
}
