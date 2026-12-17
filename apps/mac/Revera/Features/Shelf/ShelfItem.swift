import AppKit

struct ShelfItem: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let bookmark: Data
    var thumbnail: NSImage?
}
