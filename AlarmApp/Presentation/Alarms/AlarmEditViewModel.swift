import Foundation
import Observation

@MainActor
@Observable
final class AlarmEditViewModel: Identifiable {
    let id = UUID()
    var alarm: Alarm
    let isNew: Bool
    let use24HourClock: Bool

    @ObservationIgnored private let soundPlayer: SoundPlayer
    @ObservationIgnored private let onSave: @MainActor (Alarm) async -> Void
    @ObservationIgnored private let onDelete: @MainActor (Alarm) -> Void

    init(alarm: Alarm,
         isNew: Bool,
         use24HourClock: Bool,
         soundPlayer: SoundPlayer,
         onSave: @escaping @MainActor (Alarm) async -> Void,
         onDelete: @escaping @MainActor (Alarm) -> Void) {
        self.alarm = alarm
        self.isNew = isNew
        self.use24HourClock = use24HourClock
        self.soundPlayer = soundPlayer
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var title: String { isNew ? "Add Alarm" : "Edit Alarm" }

    /// Bridges the alarm's hour/minute to a `Date` for the DatePicker.
    var time: Date {
        get { alarm.timeDate }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            alarm.hour = components.hour ?? 0
            alarm.minute = components.minute ?? 0
        }
    }

    func isSelected(_ day: Weekday) -> Bool { alarm.repeatDays.contains(day) }

    func toggle(_ day: Weekday) {
        if alarm.repeatDays.contains(day) {
            alarm.repeatDays.remove(day)
        } else {
            alarm.repeatDays.insert(day)
        }
    }

    func setRepeat(_ days: Set<Weekday>) { alarm.repeatDays = days }

    func previewSound() { soundPlayer.play(alarm.sound) }

    func save() async { await onSave(alarm) }

    func delete() { onDelete(alarm) }
}
