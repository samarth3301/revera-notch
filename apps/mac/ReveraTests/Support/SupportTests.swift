import AppKit
import Carbon.HIToolbox
import SwiftUI
import Testing
@testable import Revera

struct URLCommandTests {
    private func command(_ string: String) throws -> URLCommand? {
        URLCommand(try #require(URL(string: string)))
    }

    @Test func parsesCommands() throws {
        #expect(try command("revera://open") == .open(nil))
        #expect(try command("revera://open/") == .open(nil))
        #expect(try command("revera://open/shelf") == .open(.shelf))
        #expect(try command("revera://close") == .close)
        #expect(try command("revera://toggle") == .toggle)
        #expect(try command("revera://settings") == .settings)
        #expect(try command("revera://timer/stop") == .stopTimer)
        #expect(try command("revera://timer/1") == .startTimer(minutes: 1))
        #expect(try command("revera://timer/600") == .startTimer(minutes: 600))
    }

    @Test(arguments: [
        "https://open", "revera:open", "revera://", "revera://quit", "revera://open/secrets", "revera://close/now",
        "revera://timer", "revera://timer/0", "revera://timer/-5", "revera://timer/601", "revera://timer/5.5",
        "revera://timer/99999999999999999999", "revera://timer/soon",
    ])
    func rejectsEverythingElse(string: String) throws {
        #expect(try command(string) == nil)
    }
}

struct ColorHexTests {
    @Test(arguments: ["#000000", "#FFFFFF", "#9AD1FF", "#010203"])
    func roundTrips(hex: String) throws {
        #expect(try #require(Color(hex: hex)).hex == hex)
    }

    @Test func acceptsLowercaseWithoutHash() {
        #expect(Color(hex: "9ad1ff")?.hex == "#9AD1FF")
    }

    @Test(arguments: ["", "#", "#FFF", "#FFFFFFFF", "#GGGGGG", "##12345", "+12345", "red"])
    func rejectsMalformedHex(hex: String) {
        #expect(Color(hex: hex) == nil)
    }
}

struct ShortcutTests {
    @Test func labelShowsModifiersAndKey() {
        let space = Shortcut(keyCode: UInt16(kVK_Space), modifiers: [.control, .option])
        let arrow = Shortcut(keyCode: UInt16(kVK_LeftArrow), modifiers: [.shift, .command])
        #expect(space.label == "⌃⌥Space")
        #expect(arrow.label == "⇧⌘←")
    }

    @Test func readsDocumentedJSON() throws {
        let json = Data(#"{"keyCode": 49, "modifiers": ["control", "command"]}"#.utf8)
        let shortcut = try JSONDecoder().decode(Shortcut.self, from: json)
        #expect(shortcut == Shortcut(keyCode: 49, modifiers: [.control, .command]))
        #expect(try JSONDecoder().decode(Shortcut.self, from: JSONEncoder().encode(shortcut)) == shortcut)
    }

    @Test func rejectsUnknownModifier() {
        let json = Data(#"{"keyCode": 49, "modifiers": ["hyper"]}"#.utf8)
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Shortcut.self, from: json) }
    }

    @Test func recordingNeedsMoreThanShift() throws {
        #expect(try Shortcut(event: keyPress([])) == nil)
        #expect(try Shortcut(event: keyPress(.shift)) == nil)
        #expect(try Shortcut(event: keyPress([.command, .shift]))
            == Shortcut(keyCode: UInt16(kVK_Space), modifiers: [.shift, .command]))
    }

    private func keyPress(_ flags: NSEvent.ModifierFlags) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
            characters: " ", charactersIgnoringModifiers: " ", isARepeat: false, keyCode: UInt16(kVK_Space)))
    }
}
