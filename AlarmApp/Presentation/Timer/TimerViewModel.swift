import Foundation
import Observation

@MainActor
@Observable
final class TimerViewModel {
    enum Phase { case idle, running, paused }

    private(set) var state: Phase = .idle
    private(set) var remaining: TimeInterval = 0
    private(set) var totalDuration: TimeInterval = 0
    var hours: Int = 0
    var minutes: Int = 5
    var seconds: Int = 0
    var sound: AlarmSound = .radar
    var isFinishedAlertPresented: Bool = false

    @ObservationIgnored private var endDate: Date?
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var didLoadSettings: Bool = false
    @ObservationIgnored private let timerNotification: TimerNotificationUseCase
    @ObservationIgnored private let getSettings: GetSettingsUseCase
    @ObservationIgnored private let soundPlayer: SoundPlayer

    init(timerNotification: TimerNotificationUseCase, getSettings: GetSettingsUseCase, soundPlayer: SoundPlayer) {
        self.timerNotification = timerNotification
        self.getSettings = getSettings
        self.soundPlayer = soundPlayer
    }

    var selectedDuration: TimeInterval { TimeInterval(hours * 3600 + minutes * 60 + seconds) }
    var canStart: Bool { selectedDuration > 0 }
    var progress: Double { totalDuration > 0 ? remaining / totalDuration : 0 }

    var endTimeText: String? {
        guard state == .running, let endDate else { return nil }
        return endDate.formatted(date: .omitted, time: .shortened)
    }

    func onAppear() {
        guard !didLoadSettings else { return }
        didLoadSettings = true
        sound = getSettings.execute().defaultSound
    }

    func applyPreset(minutes preset: Int) {
        hours = preset / 60
        minutes = preset % 60
        seconds = 0
    }

    func start() {
        guard canStart else { return }
        totalDuration = selectedDuration
        remaining = totalDuration
        resume()
    }

    func resume() {
        endDate = Date().addingTimeInterval(remaining)
        state = .running
        startTicker()
        let duration = remaining
        let endSound = self.sound
        let notification = timerNotification
        Task { await notification.schedule(after: duration, sound: endSound) }
    }

    func pause() {
        tick()
        endDate = nil
        state = .paused
        stopTicker()
        timerNotification.cancel()
    }

    func cancel() {
        stopTicker()
        endDate = nil
        remaining = 0
        state = .idle
        timerNotification.cancel()
    }

    // MARK: - Private

    private func tick() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining <= 0 { finish() }
    }

    private func finish() {
        stopTicker()
        endDate = nil
        remaining = 0
        state = .idle
        soundPlayer.play(sound)
        isFinishedAlertPresented = true
    }

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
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
