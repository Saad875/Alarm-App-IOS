import SwiftUI

@MainActor
struct RootTabView: View {
    @State private var alarmList: AlarmListViewModel
    @State private var timer: TimerViewModel
    @State private var stopwatch: StopwatchViewModel
    @State private var reminders: ReminderListViewModel
    @State private var settings: SettingsViewModel

    init(container: AppContainer) {
        _alarmList = State(initialValue: container.makeAlarmListViewModel())
        _timer = State(initialValue: container.makeTimerViewModel())
        _stopwatch = State(initialValue: container.makeStopwatchViewModel())
        _reminders = State(initialValue: container.makeReminderListViewModel())
        _settings = State(initialValue: container.makeSettingsViewModel())
    }

    var body: some View {
        TabView {
            AlarmListView(viewModel: alarmList)
                .tabItem { Label("Alarms", systemImage: "alarm.fill") }
            TimerView(viewModel: timer)
                .tabItem { Label("Timer", systemImage: "timer") }
            StopwatchView(viewModel: stopwatch)
                .tabItem { Label("Stopwatch", systemImage: "stopwatch.fill") }
            ReminderListView(viewModel: reminders)
                .tabItem { Label("Reminders", systemImage: "checklist") }
            SettingsView(viewModel: settings)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}
