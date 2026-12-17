import SwiftUI

/// Lets the open notch's edge be dragged to seek.
struct EdgeScrubber: View {
    let item: NowPlaying
    let tint: Color
    let shape: NotchShape
    let thickness: Double
    let hasGlow: Bool
    let onSeek: (Double) -> Void

    @State private var isHovering = false
    @State private var draggedLevel: Double?

    private static let grabHeight = 16.0

    var body: some View {
        let isActive = isHovering || draggedLevel != nil
        ZStack(alignment: .bottom) {
            PlaybackGauge(
                item: item, heldLevel: draggedLevel, tint: tint, shape: shape,
                thickness: isActive ? thickness * 2 : thickness, hasGlow: hasGlow)
                .padding(-PlaybackGauge.GaugeView.margin)
                .allowsHitTesting(false)
            grabArea(isActive: isActive)
        }
        .animation(.snappy(duration: 0.18), value: isActive)
        .accessibilityElement()
        .accessibilityLabel("Playback position")
        .accessibilityValue("\((level(at: .now) * item.duration).clockLabel) of \(item.duration.clockLabel)")
        .accessibilityAdjustableAction { direction in
            onSeek(level(at: .now) + (direction == .increment ? 0.05 : -0.05))
        }
    }

    private func level(at date: Date) -> Double {
        draggedLevel ?? item.progress(at: date)
    }

    private func grabArea(isActive: Bool) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width - shape.flare * 2
            Color.clear
                .contentShape(Rectangle())
                .onHover { isHovering = $0 }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { draggedLevel = ($0.location.x / width).clamped(to: 0...1) }
                        .onEnded { _ in
                            if let draggedLevel { onSeek(draggedLevel) }
                            draggedLevel = nil
                        })
                .overlay(alignment: .topLeading) {
                    if isActive {
                        TimelineView(.periodic(from: .now, by: 0.5)) { context in
                            timeBubble(level: level(at: context.date), width: width)
                        }
                        .transition(.opacity)
                    }
                }
                .frame(width: width)
                .padding(.horizontal, shape.flare)
        }
        .frame(height: Self.grabHeight)
    }

    private func timeBubble(level: Double, width: Double) -> some View {
        Text("\((level * item.duration).clockLabel) / \(item.duration.clockLabel)")
            .font(.system(size: 11, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(.black)
            .padding(.horizontal, 7)
            .frame(height: 18)
            .background(Capsule().fill(tint))
            .fixedSize()
            .frame(width: 0)
            .offset(x: (width * level).clamped(to: 48...max(48, width - 48)), y: -12)
    }
}
