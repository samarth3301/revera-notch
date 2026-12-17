import Foundation
import Testing
@testable import Revera

struct CountdownTests {
    private let start = Date(timeIntervalSince1970: 1_000_000)

    @Test func countsDownToZero() {
        let countdown = Countdown(duration: 100, startingAt: start)
        #expect(countdown.remaining(at: start) == 100)
        #expect(countdown.remaining(at: start + 25) == 75)
        #expect(countdown.progress(at: start + 25) == 0.25)
        #expect(countdown.remaining(at: start + 500) == 0)
        #expect(countdown.progress(at: start + 500) == 1)
    }

    @Test func clockAnchorTicksJustAfterEachWholeSecond() {
        var countdown = Countdown(duration: 100, startingAt: start + 0.37)
        countdown.extend(by: 60)
        let anchor = countdown.clockAnchor
        #expect(abs(anchor.timeIntervalSince(start + 0.37)) < 0.01)
        for second in [0.0, 1, 59, 159] {
            #expect(countdown.remaining(at: anchor + second).clockLabel == (160 - second).clockLabel)
            #expect(countdown.remaining(at: anchor + second - 0.002).clockLabel == (161 - second).clockLabel)
        }
    }

    @Test func pausedTimeDoesNotCount() {
        var countdown = Countdown(duration: 100, startingAt: start)
        countdown.togglePause(at: start + 30)
        #expect(countdown.isPaused)
        #expect(countdown.remaining(at: start + 1000) == 70)

        countdown.togglePause(at: start + 1000)
        #expect(!countdown.isPaused)
        #expect(countdown.remaining(at: start + 1010) == 60)
    }

    @Test func extendingAddsTimeWhileRunning() {
        var countdown = Countdown(duration: 100, startingAt: start)
        countdown.extend(by: 100)
        #expect(countdown.duration == 200)
        #expect(countdown.remaining(at: start + 50) == 150)
        #expect(countdown.progress(at: start + 50) == 0.25)
    }

    @Test func extendingAddsTimeWhilePaused() {
        var countdown = Countdown(duration: 100, startingAt: start)
        countdown.togglePause(at: start + 50)
        countdown.extend(by: 60)
        #expect(countdown.isPaused)
        #expect(countdown.remaining(at: start + 500) == 110)
        countdown.togglePause(at: start + 500)
        #expect(countdown.remaining(at: start + 510) == 100)
    }

    @Test(arguments: [
        (0, "0:00"), (0.2, "0:01"), (9, "0:09"), (59.1, "1:00"), (61, "1:01"),
        (3599, "59:59"), (3599.5, "1:00:00"), (3661, "1:01:01"), (36000, "10:00:00"),
    ] as [(TimeInterval, String)])
    func clockLabel(seconds: TimeInterval, label: String) {
        #expect(seconds.clockLabel == label)
    }
}
