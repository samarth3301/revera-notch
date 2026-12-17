import Foundation

final class FileWatcher {
    private let url: URL
    private let onChange: () -> Void
    private var source: DispatchSourceFileSystemObject?

    init(url: URL, onChange: @escaping () -> Void) {
        self.url = url
        self.onChange = onChange
        watch()
    }

    isolated deinit {
        source?.cancel()
    }

    private func watch() {
        source?.cancel()
        source = nil
        let descriptor = open(url.path, O_EVTONLY)
        guard descriptor >= 0 else { return retry() }

        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: [.write, .extend, .delete, .rename], queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.handleEvent() }
        }
        source.setCancelHandler { close(descriptor) }
        source.resume()
        self.source = source
    }

    private func handleEvent() {
        guard let events = source?.data else { return }
        // Editors and atomic writes replace the file, which leaves this descriptor on the old one.
        if !events.isDisjoint(with: [.delete, .rename]) {
            source?.cancel()
            source = nil
            retry(after: .milliseconds(100))
        } else {
            onChange()
        }
    }

    private func retry(after delay: Duration = .seconds(2)) {
        Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard let self, self.source == nil else { return }
            self.watch()
            if self.source != nil { self.onChange() }
        }
    }
}
