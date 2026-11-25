import SwiftUI
import UIKit

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $viewModel.settings.snoozeMinutes, in: 1...30) {
                        LabeledContent("Snooze Length", value: "\(viewModel.settings.snoozeMinutes) min")
                    }
                    Picker("Default Sound", selection: $viewModel.settings.defaultSound) {
                        ForEach(AlarmSound.allCases) { sound in
                            Text(sound.displayName).tag(sound)
                        }
                    }
                } header: {
                    Text("Alarms")
                } footer: {
                    Text("The default sound is used for new alarms and the timer.")
                }

                Section("Display") {
                    Toggle("24-Hour Time", isOn: $viewModel.settings.use24HourClock)
                    Toggle("Show Alerts While App Is Open", isOn: $viewModel.settings.showBannerInForeground)
                }

                Section {
                    LabeledContent("Status", value: viewModel.notificationsAllowed ? "Allowed" : "Not allowed")
                    if !viewModel.notificationsAllowed {
                        Button("Allow Notifications") {
                            Task { await viewModel.requestPermission() }
                        }
                        Button("Open iOS Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Alarms, timers and reminders need notifications to ring when the app is closed. Keep your ringer on and volume up.")
                }

                Section("About") {
                    LabeledContent("Version", value: viewModel.appVersion)
                }
            }
            .navigationTitle("Settings")
            .onChange(of: viewModel.settings) { oldValue, newValue in
                if oldValue.defaultSound != newValue.defaultSound { viewModel.previewDefaultSound() }
                Task { await viewModel.save() }
            }
            .task { await viewModel.refreshPermission() }
            .errorAlert($viewModel.errorMessage)
        }
    }
}
