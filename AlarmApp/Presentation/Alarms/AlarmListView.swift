import SwiftUI

struct AlarmListView: View {
    @Bindable var viewModel: AlarmListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.alarms.isEmpty {
                    ContentUnavailableView("No Alarms",
                                           systemImage: "alarm",
                                           description: Text("Tap + to add your first alarm."))
                } else {
                    List {
                        ForEach(viewModel.alarms) { alarm in
                            AlarmRow(alarm: alarm,
                                     use24Hour: viewModel.settings.use24HourClock,
                                     isOn: enabledBinding(for: alarm))
                                .contentShape(Rectangle())
                                .onTapGesture { viewModel.edit(alarm) }
                        }
                        .onDelete { viewModel.delete(at: $0) }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Alarms")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !viewModel.alarms.isEmpty { EditButton() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.addAlarm() } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add alarm")
                }
            }
            .sheet(item: $viewModel.editor) { editor in
                AlarmEditView(viewModel: editor)
            }
            .errorAlert($viewModel.errorMessage)
            .task { await viewModel.onAppear() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                Task { await viewModel.refresh() }
            }
        }
    }

    private func enabledBinding(for alarm: Alarm) -> Binding<Bool> {
        Binding(
            get: { alarm.isEnabled },
            set: { newValue in Task { await viewModel.setEnabled(alarm, newValue) } }
        )
    }
}

private struct AlarmRow: View {
    let alarm: Alarm
    let use24Hour: Bool
    @Binding var isOn: Bool

    var body: some View {
        let clock = TimeFormatting.clock(hour: alarm.hour, minute: alarm.minute, use24Hour: use24Hour)
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(clock.time)
                        .font(.system(size: 48, weight: .light, design: .rounded))
                        .monospacedDigit()
                    if let period = clock.period {
                        Text(period).font(.title3)
                    }
                }
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .opacity(isOn ? 1 : 0.45)

            Spacer()

            Toggle("Enabled", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }

    private var subtitle: String {
        var parts = [alarm.label.isEmpty ? "Alarm" : alarm.label]
        if alarm.isRepeating { parts.append(alarm.repeatDays.summary) }
        return parts.joined(separator: ", ")
    }
}
