import AudioToolbox

final class SystemSoundPlayer: SoundPlayer {
    func play(_ sound: AlarmSound) {
        AudioServicesPlaySystemSound(SystemSoundID(sound.previewSystemSoundID))
    }
}
