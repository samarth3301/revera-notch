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
