import SwiftUI

/// `EdgeGauge` for a playing track. Core Animation moves the fill in the window server, so playback costs Revera no CPU.
struct PlaybackGauge: NSViewRepresentable {
    let item: NowPlaying
    let heldLevel: Double?
    let tint: Color
    let shape: NotchShape
    let thickness: Double
    let hasGlow: Bool

    func makeNSView(context: Context) -> GaugeView { GaugeView() }

    func updateNSView(_ view: GaugeView, context: Context) {
        let isAnimated = context.transaction.animation != nil && !context.transaction.disablesAnimations
        view.update(
            tint: NSColor(tint).cgColor, track: NSColor(Color.white.opacity(0.16)).cgColor, shape: shape,
            thickness: thickness, hasGlow: hasGlow, animated: isAnimated)
        view.follow(item, heldAt: heldLevel)
    }

    final class GaugeView: NSView {
        static let blendDuration = 0.5
        /// Room around the edge for the glow, so no host view can clip it.
        static let margin = 16.0
        private static let progressKey = "progress"
        private let canvas = CALayer()
        private let track = CAShapeLayer()
        private let glow = CALayer()
        private let fill = CAShapeLayer()
        private let reveal = CALayer()
        private let flareReveal = CALayer()
        private let progress = CALayer()
        private var shape = NotchShape(flare: 0, cornerRadius: 0)
        private var thickness = 0.0
        private var followedItem: NowPlaying?
        private var heldLevel: Double?

        init() {
            super.init(frame: .zero)
            wantsLayer = true
            canvas.isGeometryFlipped = true
            for line in [track, fill] {
                line.fillColor = nil
                line.lineCap = .round
            }
            glow.shadowOffset = .zero
            glow.shadowRadius = 4
            for part in [flareReveal, progress] {
                part.backgroundColor = .black
            }
            progress.anchorPoint = CGPoint(x: 0, y: 0.5)
            reveal.addSublayer(flareReveal)
            reveal.addSublayer(progress)
            fill.mask = reveal
            glow.addSublayer(fill)
            canvas.addSublayer(track)
            canvas.addSublayer(glow)
            layer?.addSublayer(canvas)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError() }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidChangeBackingProperties() {
            super.viewDidChangeBackingProperties()
            let scale = window?.backingScaleFactor ?? 2
            for layer in [canvas, track, glow, fill, reveal, flareReveal, progress] {
                layer.contentsScale = scale
            }
        }

        override func layout() {
            super.layout()
            layoutLayers()
        }

        private func layoutLayers() {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            let area = CGRect(origin: .zero, size: bounds.insetBy(dx: Self.margin, dy: Self.margin).size)
            canvas.frame = area.offsetBy(dx: Self.margin, dy: Self.margin)
            for layer in [track, glow, fill, reveal] {
                layer.frame = area
            }
            flareReveal.frame = CGRect(x: 0, y: 0, width: shape.flare, height: area.height)
            progress.bounds = CGRect(x: 0, y: 0, width: max(0, area.width - shape.flare * 2), height: area.height)
            progress.position = CGPoint(x: shape.flare, y: area.midY)
            let path = NotchEdge(shape: shape, inset: thickness / 2).path(in: area).cgPath
            track.path = path
            fill.path = path
            CATransaction.commit()
        }

        func update(tint: CGColor, track trackColor: CGColor, shape: NotchShape, thickness: Double, hasGlow: Bool, animated: Bool) {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            track.strokeColor = trackColor
            fill.strokeColor = tint
            glow.shadowColor = tint.copy(alpha: tint.alpha * 0.75)
            glow.shadowOpacity = hasGlow ? 1 : 0
            if shape != self.shape || thickness != self.thickness {
                let previousPath = track.presentation()?.path ?? track.path
                let previousWidth = track.presentation()?.lineWidth ?? track.lineWidth
                self.shape = shape
                self.thickness = thickness
                layoutLayers()
                for line in [track, fill] {
                    line.lineWidth = thickness
                    if animated, let previousPath {
                        line.add(Self.spring("path", from: previousPath), forKey: "path")
                        line.add(Self.spring("lineWidth", from: previousWidth), forKey: "lineWidth")
                    }
                }
            }
            CATransaction.commit()
        }

        func follow(_ item: NowPlaying, heldAt heldLevel: Double?) {
            guard item != followedItem || heldLevel != self.heldLevel else { return }
            let blendsIn = followedItem != nil && heldLevel == nil
            followedItem = item
            self.heldLevel = heldLevel

            let now = Date.now
            let level = heldLevel ?? item.progress(at: now)
            let secondsUntilEnd = heldLevel == nil ? item.secondsUntilEnd(at: now) : nil
            let shown = Double((progress.presentation() ?? progress).transform.m11)
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            progress.removeAnimation(forKey: Self.progressKey)
            progress.transform = CATransform3DMakeScale(secondsUntilEnd == nil ? level : 1, 1, 1)
            if let animation = Self.fillAnimation(from: blendsIn ? shown : nil, to: level, secondsUntilEnd: secondsUntilEnd) {
                progress.add(animation, forKey: Self.progressKey)
            }
            CATransaction.commit()
        }

        /// Eases from what is on screen to `level` like the step animation it replaces, then runs to the end of the track.
        static func fillAnimation(from shown: Double?, to level: Double, secondsUntilEnd: TimeInterval?) -> CAKeyframeAnimation? {
            let blend = shown == nil ? 0 : blendDuration
            var values = [shown ?? level]
            var keyTimes = [0.0]
            let duration: TimeInterval
            if let secondsUntilEnd {
                duration = secondsUntilEnd
                if blend > 0, blend < secondsUntilEnd {
                    values.append(level + (1 - level) * blend / secondsUntilEnd)
                    keyTimes.append(blend / secondsUntilEnd)
                }
                values.append(1)
            } else {
                guard blend > 0, values[0] != level else { return nil }
                duration = blend
                values.append(level)
            }
            keyTimes.append(1)
            let animation = CAKeyframeAnimation(keyPath: "transform.scale.x")
            animation.values = values
            animation.keyTimes = keyTimes.map { NSNumber(value: $0) }
            animation.duration = duration
            return animation
        }

        private static func spring(_ keyPath: String, from value: Any) -> CASpringAnimation {
            let spring = CASpringAnimation(perceptualDuration: 0.18, bounce: 0.15)
            spring.keyPath = keyPath
            spring.fromValue = value
            spring.duration = spring.settlingDuration
            return spring
        }
    }
}
