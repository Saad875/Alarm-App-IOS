import SwiftUI

@MainActor
struct RootTabView: View {
    @State private var alarmList: AlarmListViewModel
    @State private var timer: TimerViewModel
    @State private var stopwatch: StopwatchViewModel
    @State private var reminders: ReminderListViewModel
    @State private var settings: SettingsViewModel
    @State private var selectedTab = 0

    init(container: AppContainer) {
        _alarmList = State(initialValue: container.makeAlarmListViewModel())
        _timer = State(initialValue: container.makeTimerViewModel())
        _stopwatch = State(initialValue: container.makeStopwatchViewModel())
        _reminders = State(initialValue: container.makeReminderListViewModel())
        _settings = State(initialValue: container.makeSettingsViewModel())
        #if DEBUG
        if DemoMode.isEnabled { _selectedTab = State(initialValue: DemoMode.initialTab) }
        #endif
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            AlarmListView(viewModel: alarmList)
                .tabItem { Label("Alarms", systemImage: "alarm.fill") }
                .tag(0)
            TimerView(viewModel: timer)
                .tabItem { Label("Timer", systemImage: "timer") }
                .tag(1)
            StopwatchView(viewModel: stopwatch)
                .tabItem { Label("Stopwatch", systemImage: "stopwatch.fill") }
                .tag(2)
            ReminderListView(viewModel: reminders)
                .tabItem { Label("Reminders", systemImage: "checklist") }
                .tag(3)
            SettingsView(viewModel: settings)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(4)
        }
    }
}
