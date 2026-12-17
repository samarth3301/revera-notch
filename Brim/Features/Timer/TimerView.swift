import SwiftUI

struct TimerView: View {
    @Environment(CountdownTimer.self) private var timer
    @Environment(SettingsStore.self) private var settings

    var body: some View {
        Group {
            if let countdown = timer.countdown {
                running(countdown)
            } else {
                presets
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var presets: some View {
        VStack(spacing: 12) {
            Text("Start a timer")
                .font(.system(size: 13))
                .foregroundStyle(Color.notchSecondary)
            HStack(spacing: 8) {
                ForEach(settings.current.timer.presetMinutes, id: \.self) { minutes in
                    Button { timer.start(minutes: minutes) } label: {
                        VStack(spacing: -2) {
                            Text("\(minutes)").font(.system(size: 22, weight: .semibold)).fontWidth(.compressed)
                            Text("min").font(.system(size: 11)).foregroundStyle(Color.notchSecondary)
                        }
                        .foregroundStyle(Color.notchPrimary)
                        .frame(width: 60, height: 54)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.notchFill))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Start a \(minutes) minute timer")
                }
            }
        }
    }

    private func running(_ countdown: Countdown) -> some View {
        VStack(spacing: 8) {
            TimelineView(.periodic(from: .now, by: 0.5)) { context in
                Text(countdown.remaining(at: context.date).clockLabel)
                    .font(.system(size: 52, weight: .semibold))
                    .fontWidth(.compressed)
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                    .foregroundStyle(countdown.isPaused ? Color.notchSecondary : Color.notchPrimary)
            }
            HStack(spacing: 8) {
                Button(countdown.isPaused ? "Resume" : "Pause", action: timer.togglePause)
                Button("Add 5 min") { timer.extend(byMinutes: 5) }
                Button("Stop", action: timer.stop)
            }
            .buttonStyle(PillButtonStyle())
        }
    }
}

extension TimeInterval {
    /// Rounds up so a countdown shows 0:01 until it is really over.
    var clockLabel: String {
        let total = Int(rounded(.up))
        let (hours, minutes, seconds) = (total / 3600, total / 60 % 60, total % 60)
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)
    }
}
