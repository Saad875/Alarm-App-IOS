import Foundation

/// Sounds an alarm can use.
/// To use real custom sounds, add `<rawValue>.caf` files (max 30 seconds) to the app target.
/// If a file is missing, the default iOS notification sound is used.
enum AlarmSound: String, Codable, CaseIterable, Identifiable {
    case radar, beacon, chimes, classic, digital

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
    var fileName: String { "\(rawValue).caf" }

    /// Built-in system sound used to preview the sound inside the app.
    var previewSystemSoundID: UInt32 {
        switch self {
        case .radar: return 1005
        case .beacon: return 1013
        case .chimes: return 1008
        case .classic: return 1304
        case .digital: return 1016
        }
    }
}
