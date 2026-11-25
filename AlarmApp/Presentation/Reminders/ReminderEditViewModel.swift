import Foundation
import Observation

@MainActor
@Observable
final class ReminderEditViewModel: Identifiable {
    let id = UUID()
    var reminder: Reminder
    let isNew: Bool

    @ObservationIgnored private let onSave: @MainActor (Reminder) async -> Void

    init(reminder: Reminder, isNew: Bool, onSave: @escaping @MainActor (Reminder) async -> Void) {
        self.reminder = reminder
        self.isNew = isNew
        self.onSave = onSave
    }

    var title: String { isNew ? "New Reminder" : "Edit Reminder" }

    var canSave: Bool { !reminder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func save() async {
        reminder.title = reminder.title.trimmingCharacters(in: .whitespacesAndNewlines)
        await onSave(reminder)
    }
}
