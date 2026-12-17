import AppKit
import Observation
import QuickLookThumbnailing

struct ShelfItem: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let bookmark: Data
    var thumbnail: NSImage?
}

/// Holds references to files, never copies, so removing an item never touches the file.
@Observable
final class ShelfStore {
    private(set) var items: [ShelfItem] = []
    /// Files that can't be reached right now, such as those on an ejected drive.
    @ObservationIgnored private var unreachable: [Data] = []
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let fileURL = AppFolder.url.appending(path: "shelf.json")

    init(settings: SettingsStore) {
        self.settings = settings
    }

    func start() {
        guard settings.current.shelf.keepItemsAfterQuit, let data = try? Data(contentsOf: fileURL),
              let bookmarks = try? JSONDecoder().decode([Data].self, from: data) else { return }
        for bookmark in bookmarks {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: bookmark, options: [.withoutUI, .withoutMounting], bookmarkDataIsStale: &isStale),
                FileManager.default.fileExists(atPath: url.path) {
                insert(ShelfItem(url: url.standardizedFileURL, bookmark: bookmark))
            } else {
                unreachable.append(bookmark)
            }
        }
    }

    func add(_ urls: [URL]) {
        let known = Set(items.map(\.url))
        let added = urls.filter { $0.isFileURL }.map(\.standardizedFileURL).uniqued()
            .filter { !known.contains($0) }
            .compactMap { url in (try? url.bookmarkData()).map { ShelfItem(url: url, bookmark: $0) } }
        guard !added.isEmpty else { return }
        added.forEach(insert)
        save()
    }

    private func insert(_ item: ShelfItem) {
        var item = item
        item.thumbnail = NSWorkspace.shared.icon(forFile: item.url.path)
        items.append(item)
        loadThumbnail(for: item)
    }

    func remove(_ item: ShelfItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clear() {
        items = []
        unreachable = []
        save()
    }

    func airDrop(_ urls: [URL]) {
        guard let service = NSSharingService(named: .sendViaAirDrop), service.canPerform(withItems: urls) else { return }
        NSApp.activate()
        service.perform(withItems: urls)
    }

    func save() {
        guard settings.current.shelf.keepItemsAfterQuit else {
            try? FileManager.default.removeItem(at: fileURL)
            return
        }
        try? JSONEncoder().encode(items.map(\.bookmark) + unreachable).write(to: fileURL, options: .atomic)
    }

    private func loadThumbnail(for item: ShelfItem) {
        Task {
            let request = QLThumbnailGenerator.Request(
                fileAt: item.url, size: CGSize(width: 64, height: 64), scale: 2, representationTypes: .thumbnail)
            guard let image = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: request).nsImage,
                  let index = items.firstIndex(where: { $0.id == item.id }) else { return }
            items[index].thumbnail = image
        }
    }
}
