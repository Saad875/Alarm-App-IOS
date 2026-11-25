import Foundation
import Observation

@MainActor
@Observable
final class AlarmListViewModel {
    private(set) var alarms: [Alarm] = []
    private(set) var settings: AppSettings = .default
    var editor: AlarmEditViewModel?
    var errorMessage: String?

    @ObservationIgnored private let fetchAlarms: FetchAlarmsUseCase
    @ObservationIgnored private let saveAlarm: SaveAlarmUseCase
    @ObservationIgnored private let toggleAlarm: ToggleAlarmUseCase
    @ObservationIgnored private let deleteAlarm: DeleteAlarmUseCase
    @ObservationIgnored private let syncFiredAlarms: SyncFiredAlarmsUseCase
    @ObservationIgnored private let getSettings: GetSettingsUseCase
    @ObservationIgnored private let permission: NotificationPermissionUseCase
    @ObservationIgnored private let soundPlayer: SoundPlayer

    init(fetchAlarms: FetchAlarmsUseCase,
         saveAlarm: SaveAlarmUseCase,
         toggleAlarm: ToggleAlarmUseCase,
         deleteAlarm: DeleteAlarmUseCase,
         syncFiredAlarms: SyncFiredAlarmsUseCase,
         getSettings: GetSettingsUseCase,
         permission: NotificationPermissionUseCase,
         soundPlayer: SoundPlayer) {
        self.fetchAlarms = fetchAlarms
        self.saveAlarm = saveAlarm
        self.toggleAlarm = toggleAlarm
        self.deleteAlarm = deleteAlarm
        self.syncFiredAlarms = syncFiredAlarms
        self.getSettings = getSettings
        self.permission = permission
        self.soundPlayer = soundPlayer
    }

    func onAppear() async {
        _ = await permission.request()
        await refresh()
    }

    func refresh() async {
        do {
            try await syncFiredAlarms.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    func load() {
        settings = getSettings.execute()
        do {
            alarms = try fetchAlarms.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func setEnabled(_ alarm: Alarm, _ isEnabled: Bool) async {
        do {
            try await toggleAlarm.execute(alarm, isEnabled: isEnabled)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { alarms[$0].id }
        for id in ids { delete(id: id) }
    }

    func delete(id: UUID) {
        do {
            try deleteAlarm.execute(id: id)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    func addAlarm() {
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let alarm = Alarm(hour: now.hour ?? 7, minute: now.minute ?? 0, sound: settings.defaultSound)
        editor = makeEditor(for: alarm, isNew: true)
    }

    func edit(_ alarm: Alarm) {
        editor = makeEditor(for: alarm, isNew: false)
    }

    private func save(_ alarm: Alarm) async {
        do {
            try await saveAlarm.execute(alarm)
        } catch {
            errorMessage = error.localizedDescription
        }
        load()
    }

    private func makeEditor(for alarm: Alarm, isNew: Bool) -> AlarmEditViewModel {
        AlarmEditViewModel(
            alarm: alarm,
            isNew: isNew,
            use24HourClock: settings.use24HourClock,
            soundPlayer: soundPlayer,
            onSave: { [weak self] alarm in await self?.save(alarm) },
            onDelete: { [weak self] alarm in self?.delete(id: alarm.id) }
        )
    }
}
