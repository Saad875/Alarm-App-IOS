import SwiftUI

struct AlarmEditView: View {
    @Bindable var viewModel: AlarmEditViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Time", selection: $viewModel.time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                        .environment(\.locale, Locale(identifier: viewModel.use24HourClock ? "en_GB" : "en_US"))
                }

                Section("Repeat") {
                    HStack {
                        ForEach(Weekday.allCases) { day in
                            Button(day.veryShortName) { viewModel.toggle(day) }
                                .buttonStyle(.borderless)
                                .frame(width: 34, height: 34)
                                .foregroundStyle(viewModel.isSelected(day) ? Color.white : Color.primary)
                                .background(Circle().fill(viewModel.isSelected(day) ? Color.accentColor : Color.secondary.opacity(0.15)))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    HStack {
                        presetButton("Never", days: [])
                        presetButton("Weekdays", days: Weekday.weekdays)
                        presetButton("Weekends", days: Weekday.weekend)
                        presetButton("Daily", days: Weekday.everyDay)
                    }
                    .font(.footnote)
                }

                Section {
                    LabeledContent("Label") {
                        TextField("Alarm", text: $viewModel.alarm.label)
                            .multilineTextAlignment(.trailing)
                    }
                    Picker("Sound", selection: $viewModel.alarm.sound) {
                        ForEach(AlarmSound.allCases) { sound in
                            Text(sound.displayName).tag(sound)
                        }
                    }
                    Toggle("Snooze", isOn: $viewModel.alarm.snoozeEnabled)
                }

                if !viewModel.isNew {
                    Section {
                        Button("Delete Alarm", role: .destructive) {
                            viewModel.delete()
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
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
                }
            }
            .onChange(of: viewModel.alarm.sound) { _, _ in
                viewModel.previewSound()
            }
        }
    }

    private func presetButton(_ title: String, days: Set<Weekday>) -> some View {
        Button(title) { viewModel.setRepeat(days) }
            .buttonStyle(.borderless)
            .frame(maxWidth: .infinity)
    }
}
