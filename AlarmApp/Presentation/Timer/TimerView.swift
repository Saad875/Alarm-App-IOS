import SwiftUI

struct TimerView: View {
    @Bindable var viewModel: TimerViewModel

    private let presets = [1, 3, 5, 10, 15, 30]

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                if viewModel.state == .idle {
                    durationPickers
                    presetRow
                } else {
                    progressRing
                }

                controls

                if viewModel.state == .idle {
                    Picker("When Timer Ends", selection: $viewModel.sound) {
                        ForEach(AlarmSound.allCases) { sound in
                            Text(sound.displayName).tag(sound)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.12)))
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Timer")
            .alert("Time's up!", isPresented: $viewModel.isFinishedAlertPresented) {
                Button("OK", role: .cancel) {}
            }
            .onAppear { viewModel.onAppear() }
        }
    }

    private var durationPickers: some View {
        HStack(spacing: 0) {
            wheel($viewModel.hours, range: 0..<24, unit: "hours")
            wheel($viewModel.minutes, range: 0..<60, unit: "min")
            wheel($viewModel.seconds, range: 0..<60, unit: "sec")
        }
        .frame(height: 200)
    }

    private func wheel(_ selection: Binding<Int>, range: Range<Int>, unit: String) -> some View {
        HStack(spacing: 4) {
            Picker(unit, selection: selection) {
                ForEach(range, id: \.self) { value in
                    Text("\(value)").tag(value)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 64)
            .clipped()
            Text(unit).font(.headline)
        }
        .frame(maxWidth: .infinity)
    }

    private var presetRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(presets, id: \.self) { preset in
                    Button("\(preset) min") { viewModel.applyPreset(minutes: preset) }
                        .buttonStyle(.bordered)
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 12)
            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: viewModel.progress)
            VStack(spacing: 8) {
                Text(TimeFormatting.countdown(viewModel.remaining))
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .monospacedDigit()
                if let end = viewModel.endTimeText {
                    Label(end, systemImage: "bell.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Paused").font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 280, height: 280)
        .padding(.top, 20)
    }

    private var controls: some View {
        HStack {
            Button("Cancel") { viewModel.cancel() }
                .buttonStyle(CircleButtonStyle(color: .gray))
                .disabled(viewModel.state == .idle)
                .opacity(viewModel.state == .idle ? 0.5 : 1)

            Spacer()

            switch viewModel.state {
            case .idle:
                Button("Start") { viewModel.start() }
                    .buttonStyle(CircleButtonStyle(color: .green))
                    .disabled(!viewModel.canStart)
                    .opacity(viewModel.canStart ? 1 : 0.5)
            case .running:
                Button("Pause") { viewModel.pause() }
                    .buttonStyle(CircleButtonStyle(color: .orange))
            case .paused:
                Button("Resume") { viewModel.resume() }
                    .buttonStyle(CircleButtonStyle(color: .green))
            }
        }
        .padding(.horizontal, 8)
    }
}
