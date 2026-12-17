import AppKit

nonisolated enum ArtworkPalette {
    private static let gridSize = 24
    private static let hueBuckets = 12

    /// The most common vivid hue, brightened enough to read on black.
    static func dominantColor(of image: NSImage) -> NSColor? {
        guard let pixels = samples(of: image) else { return nil }

        var weights = [CGFloat](repeating: 0, count: hueBuckets)
        var colors = [(red: CGFloat, green: CGFloat, blue: CGFloat)](repeating: (0, 0, 0), count: hueBuckets)
        for pixel in pixels {
            let weight = pixel.saturationComponent * pixel.brightnessComponent
            guard weight > 0.08 else { continue }
            let bucket = min(Int(pixel.hueComponent * CGFloat(hueBuckets)), hueBuckets - 1)
            weights[bucket] += weight
            colors[bucket].red += pixel.redComponent * weight
            colors[bucket].green += pixel.greenComponent * weight
            colors[bucket].blue += pixel.blueComponent * weight
        }

        guard let best = weights.indices.max(by: { weights[$0] < weights[$1] }),
              weights[best] > CGFloat(pixels.count) * 0.01 else { return NSColor(white: 0.9, alpha: 1) }
        let total = weights[best]
        let color = NSColor(
            srgbRed: colors[best].red / total, green: colors[best].green / total, blue: colors[best].blue / total, alpha: 1)
        return NSColor(
            hue: color.hueComponent, saturation: min(color.saturationComponent, 0.7),
            brightness: max(color.brightnessComponent, 0.88), alpha: 1)
    }

    private static func samples(of image: NSImage) -> [NSColor]? {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: gridSize, pixelsHigh: gridSize, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
            let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        image.draw(in: NSRect(x: 0, y: 0, width: gridSize, height: gridSize))
        NSGraphicsContext.restoreGraphicsState()
        return (0..<gridSize * gridSize).compactMap {
            bitmap.colorAt(x: $0 % gridSize, y: $0 / gridSize)?.usingColorSpace(.sRGB)
        }
    }
}
