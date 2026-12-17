import Foundation

enum AppFolder {
    static let isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    /// Tests run inside the app, so they get a folder of their own.
    static let url: URL = {
        let parent = isRunningTests ? URL.temporaryDirectory : URL.applicationSupportDirectory
        let folder = parent.appending(path: "Revera", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }()
}
