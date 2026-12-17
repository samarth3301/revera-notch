import SwiftUI

struct BackdropView: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(NowPlayingService.self) private var nowPlaying
    let isOpen: Bool
    let notchHeight: Double
    let tint: Color

    var body: some View {
        ZStack {
            Color.black
            if isOpen {
                decoration
                    // Stays pure black beside the hardware notch so the two read as one piece.
                    .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).padding(.top, notchHeight))
                    .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var decoration: some View {
        switch settings.current.appearance.backdrop {
        case .black:
            EmptyView()
        case .tinted:
            tint.opacity(0.22)
        case .artwork:
            if let artwork = nowPlaying.artwork {
                Color.clear.overlay {
                    Image(nsImage: artwork).resizable().scaledToFill().blur(radius: 40).opacity(0.5)
                }
            }
        }
    }
}
