import AppKit
import ImageIO

/// Artwork from the helper, scaled down and measured away from the main actor.
nonisolated struct DecodedArtwork: Sendable {
    static let maxPixelSize = 1024

    let image: CGImage?
    let tint: NSColor?

    static func decode(base64 encoded: String) async -> DecodedArtwork {
        await Task.detached(priority: .userInitiated) { DecodedArtwork(base64: encoded) }.value
    }

    init(base64 encoded: String) {
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxPixelSize,
        ] as CFDictionary
        image = Data(base64Encoded: encoded)
            .flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }
            .flatMap { CGImageSourceCreateThumbnailAtIndex($0, 0, options) }
        tint = image.flatMap { ArtworkPalette.dominantColor(of: NSImage(cgImage: $0, size: .zero)) }
    }
}
