import Foundation
import Observation

@Observable
final class SettingsStore {
    var current: AppSettings {
        didSet {
            guard current != oldValue else { return }
            if !isReloading { scheduleSave() }
            onChange?()
        }
    }

    private(set) var loadError: String?

    let fileURL: URL
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private var isReloading = false
    @ObservationIgnored private var pendingSave: Task<Void, Never>?
    @ObservationIgnored private var watcher: FileWatcher?

    init(fileURL: URL = AppFolder.url.appending(path: "settings.json")) {
        self.fileURL = fileURL
        current = AppSettings()
        if FileManager.default.fileExists(atPath: fileURL.path) {
            reload()
        } else {
            save()
        }
        watcher = FileWatcher(url: fileURL) { [weak self] in self?.reload() }
    }

    func resetToDefaults() {
        current = AppSettings()
        // Already on defaults when the file is unreadable, so nothing changed to trigger a save.
        if loadError != nil { save() }
    }

    private func reload() {
        guard pendingSave == nil, let data = try? Data(contentsOf: fileURL) else { return }
        do {
            let loaded = try SettingsCodec.decode(data)
            loadError = nil
            isReloading = true
            if loaded != current { current = loaded }
            isReloading = false
        } catch {
            loadError = "settings.json could not be read: \(error.localizedDescription)"
        }
    }

    private func scheduleSave() {
        pendingSave?.cancel()
        pendingSave = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            self?.save()
            self?.pendingSave = nil
        }
    }

    func saveNow() {
        guard pendingSave != nil else { return }
        pendingSave?.cancel()
        pendingSave = nil
        save()
    }

    private func save() {
        do {
            if loadError != nil { try keepUnreadableFile() }
            try SettingsCodec.encode(current).write(to: fileURL.resolvingSymlinksInPath(), options: .atomic)
            loadError = nil
        } catch {
            loadError = "settings.json could not be saved: \(error.localizedDescription)"
        }
    }

    private func keepUnreadableFile() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        let backup = fileURL.deletingPathExtension().appendingPathExtension("invalid.json")
        try? FileManager.default.removeItem(at: backup)
        try FileManager.default.moveItem(at: fileURL, to: backup)
    }
}
