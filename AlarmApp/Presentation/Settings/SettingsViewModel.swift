import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    var settings: AppSettings = .default
    private(set) var notificationsAllowed: Bool = false
    var errorMessage: String?

    @ObservationIgnored private let getSettings: GetSettingsUseCase
    @ObservationIgnored private let updateSettings: UpdateSettingsUseCase
    @ObservationIgnored private let permission: NotificationPermissionUseCase
    @ObservationIgnored private let soundPlayer: SoundPlayer

    init(getSettings: GetSettingsUseCase,
         updateSettings: UpdateSettingsUseCase,
         permission: NotificationPermissionUseCase,
         soundPlayer: SoundPlayer) {
        self.getSettings = getSettings
        self.updateSettings = updateSettings
        self.permission = permission
        self.soundPlayer = soundPlayer
        self.settings = getSettings.execute()
    }

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    func refreshPermission() async {
        notificationsAllowed = await permission.isAuthorized()
    }

    func requestPermission() async {
        notificationsAllowed = await permission.request()
    }

    func save() async {
        do {
            try await updateSettings.execute(settings)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func previewDefaultSound() { soundPlayer.play(settings.defaultSound) }
}
