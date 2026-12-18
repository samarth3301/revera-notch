import AppKit
import Observation

@Observable
final class NowPlayingService {
    private(set) var item: NowPlaying?
    private(set) var artwork: NSImage?
    private(set) var artworkTint: NSColor?
    private(set) var isIdle = true

    @ObservationIgnored var onTrackChange: (() -> Void)?
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private var process: Process?
    @ObservationIgnored private var input: FileHandle?
    @ObservationIgnored private var listener: Task<Void, Never>?
    @ObservationIgnored private var idleCountdown: Task<Void, Never>?

    init(settings: SettingsStore) {
        self.settings = settings
    }

    func start() {
        guard listener == nil else { return }
        listener = Task { [weak self] in
            var retryDelay = 3.0
            while !Task.isCancelled {
                let launchedAt = Date.now
                await self?.runHelper()
                let ranWell = Date.now.timeIntervalSince(launchedAt) > 30
                retryDelay = ranWell ? 3 : min(retryDelay * 2, 300)
                try? await Task.sleep(for: .seconds(retryDelay))
            }
        }
    }

    func stop() {
        listener?.cancel()
        listener = nil
        try? input?.close()
        input = nil
        process?.terminate()
        process = nil
        clear()
    }

    private func runHelper() async {
        guard let script = Bundle.main.path(forResource: "now-playing", ofType: "pl"),
              let library = Bundle.main.path(forResource: "libNowPlayingHelper", ofType: "dylib")
        else { return }

        let commands = Pipe()
        let output = Pipe()
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/perl")
        process.arguments = [script, library]
        process.standardInput = commands
        process.standardOutput = output
        // A write after the helper dies must fail with an error instead of killing Revera with SIGPIPE.
        _ = fcntl(commands.fileHandleForWriting.fileDescriptor, F_SETNOSIGPIPE, 1)

        do {
            try process.run()
        } catch {
            return
        }
        self.process = process
        input = commands.fileHandleForWriting

        let decoder = JSONDecoder()
        do {
            for try await line in output.fileHandleForReading.bytes.lines {
                guard let message = try? decoder.decode(NowPlayingMessage.self, from: Data(line.utf8)) else { continue }
                var artwork: DecodedArtwork?
                if let encoded = message.artwork {
                    artwork = await DecodedArtwork.decode(base64: encoded)
                }
                guard self.process === process else { break }
                receive(message, artwork: artwork)
            }
        } catch {}
        if self.process === process { clear() }
    }

    private func receive(_ message: NowPlayingMessage, artwork decoded: DecodedArtwork?) {
        let previous = item
        item = message.item()
        if let decoded {
            artwork = decoded.image.map { NSImage(cgImage: $0, size: .zero) }
            artworkTint = decoded.tint
        }
        updateIdle()
        if let item, item.isPlaying, let previous, !item.isSameTrack(as: previous) { onTrackChange?() }
    }

    private func clear() {
        item = nil
        artwork = nil
        artworkTint = nil
        updateIdle()
    }

    private func updateIdle() {
        idleCountdown?.cancel()
        guard let item else { return isIdle = true }
        guard !item.isPlaying else { return isIdle = false }
        let delay = settings.current.media.hideWhenPausedAfter
        guard delay > 0 else { return isIdle = true }
        idleCountdown = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            if !Task.isCancelled { self?.isIdle = true }
        }
    }

    func perform(_ control: MediaControl) {
        switch control {
        case .playPause: send(command: 2)
        case .next: send(command: 4)
        case .previous: send(command: 5)
        case .shuffle: send(command: 6)
        case .repeat: send(command: 7)
        case .back15: skip(by: -15)
        case .forward15: skip(by: 15)
        }
    }

    func seek(toProgress progress: Double) {
        guard let item, item.duration > 0 else { return }
        seek(to: progress.clamped(to: 0...1) * item.duration)
    }

    private func skip(by seconds: TimeInterval) {
        guard let item else { return }
        seek(to: max(0, item.elapsed(at: .now) + seconds))
    }

    private func seek(to position: TimeInterval) {
        item?.reportedElapsed = position
        item?.reportedAt = .now
        write("seek \(position)")
    }

    private func send(command: Int) {
        write("command \(command)")
    }

    private func write(_ line: String) {
        try? input?.write(contentsOf: Data((line + "\n").utf8))
    }

    func openSourceApp() {
        guard let bundleID = item?.bundleID,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
    }
}
