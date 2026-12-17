import SwiftUI

/// Content beside and below the closed notch. Nothing can be drawn behind the camera itself.
struct ClosedNotchView: View {
    let model: NotchModel
    let tint: Color
    @Environment(SettingsStore.self) private var settings
    @Environment(NowPlayingService.self) private var nowPlaying
    @Environment(CountdownTimer.self) private var timer

    var body: some View {
        let notch = model.metrics.size
        let wing = NotchLayout.wingWidth(for: model.activity, notch: notch)
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                leading.frame(width: wing)
                Spacer(minLength: notch.width)
                trailing.frame(width: wing)
            }
            .frame(height: notch.height)
            if case .hud(let event) = model.activity, let message = event.message {
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .padding(.horizontal, 18)
                    .frame(height: NotchLayout.messageHeight)
                    .transition(.opacity)
            }
        }
        .foregroundStyle(Color.notchPrimary)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var leading: some View {
        switch model.activity {
        case .idle:
            EmptyView()
        case .media:
            artwork
        case .timer:
            Image(systemName: "timer").font(.system(size: 14, weight: .medium)).foregroundStyle(tint)
        case .hud(let event):
            if let symbol = event.symbol {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(event.tone.color)
                    .contentTransition(.symbolEffect(.replace))
            } else {
                artwork
            }
        }
    }

    @ViewBuilder
    private var trailing: some View {
        switch model.activity {
        case .idle:
            EmptyView()
        case .media:
            mediaIndicator
        case .timer:
            if let countdown = timer.countdown {
                TimelineView(.periodic(from: countdown.clockAnchor, by: 1)) { context in
                    numeral(countdown.remaining(at: context.date).clockLabel)
                }
            }
        case .hud(let event):
            if let level = event.level {
                numeral("\(Int((level * 100).rounded()))%")
            } else if event.symbol == nil {
                mediaIndicator
            }
        }
    }

    private var artwork: some View {
        ArtworkImage(image: nowPlaying.artwork)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .frame(height: model.metrics.size.height - 14)
    }

    @ViewBuilder
    private var mediaIndicator: some View {
        switch settings.current.media.closedIndicator {
        case .none:
            EmptyView()
        case .bars:
            PlaybackBars(color: tint, isPlaying: nowPlaying.item?.isPlaying ?? false)
        case .remainingTime:
            if let item = nowPlaying.item, item.duration > 0 {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    numeral((item.duration - item.elapsed(at: context.date)).clockLabel)
                }
            }
        }
    }

    private func numeral(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .monospacedDigit()
            .contentTransition(.numericText())
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}
