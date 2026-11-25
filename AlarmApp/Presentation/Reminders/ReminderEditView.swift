import SwiftUI

struct ReminderEditView: View {
    @Bindable var viewModel: ReminderEditViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $viewModel.reminder.title)
                    TextField("Notes", text: $viewModel.reminder.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section {
                    DatePicker("Date & Time", selection: $viewModel.reminder.dueDate)
                    Toggle("Notify Me", isOn: $viewModel.reminder.notifyEnabled)
                }
                if !viewModel.isNew {
                    Section {
                        Toggle("Completed", isOn: $viewModel.reminder.isCompleted)
                    }
                }
            }
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let editor = viewModel
                        dismiss()
                        Task { await editor.save() }
                    }
                    .bold()
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }
}
