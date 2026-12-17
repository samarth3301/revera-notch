import Foundation
import Testing
@testable import Revera

struct SettingsTests {
    private typealias Limits = AppSettings.Limits

    private func decode(_ json: String) throws -> AppSettings {
        try SettingsCodec.decode(Data(json.utf8))
    }

    @Test func missingKeysKeepDefaults() throws {
        let settings = try decode(#"{"appearance": {"openWidth": 700}}"#)
        #expect(settings.appearance.openWidth == 700)
        #expect(settings.appearance.openHeight == AppSettings().appearance.openHeight)
        #expect(settings.general == AppSettings().general)
    }

    @Test func emptyObjectDecodesToDefaults() throws {
        #expect(try decode("{}") == AppSettings())
    }

    @Test func unknownKeysAreIgnored() throws {
        let settings = try decode(#"{"retired": [1], "timer": {"retired": true, "sound": "Ping"}}"#)
        #expect(settings.timer.sound == "Ping")
        #expect(settings.timer.presetMinutes == AppSettings().timer.presetMinutes)
    }

    @Test(arguments: [
        "", "not json", "[]", #"{"appearance": 5}"#, #"{"general": null}"#,
        #"{"appearance": {"openWidth": "wide"}}"#, #"{"general": {"haptics": "yes"}}"#,
        #"{"general": {"openTrigger": "telepathy"}}"#, #"{"layout": {"tabs": ["home", "missing"]}}"#,
    ])
    func malformedInputThrows(json: String) {
        #expect(throws: (any Error).self) { try decode(json) }
    }

    @Test func outOfRangeNumbersAreClamped() throws {
        let low = try decode("""
            {"general": {"openDelay": -1}, "appearance": {"openWidth": 1, "openHeight": 1, "edgeThickness": 0},
             "hud": {"duration": 0, "lowBatteryLevel": -5}, "calendar": {"daysAhead": 0}}
            """)
        #expect(low.general.openDelay == Limits.openDelay.lowerBound)
        #expect(low.appearance.openWidth == Limits.openWidth.lowerBound)
        #expect(low.appearance.openHeight == Limits.openHeight.lowerBound)
        #expect(low.appearance.edgeThickness == Limits.edgeThickness.lowerBound)
        #expect(low.hud.duration == Limits.hudDuration.lowerBound)
        #expect(low.hud.lowBatteryLevel == Limits.lowBatteryLevel.lowerBound)
        #expect(low.calendar.daysAhead == Limits.daysAhead.lowerBound)

        let high = try decode("""
            {"general": {"closeDelay": 99}, "appearance": {"openWidth": 9999, "openCornerRadius": 999},
             "media": {"hideWhenPausedAfter": 9999}, "hud": {"lowBatteryLevel": 100}, "calendar": {"daysAhead": 365}}
            """)
        #expect(high.general.closeDelay == Limits.closeDelay.upperBound)
        #expect(high.appearance.openWidth == Limits.openWidth.upperBound)
        #expect(high.appearance.openCornerRadius == Limits.openCornerRadius.upperBound)
        #expect(high.media.hideWhenPausedAfter == Limits.hideWhenPausedAfter.upperBound)
        #expect(high.hud.lowBatteryLevel == Limits.lowBatteryLevel.upperBound)
        #expect(high.calendar.daysAhead == Limits.daysAhead.upperBound)
    }

    @Test func duplicatesAreRemovedInOrder() throws {
        let settings = try decode("""
            {"layout": {"tabs": ["timer", "home", "timer"], "homeWidgets": ["shelf", "shelf"]},
             "media": {"controls": ["next", "playPause", "next"]}, "timer": {"presetMinutes": [0, 1, 10, 700, 600]}}
            """)
        #expect(settings.layout.tabs == [.timer, .home])
        #expect(settings.layout.homeWidgets == [.shelf])
        #expect(settings.media.controls == [.next, .playPause])
        #expect(settings.timer.presetMinutes == [1, 10, 600])
    }

    @Test func onlyTabsMustNotBeEmpty() throws {
        let settings = try decode("""
            {"layout": {"tabs": [], "homeWidgets": []}, "media": {"controls": []}, "timer": {"presetMinutes": []}}
            """)
        #expect(settings.layout.tabs == [.home])
        #expect(settings.layout.homeWidgets.isEmpty)
        #expect(settings.media.controls.isEmpty)
        #expect(settings.timer.presetMinutes.isEmpty)
    }

    @Test func roundTripKeepsEveryChange() throws {
        var settings = AppSettings()
        settings.general.displays = .builtIn
        settings.general.toggleShortcut = Shortcut(keyCode: 49, modifiers: [.shift, .command])
        settings.appearance.accentHex = "#123456"
        settings.appearance.openWidth = 512.25
        settings.layout.tabs = [.mirror, .home]
        settings.media.controls = [.repeat, .shuffle]
        settings.timer.presetMinutes = [3]
        #expect(try SettingsCodec.decode(SettingsCodec.encode(settings)) == settings)
    }

    @Test func roundTripKeepsClearedShortcut() throws {
        var settings = AppSettings()
        settings.general.toggleShortcut = nil
        #expect(try SettingsCodec.decode(SettingsCodec.encode(settings)).general.toggleShortcut == nil)
    }
}
