import SwiftUI
import UniformTypeIdentifiers

struct NotchView: View {
    @Bindable var model: NotchModel
    @Environment(SettingsStore.self) private var settings
    @Environment(NowPlayingService.self) private var nowPlaying
    @Environment(CountdownTimer.self) private var timer
    @Environment(ShelfStore.self) private var shelf
    @Environment(HUDCenter.self) private var hud
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var appearance: AppSettings.Appearance { settings.current.appearance }

    var body: some View {
        let size = model.visibleSize
        let shape = outline
        ZStack(alignment: .top) {
            if model.isOpen {
                OpenNotchView(model: model)
                    .frame(width: appearance.openWidth, height: appearance.openHeight)
                    .transition(.blurReplace)
            } else {
                ClosedNotchView(model: model, tint: tint)
                    .transition(.opacity)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .padding(.horizontal, shape.flare)
        .background { BackdropView(isOpen: model.isOpen, notchHeight: model.metrics.size.height, tint: tint) }
        .clipShape(shape)
        .overlay { if appearance.brimEnabled { gauge(shape: shape) } }
        .contentShape(shape)
        .shadow(color: .black.opacity(model.isOpen ? 0.45 : 0), radius: 14, y: 6)
        .opacity(model.isInvisible ? 0 : 1)
        .onTapGesture { if !model.isOpen { model.open() } }
        .onDrop(of: [.fileURL], isTargeted: $model.isDropTargeted, perform: receiveDrop)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .fontDesign(appearance.fontDesign.value)
        .animation(motion, value: size)
        .animation(motion, value: model.isOpen)
        .animation(motion, value: model.activity)
        .environment(\.colorScheme, .dark)
        .ignoresSafeArea()
    }

    private var motion: Animation? {
        reduceMotion ? .easeInOut(duration: 0.15) : appearance.motion.animation
    }

    private var outline: NotchShape {
        if model.isOpen { return NotchShape(flare: 12, cornerRadius: appearance.openCornerRadius) }
        let isPlain = model.activity == .idle && model.metrics.isHardware && !model.isHovering
        return NotchShape(flare: isPlain ? 0 : 6, cornerRadius: appearance.closedCornerRadius)
    }

    private var tint: Color {
        if appearance.tint == .artwork, let artwork = nowPlaying.artworkTint { return Color(nsColor: artwork) }
        return Color(hex: appearance.accentHex) ?? .white
    }

    @ViewBuilder
    private func gauge(shape: NotchShape) -> some View {
        if model.isOpen {
            if let event = hud.current, let level = event.level {
                staticGauge(shape: shape, tint: event.tone.color, level: level)
                    .animation(.snappy(duration: 0.15), value: level)
            } else if model.tab == .timer, let countdown = timer.countdown {
                liveGauge(shape: shape, tint: tint, level: countdown.progress)
            } else if model.tab == .home, settings.current.media.enabled, let item = nowPlaying.item, item.duration > 0 {
                BrimScrubber(
                    item: item, tint: tint, shape: shape, thickness: appearance.brimThickness,
                    hasGlow: appearance.brimGlow, onSeek: nowPlaying.seek(toProgress:))
            }
        } else {
            closedGauge(shape: shape)
        }
    }

    @ViewBuilder
    private func closedGauge(shape: NotchShape) -> some View {
        switch model.activity {
        case .idle:
            EmptyView()
        case .hud(let event):
            if let level = event.level {
                staticGauge(shape: shape, tint: event.tone.color, level: level)
                    .animation(.snappy(duration: 0.15), value: level)
            }
        case .timer:
            liveGauge(shape: shape, tint: tint) { timer.countdown?.progress(at: $0) ?? 0 }
        case .media:
            if let item = nowPlaying.item, item.duration > 0 {
                liveGauge(shape: shape, tint: tint, level: item.progress)
            }
        }
    }

    private func liveGauge(shape: NotchShape, tint: Color, level: @escaping (Date) -> Double) -> some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            staticGauge(shape: shape, tint: tint, level: level(context.date))
        }
    }

    private func staticGauge(shape: NotchShape, tint: Color, level: Double) -> some View {
        BrimGauge(
            level: level, tint: tint, shape: shape, thickness: appearance.brimThickness, hasGlow: appearance.brimGlow)
    }

    private func receiveDrop(_ providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                guard let url else { return }
                Task { @MainActor in shelf.add([url]) }
            }
        }
        model.open(.shelf)
        return !providers.isEmpty
    }
}

extension HUDEvent.Tone {
    var color: Color {
        switch self {
        case .normal: .white
        case .positive: .positive
        case .critical: .critical
        }
    }
}

private struct BackdropView: View {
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
