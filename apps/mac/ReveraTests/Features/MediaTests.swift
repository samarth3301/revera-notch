import AppKit
import Testing
@testable import Revera

struct NowPlayingTests {
    private let reportedAt = Date(timeIntervalSince1970: 1_000_000)

    private func item(duration: Double = 200, isPlaying: Bool = true, rate: Double = 1) -> NowPlaying {
        NowPlaying(
            title: "Song", artist: "Artist", album: "Album", duration: duration, isPlaying: isPlaying,
            reportedElapsed: 50, reportedAt: reportedAt, rate: rate)
    }

    @Test func elapsedMovesOnlyWhilePlaying() {
        let later = reportedAt + 10
        #expect(item().elapsed(at: later) == 60)
        #expect(item(rate: 2).elapsed(at: later) == 70)
        #expect(item(isPlaying: false).elapsed(at: later) == 50)
    }

    @Test func elapsedStaysWithinTrack() {
        #expect(item().elapsed(at: reportedAt + 1000) == 200)
        #expect(item().elapsed(at: reportedAt - 1000) == 0)
        #expect(item(duration: 0).elapsed(at: reportedAt + 1000) == 1050)
    }

    @Test func progressIsFractionOfDuration() {
        #expect(item().progress(at: reportedAt) == 0.25)
        #expect(item().progress(at: reportedAt + 1000) == 1)
        #expect(item(duration: 0).progress(at: reportedAt) == 0)
    }

    @Test func secondsUntilEndFollowRate() {
        #expect(item().secondsUntilEnd(at: reportedAt + 10) == 140)
        #expect(item(rate: 2).secondsUntilEnd(at: reportedAt) == 75)
    }

    @Test func secondsUntilEndAreNilWhenNotMoving() {
        #expect(item(isPlaying: false).secondsUntilEnd(at: reportedAt) == nil)
        #expect(item(duration: 0).secondsUntilEnd(at: reportedAt) == nil)
        #expect(item().secondsUntilEnd(at: reportedAt + 1000) == nil)
    }

    @Test func messageDecodesCompleteLine() throws {
        let message = try decode("""
            {"title": "Song", "artist": "Artist", "album": "Album", "duration": 200, "elapsed": 50.5, "rate": 1.5,
             "timestamp": 1000000, "isPlaying": true, "bundleID": "com.example.player", "artwork": ""}
            """)
        #expect(message.artwork == "")
        #expect(message.item() == NowPlaying(
            title: "Song", artist: "Artist", album: "Album", duration: 200, isPlaying: true,
            bundleID: "com.example.player", reportedElapsed: 50.5, reportedAt: reportedAt, rate: 1.5))
    }

    @Test func messageFillsMissingFields() throws {
        let message = try decode(#"{"title": "Song", "isPlaying": false, "rate": 0}"#)
        #expect(message.artwork == nil)
        #expect(message.item(now: reportedAt) == NowPlaying(
            title: "Song", artist: "", album: "", duration: 0, isPlaying: false,
            reportedElapsed: 0, reportedAt: reportedAt, rate: 1))
    }

    @Test(arguments: [#"{"isPlaying": true}"#, #"{"title": "", "isPlaying": true}"#])
    func messageWithoutTitleHasNoItem(json: String) throws {
        #expect(try decode(json).item() == nil)
    }

    @Test func messageRequiresPlaybackState() {
        #expect(throws: DecodingError.self) { try decode(#"{"title": "Song"}"#) }
    }

    private func decode(_ json: String) throws -> NowPlayingMessage {
        try JSONDecoder().decode(NowPlayingMessage.self, from: Data(json.utf8))
    }
}

struct ArtworkPaletteTests {
    private func dominantColor(filling color: NSColor) throws -> NSColor {
        let image = NSImage(size: NSSize(width: 32, height: 32), flipped: false) { bounds in
            color.setFill()
            bounds.fill()
            return true
        }
        return try #require(ArtworkPalette.dominantColor(of: image)?.usingColorSpace(.sRGB))
    }

    @Test func solidRedStaysRedAndReadable() throws {
        let color = try dominantColor(filling: NSColor(srgbRed: 0.6, green: 0, blue: 0, alpha: 1))
        #expect(color.redComponent > 0.8)
        #expect(color.redComponent > color.greenComponent + 0.4)
        #expect(color.redComponent > color.blueComponent + 0.4)
    }

    @Test(arguments: [NSColor.black, NSColor.clear])
    func colorlessArtworkFallsBackToLightGray(fill: NSColor) throws {
        let color = try dominantColor(filling: fill)
        #expect(color.saturationComponent < 0.02)
        #expect(color.brightnessComponent > 0.8)
        #expect(color.alphaComponent == 1)
    }
}


struct DecodedArtworkTests {
    private func encodedJPEG(side: Int) throws -> String {
        let context = try #require(CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.setFillColor(red: 0.1, green: 0.3, blue: 0.9, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        let image = try #require(context.makeImage())
        let jpeg = try #require(NSBitmapImageRep(cgImage: image).representation(using: .jpeg, properties: [:]))
        return jpeg.base64EncodedString()
    }

    @Test func largeArtworkIsScaledDown() async throws {
        let artwork = await DecodedArtwork.decode(base64: try encodedJPEG(side: 3000))
        let image = try #require(artwork.image)
        #expect(image.width == DecodedArtwork.maxPixelSize)
        #expect(image.height == DecodedArtwork.maxPixelSize)
        let tint = try #require(artwork.tint?.usingColorSpace(.sRGB))
        #expect(tint.blueComponent > tint.redComponent + 0.3)
    }

    @Test func smallArtworkKeepsItsSize() async throws {
        let artwork = await DecodedArtwork.decode(base64: try encodedJPEG(side: 300))
        #expect(artwork.image?.width == 300)
    }

    @Test(arguments: ["", "not an image"])
    func unreadableArtworkHasNoImageOrTint(encoded: String) async {
        let artwork = await DecodedArtwork.decode(base64: encoded)
        #expect(artwork.image == nil)
        #expect(artwork.tint == nil)
    }
}
