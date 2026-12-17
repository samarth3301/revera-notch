import SwiftUI

/// The one gauge in the app: the notch's bottom edge fills from left to right.
struct EdgeGauge: View {
    var level: Double
    var tint: Color
    var shape: NotchShape
    var thickness: Double
    var hasGlow: Bool

    var body: some View {
        let style = StrokeStyle(lineWidth: thickness, lineCap: .round)
        let edge = NotchEdge(shape: shape, inset: thickness / 2)
        ZStack {
            edge.stroke(Color.white.opacity(0.16), style: style)
            edge.stroke(tint, style: style)
                .mask(alignment: .leading) {
                    GeometryReader { proxy in
                        Rectangle()
                            .frame(width: shape.flare + (proxy.size.width - shape.flare * 2) * level.clamped(to: 0...1))
                    }
                }
                .shadow(color: hasGlow ? tint.opacity(0.75) : .clear, radius: 4)
        }
        .allowsHitTesting(false)
    }
}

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
        TimelineView(.periodic(from: .now, by: 0.5)) { context in
            let level = draggedLevel ?? item.progress(at: context.date)
            let isActive = isHovering || draggedLevel != nil
            ZStack(alignment: .bottom) {
                EdgeGauge(
                    level: level, tint: tint, shape: shape, thickness: isActive ? thickness * 2 : thickness, hasGlow: hasGlow)
                    .animation(draggedLevel == nil ? .linear(duration: 0.5) : nil, value: level)
                grabArea(level: level, isActive: isActive)
            }
            .animation(.snappy(duration: 0.18), value: isActive)
            .accessibilityElement()
            .accessibilityLabel("Playback position")
            .accessibilityValue("\((level * item.duration).clockLabel) of \(item.duration.clockLabel)")
            .accessibilityAdjustableAction { direction in
                onSeek(level + (direction == .increment ? 0.05 : -0.05))
            }
        }
    }

    private func grabArea(level: Double, isActive: Bool) -> some View {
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
                            .transition(.opacity)
                    }
                }
                .frame(width: width)
                .padding(.horizontal, shape.flare)
        }
        .frame(height: Self.grabHeight)
    }
}
