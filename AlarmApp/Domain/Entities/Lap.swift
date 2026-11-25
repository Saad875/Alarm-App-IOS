import Foundation

/// One stopwatch lap.
struct Lap: Identifiable, Equatable {
    let id = UUID()
    let number: Int
    /// Time of this lap only.
    let duration: TimeInterval
    /// Total stopwatch time when the lap was recorded.
    let total: TimeInterval
}
