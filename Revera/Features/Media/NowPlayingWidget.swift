import SwiftUI

struct NowPlayingWidget: View {
    @Environment(NowPlayingService.self) private var nowPlaying
    @Environment(SettingsStore.self) private var settings

    var body: some View {
        if let item = nowPlaying.item {
            HStack(spacing: 16) {
                artwork(for: item)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.notchPrimary)
                    Text(item.artist.isEmpty ? item.album : item.artist)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.notchSecondary)
                    Spacer(minLength: 4)
                    controls(isPlaying: item.isPlaying)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
        } else {
            EmptyState(symbol: "music.note", message: "Play something and it shows up here")
        }
    }

    private func artwork(for item: NowPlaying) -> some View {
        Button(action: nowPlaying.openSourceApp) {
            ArtworkImage(image: nowPlaying.artwork)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .scaleEffect(item.isPlaying ? 1 : 0.94)
                .opacity(item.isPlaying ? 1 : 0.6)
                .animation(settings.current.appearance.motion.animation, value: item.isPlaying)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open the app playing \(item.title)")
    }

    private func controls(isPlaying: Bool) -> some View {
        HStack(spacing: 4) {
            ForEach(settings.current.media.controls) { control in
                let isMain = control == .playPause
                Button { nowPlaying.perform(control) } label: {
                    Image(systemName: control.symbol(isPlaying: isPlaying))
                        .font(.system(size: isMain ? 20 : 14, weight: .semibold))
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(NotchButtonStyle(size: isMain ? 38 : 32))
                .accessibilityLabel(isMain ? (isPlaying ? "Pause" : "Play") : control.title)
            }
        }
        .foregroundStyle(Color.notchPrimary)
        .padding(.leading, -8)
    }
}

struct ArtworkImage: View {
    let image: NSImage?

    var body: some View {
        Color.notchFill
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image {
                    Image(nsImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "music.note").foregroundStyle(Color.notchSecondary)
                }
            }
            .clipped()
    }
}

private extension MediaControl {
    func symbol(isPlaying: Bool) -> String {
        switch self {
        case .shuffle: "shuffle"
        case .back15: "gobackward.15"
        case .previous: "backward.fill"
        case .playPause: isPlaying ? "pause.fill" : "play.fill"
        case .next: "forward.fill"
        case .forward15: "goforward.15"
        case .repeat: "repeat"
        }
    }
}
