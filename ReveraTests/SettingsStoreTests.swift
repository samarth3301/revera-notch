import Foundation
import Testing
@testable import Revera

final class SettingsStoreTests {
    private let folder: URL
    private let fileURL: URL
    private var backupURL: URL { folder.appending(path: "settings.invalid.json") }

    init() throws {
        folder = FileManager.default.temporaryDirectory.appending(path: "ReveraTests-\(UUID().uuidString)")
        fileURL = folder.appending(path: "settings.json")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    private func savedSettings() throws -> AppSettings {
        try SettingsCodec.decode(Data(contentsOf: fileURL))
    }

    private func settings(openWidth: Double) -> AppSettings {
        var settings = AppSettings()
        settings.appearance.openWidth = openWidth
        return settings
    }

    private func eventually(_ condition: () -> Bool) async throws -> Bool {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try await Task.sleep(for: .milliseconds(20))
        }
        return true
    }

    @Test func createsFileWithDefaults() throws {
        let store = SettingsStore(fileURL: fileURL)
        #expect(store.loadError == nil)
        #expect(try savedSettings() == AppSettings())
    }

    @Test func loadsExistingFile() throws {
        try Data(#"{"timer": {"sound": "Ping"}}"#.utf8).write(to: fileURL)
        #expect(SettingsStore(fileURL: fileURL).current.timer.sound == "Ping")
    }

    @Test func savesChangesAfterShortDelay() async throws {
        let store = SettingsStore(fileURL: fileURL)
        store.current.appearance.openWidth = 640
        store.current.appearance.openWidth = 650
        #expect(try await eventually { (try? savedSettings())?.appearance.openWidth == 650 })
    }

    @Test func saveNowWritesPendingChange() throws {
        let store = SettingsStore(fileURL: fileURL)
        store.current.appearance.openWidth = 650
        store.saveNow()
        #expect(try savedSettings().appearance.openWidth == 650)
    }

    @Test(arguments: [Data.WritingOptions.atomic, []])
    func reloadsExternalEdits(options: Data.WritingOptions) async throws {
        let store = SettingsStore(fileURL: fileURL)
        var changes = 0
        store.onChange = { changes += 1 }
        for width in [700.0, 710.0] {
            try SettingsCodec.encode(settings(openWidth: width)).write(to: fileURL, options: options)
            #expect(try await eventually { store.current.appearance.openWidth == width })
        }
        #expect(changes == 2)
        #expect(store.loadError == nil)
    }

    @Test func brokenEditKeepsCurrentSettingsUntilFixed() async throws {
        let store = SettingsStore(fileURL: fileURL)
        store.current.appearance.openWidth = 650
        store.saveNow()
        try Data("{ broken".utf8).write(to: fileURL, options: .atomic)
        #expect(try await eventually { store.loadError != nil })
        #expect(store.current.appearance.openWidth == 650)

        try SettingsCodec.encode(settings(openWidth: 700)).write(to: fileURL, options: .atomic)
        #expect(try await eventually { store.loadError == nil })
        #expect(store.current.appearance.openWidth == 700)
    }

    @Test func savingOverUnreadableFileKeepsBackup() throws {
        let broken = Data("{ broken".utf8)
        try broken.write(to: fileURL)
        let store = SettingsStore(fileURL: fileURL)
        #expect(store.loadError != nil)
        #expect(store.current == AppSettings())
        #expect(try Data(contentsOf: fileURL) == broken)

        store.current.appearance.openWidth = 650
        store.saveNow()
        #expect(store.loadError == nil)
        #expect(try Data(contentsOf: backupURL) == broken)
        #expect(try savedSettings().appearance.openWidth == 650)
    }

    @Test func resetReplacesUnreadableFile() throws {
        let broken = Data("{ broken".utf8)
        try broken.write(to: fileURL)
        let store = SettingsStore(fileURL: fileURL)
        store.resetToDefaults()
        store.saveNow()
        #expect(store.loadError == nil)
        #expect(try Data(contentsOf: fileURL) != broken)
        #expect((try? Data(contentsOf: backupURL)) == broken)
    }
}
