import Foundation
import Observation

@MainActor
@Observable
final class StopwatchViewModel {
    private(set) var elapsed: TimeInterval = 0
    /// Newest lap first.
    private(set) var laps: [Lap] = []
    private(set) var isRunning: Bool = false

    @ObservationIgnored private var startDate: Date?
    @ObservationIgnored private var accumulated: TimeInterval = 0
    @ObservationIgnored private var ticker: Timer?

    var hasStarted: Bool { elapsed > 0 || isRunning }

    /// Time since the last lap.
    var currentLapTime: TimeInterval { elapsed - (laps.first?.total ?? 0) }

    var fastestLapID: Lap.ID? {
        guard laps.count >= 2 else { return nil }
        return laps.min { $0.duration < $1.duration }?.id
    }

    var slowestLapID: Lap.ID? {
        guard laps.count >= 2 else { return nil }
        return laps.max { $0.duration < $1.duration }?.id
    }

    func start() {
        guard !isRunning else { return }
        startDate = Date()
        isRunning = true
        startTicker()
    }

    func stop() {
        guard isRunning else { return }
        tick()
        accumulated = elapsed
        startDate = nil
        isRunning = false
        stopTicker()
    }

    func lap() {
        guard isRunning else { return }
        tick()
        let lap = Lap(number: laps.count + 1, duration: currentLapTime, total: elapsed)
        laps.insert(lap, at: 0)
    }

    func reset() {
        guard !isRunning else { return }
        elapsed = 0
        accumulated = 0
        laps = []
    }

    // MARK: - Private

    private func tick() {
        guard let startDate else { return }
        elapsed = accumulated + Date().timeIntervalSince(startDate)
    }

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 0.03, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }
}
