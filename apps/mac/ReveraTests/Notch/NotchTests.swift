import QuartzCore
import Testing
@testable import Revera

struct NotchLayoutTests {
    private let notch = CGSize(width: 200, height: 32)

    private func closedSize(
        _ activity: LiveActivity, isHovering: Bool = false, edgeEnabled: Bool = true
    ) -> CGSize {
        var appearance = AppSettings.Appearance()
        appearance.edgeEnabled = edgeEnabled
        appearance.edgeThickness = 3
        return NotchLayout.closedSize(notch: notch, activity: activity, isHovering: isHovering, appearance: appearance)
    }

    @Test func idleMatchesTheNotch() {
        #expect(closedSize(.idle) == notch)
    }

    @Test func activitiesAddAWingOnEachSide() {
        for activity in [LiveActivity.media, .timer, .hud(HUDEvent(level: 0.5))] {
            let wing: CGFloat = NotchLayout.wingWidth(for: activity, notch: notch)
            #expect(wing > 0)
            #expect(closedSize(activity).width == notch.width + wing * 2)
        }
    }

    @Test func reveraAddsHeightOnlyWhenEnabled() {
        #expect(closedSize(.timer).height >= notch.height + 3)
        #expect(closedSize(.timer, edgeEnabled: false).height == notch.height)
    }

    @Test func messagesAddALine() {
        let plain = closedSize(.hud(HUDEvent(level: 0.5)))
        let message = closedSize(.hud(HUDEvent(level: 0.5, message: "Low")))
        #expect(message == CGSize(width: plain.width, height: plain.height + NotchLayout.messageHeight))
    }

    @Test func hoveringGrowsEveryState() {
        for activity in [LiveActivity.idle, .media, .hud(HUDEvent(message: "Low"))] {
            let resting = closedSize(activity)
            let hovering = closedSize(activity, isHovering: true)
            #expect(hovering.width == resting.width + NotchLayout.hoverGrowth.width)
            #expect(hovering.height == resting.height + NotchLayout.hoverGrowth.height)
        }
    }

    @Test func windowLeavesRoomAroundTheOpenNotch() {
        let appearance = AppSettings.Appearance()
        let window = NotchLayout.windowSize(appearance: appearance)
        #expect(window.width > appearance.openWidth)
        #expect(window.height > appearance.openHeight)
    }

    @Test func placementFollowsTheScreenOrigin() {
        let screen = CGRect(x: -1000, y: 300, width: 1000, height: 800)
        #expect(NotchLayout.topCentered(notch, in: screen) == CGRect(x: -600, y: 1068, width: 200, height: 32))
    }
}

struct SwipeRecognizerTests {
    @Test(arguments: [
        (50, 5, .right), (-50, 5, .left), (5, 50, .down), (5, -50, .up),
    ] as [(Double, Double, SwipeRecognizer.Swipe)])
    func recognizesDirection(dx: Double, dy: Double, swipe: SwipeRecognizer.Swipe) {
        var recognizer = SwipeRecognizer()
        #expect(recognizer.track(dx: dx, dy: dy, phase: .began) == swipe)
    }

    @Test func accumulatesTravelAndFiresOncePerGesture() {
        var recognizer = SwipeRecognizer()
        #expect(recognizer.track(dx: 0, dy: 20, phase: .began) == nil)
        #expect(recognizer.track(dx: 0, dy: 19, phase: .changed) == nil)
        #expect(recognizer.track(dx: 0, dy: 1, phase: .changed) == .down)
        #expect(recognizer.track(dx: 0, dy: 100, phase: .changed) == nil)
        #expect(recognizer.track(dx: 0, dy: 0, phase: .ended) == nil)
        #expect(recognizer.track(dx: 0, dy: 100, phase: .changed) == nil)
        #expect(recognizer.track(dx: -100, dy: 0, phase: .began) == .left)
    }

    @Test func newGestureForgetsEarlierTravel() {
        var recognizer = SwipeRecognizer()
        #expect(recognizer.track(dx: 30, dy: 0, phase: .began) == nil)
        #expect(recognizer.track(dx: 0, dy: 0, phase: .ended) == nil)
        #expect(recognizer.track(dx: 30, dy: 0, phase: .began) == nil)
    }
}

struct BatteryStateTests {
    private func event(from previous: (Int, Bool), to current: (Int, Bool)) -> HUDEvent? {
        BatteryState(level: current.0, isPluggedIn: current.1)
            .event(after: BatteryState(level: previous.0, isPluggedIn: previous.1), lowLevel: 20)
    }

    @Test func announcesPowerSourceChanges() throws {
        let plugged = try #require(event(from: (50, false), to: (50, true)))
        #expect(plugged.tone == .positive)
        #expect(plugged.level == 0.5)
        let unplugged = try #require(event(from: (50, true), to: (50, false)))
        #expect(unplugged.tone == .normal)
    }

    @Test func warnsOnceWhenCrossingTheLowLevel() {
        #expect(event(from: (21, false), to: (20, false))?.tone == .critical)
        #expect(event(from: (25, false), to: (15, false))?.tone == .critical)
        #expect(event(from: (20, false), to: (19, false)) == nil)
    }

    @Test func staysQuietOtherwise() {
        #expect(event(from: (60, false), to: (59, false)) == nil)
        #expect(event(from: (21, true), to: (20, true)) == nil)
        #expect(event(from: (19, false), to: (21, false)) == nil)
    }
}


struct PlaybackGaugeTests {
    private typealias GaugeView = PlaybackGauge.GaugeView

    private func values(_ animation: CAKeyframeAnimation?) -> [Double] {
        (animation?.values ?? []).compactMap { $0 as? Double }
    }

    private func keyTimes(_ animation: CAKeyframeAnimation?) -> [Double] {
        (animation?.keyTimes ?? []).map(\.doubleValue)
    }

    @Test func firstShowingRunsStraightToTheEnd() {
        let animation = GaugeView.fillAnimation(from: nil, to: 0.25, secondsUntilEnd: 150)
        #expect(values(animation) == [0.25, 1])
        #expect(keyTimes(animation) == [0, 1])
        #expect(animation?.duration == 150)
    }

    @Test func updatesBlendFromWhatIsShownThenRunToTheEnd() {
        let animation = GaugeView.fillAnimation(from: 0.1, to: 0.5, secondsUntilEnd: 100)
        #expect(values(animation) == [0.1, 0.5 + 0.5 * GaugeView.blendDuration / 100, 1])
        #expect(keyTimes(animation) == [0, GaugeView.blendDuration / 100, 1])
        #expect(animation?.duration == 100)
    }

    @Test func nearTheEndRunsStraightToTheEnd() {
        let animation = GaugeView.fillAnimation(from: 0.99, to: 0.999, secondsUntilEnd: 0.2)
        #expect(values(animation) == [0.99, 1])
        #expect(animation?.duration == 0.2)
    }

    @Test func pausingBlendsToTheHeldLevel() {
        let animation = GaugeView.fillAnimation(from: 0.3, to: 0.4, secondsUntilEnd: nil)
        #expect(values(animation) == [0.3, 0.4])
        #expect(animation?.duration == GaugeView.blendDuration)
    }

    @Test func stillLevelsNeedNoAnimation() {
        #expect(GaugeView.fillAnimation(from: nil, to: 0.4, secondsUntilEnd: nil) == nil)
        #expect(GaugeView.fillAnimation(from: 0.4, to: 0.4, secondsUntilEnd: nil) == nil)
    }
}
