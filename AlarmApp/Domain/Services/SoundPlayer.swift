import Foundation

/// Plays a short preview of an alarm sound inside the app.
protocol SoundPlayer {
    func play(_ sound: AlarmSound)
}
