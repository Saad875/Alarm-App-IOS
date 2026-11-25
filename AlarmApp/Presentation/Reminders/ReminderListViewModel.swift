import Foundation
import Observation

@MainActor
@Observable
final class ReminderListViewModel {
    private(set) var reminders: [Reminder] = []
    var showCompleted: Bool = true
    var editor: ReminderEditViewModel?
    var errorMessage: String?

    @ObservationIgnored private let fetchReminders: FetchRemindersUseCase
    @ObservationIgnored private let saveReminder: SaveReminderUseCase
    @ObservationIgnored private let toggleCompletion: ToggleReminderCompletionUseCase
    @ObservationIgnored private let deleteReminder: DeleteReminderUseCase

    init(fetchReminders: FetchRemindersUseCase,
         saveReminder: SaveReminderUseCase,
         toggleCompletion: ToggleReminderCompletionUseCase,
         deleteReminder: DeleteReminderUseCase) {
        self.fetchReminders = fetchReminders
        self.saveReminder = saveReminder
        self.toggleCompletion = toggleCompletion
        self.deleteReminder = deleteReminder
    }

    var upcoming: [Reminder] { reminders.filter { !$0.isCompleted } }
    var completed: [Reminder] { reminders.filter(\.isCompleted).sorted { $0.dueDate > $1.dueDate } }

    func load() {
        do {
            reminders = try fetchReminders.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleCompleted(_ reminder: Reminder) async {
        do {
            try await toggleCompletion.execute(reminder)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    func delete(_ reminder: Reminder) {
        do {
            try deleteReminder.execute(id: reminder.id)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    func addReminder() {
        let inOneHour = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        editor = makeEditor(for: Reminder(title: "", dueDate: inOneHour), isNew: true)
    }

    func edit(_ reminder: Reminder) {
        editor = makeEditor(for: reminder, isNew: false)
    }

    private func save(_ reminder: Reminder) async {
        do {
            try await saveReminder.execute(reminder)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    private func makeEditor(for reminder: Reminder, isNew: Bool) -> ReminderEditViewModel {
        ReminderEditViewModel(
            reminder: reminder,
            isNew: isNew,
            onSave: { [weak self] reminder in await self?.save(reminder) }
        )
    }
}
