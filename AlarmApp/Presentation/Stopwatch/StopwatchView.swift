import SwiftUI

struct StopwatchView: View {
    @Bindable var viewModel: StopwatchViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text(TimeFormatting.stopwatch(viewModel.elapsed))
                    .font(.system(size: 72, weight: .thin, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding(.top, 40)

                controls

                List {
                    if viewModel.hasStarted {
                        lapRow(number: viewModel.laps.count + 1,
                               time: viewModel.currentLapTime,
                               color: .primary)
                    }
                    ForEach(viewModel.laps) { lap in
                        lapRow(number: lap.number, time: lap.duration, color: color(for: lap))
                    }
                }
                .listStyle(.plain)
            }
            .padding(.horizontal)
            .navigationTitle("Stopwatch")
        }
    }

    private var controls: some View {
        HStack {
            if viewModel.isRunning {
                Button("Lap") { viewModel.lap() }
                    .buttonStyle(CircleButtonStyle(color: .gray))
            } else {
                Button("Reset") { viewModel.reset() }
                    .buttonStyle(CircleButtonStyle(color: .gray))
                    .disabled(!viewModel.hasStarted)
                    .opacity(viewModel.hasStarted ? 1 : 0.5)
            }

            Spacer()

            if viewModel.isRunning {
                Button("Stop") { viewModel.stop() }
                    .buttonStyle(CircleButtonStyle(color: .red))
            } else {
                Button("Start") { viewModel.start() }
                    .buttonStyle(CircleButtonStyle(color: .green))
            }
        }
        .padding(.horizontal, 8)
    }

    private func lapRow(number: Int, time: TimeInterval, color: Color) -> some View {
        HStack {
            Text("Lap \(number)")
            Spacer()
            Text(TimeFormatting.stopwatch(time)).monospacedDigit()
        }
        .foregroundStyle(color)
    }

    private func color(for lap: Lap) -> Color {
        if lap.id == viewModel.fastestLapID { return .green }
        if lap.id == viewModel.slowestLapID { return .red }
        return .primary
    }
}
