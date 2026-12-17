import SwiftUI

/// Core Animation runs the loop in the window server, so the bars cost Revera no CPU while music plays.
struct PlaybackBars: NSViewRepresentable {
    let color: Color
    let isPlaying: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeNSView(context: Context) -> BarsView { BarsView() }

    func updateNSView(_ view: BarsView, context: Context) {
        view.update(color: NSColor(color).cgColor, isMoving: isPlaying && !reduceMotion)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: BarsView, context: Context) -> CGSize? {
        BarsView.size
    }

    final class BarsView: NSView {
        static let size = CGSize(width: 17, height: 14)
        private static let durations = [0.46, 0.62, 0.38, 0.54]
        private static let restingHeights = [0.45, 0.8, 0.6, 0.35]
        private let bars = durations.map { _ in CALayer() }

        init() {
            super.init(frame: CGRect(origin: .zero, size: Self.size))
            wantsLayer = true
            for (index, bar) in bars.enumerated() {
                bar.bounds = CGRect(x: 0, y: 0, width: 2.5, height: Self.size.height)
                bar.position = CGPoint(x: 1.5 + Double(index) * 4.5, y: Self.size.height / 2)
                bar.cornerRadius = 1.25
                bar.transform = CATransform3DMakeScale(1, Self.restingHeights[index], 1)
                layer?.addSublayer(bar)
            }
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError() }

        func update(color: CGColor, isMoving: Bool) {
            for (index, bar) in bars.enumerated() {
                bar.backgroundColor = color
                if !isMoving {
                    bar.removeAllAnimations()
                } else if bar.animation(forKey: "bounce") == nil {
                    let bounce = CABasicAnimation(keyPath: "transform.scale.y")
                    bounce.fromValue = 0.25
                    bounce.toValue = 1
                    bounce.duration = Self.durations[index]
                    bounce.autoreverses = true
                    bounce.repeatCount = .infinity
                    bounce.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    bounce.isRemovedOnCompletion = false
                    bar.add(bounce, forKey: "bounce")
                }
            }
        }
    }
}
