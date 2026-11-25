import SwiftUI

struct ReminderListView: View {
    @Bindable var viewModel: ReminderListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.reminders.isEmpty {
                    ContentUnavailableView("No Reminders",
                                           systemImage: "checklist",
                                           description: Text("Tap + to add a reminder."))
                } else {
                    List {
                        Section("Upcoming") {
                            if viewModel.upcoming.isEmpty {
                                Text("All done!").foregroundStyle(.secondary)
                            }
                            ForEach(viewModel.upcoming) { row(for: $0) }
                        }
                        if viewModel.showCompleted && !viewModel.completed.isEmpty {
                            Section("Completed") {
                                ForEach(viewModel.completed) { row(for: $0) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Reminders")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Toggle("Show Completed", isOn: $viewModel.showCompleted)
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.addReminder() } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add reminder")
                }
            }
            .sheet(item: $viewModel.editor) { editor in
                ReminderEditView(viewModel: editor)
            }
            .errorAlert($viewModel.errorMessage)
            .onAppear { viewModel.load() }
        }
    }

    private func row(for reminder: Reminder) -> some View {
        ReminderRow(reminder: reminder) {
            Task { await viewModel.toggleCompleted(reminder) }
        }
        .contentShape(Rectangle())
        .onTapGesture { viewModel.edit(reminder) }
        .swipeActions {
            Button(role: .destructive) {
                viewModel.delete(reminder)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

private struct ReminderRow: View {
    let reminder: Reminder
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(reminder.isCompleted ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.borderless)

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .strikethrough(reminder.isCompleted)
                    .foregroundStyle(reminder.isCompleted ? Color.secondary : Color.primary)
                if !reminder.notes.isEmpty {
                    Text(reminder.notes)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 4) {
                    if reminder.notifyEnabled && !reminder.isCompleted {
                        Image(systemName: "bell.fill")
                    }
                    Text(reminder.dueDate.formatted(date: .abbreviated, time: .shortened))
                }
                .font(.caption)
                .foregroundStyle(reminder.isOverdue ? Color.red : Color.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}
