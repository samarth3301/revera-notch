import CoreGraphics
import Foundation

/// Built-in display brightness. macOS has no public API for it, so this calls DisplayServices directly.
enum DisplayBrightness {
    private typealias Get = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias Set = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private static let framework = dlopen(
        "/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW)
    private static let get = dlsym(framework, "DisplayServicesGetBrightness").map { unsafeBitCast($0, to: Get.self) }
    private static let set = dlsym(framework, "DisplayServicesSetBrightness").map { unsafeBitCast($0, to: Set.self) }

    /// Returns the new level, or nil when there is no display Revera can control.
    static func change(by step: Double) -> Double? {
        guard let display = builtInDisplay, let get, let set else { return nil }
        var level: Float = 0
        guard get(display, &level) == 0 else { return nil }
        let target = (Double(level) + step).clamped(to: 0...1)
        return set(display, Float(target)) == 0 ? target : nil
    }

    private static var builtInDisplay: CGDirectDisplayID? {
        var displays = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(16, &displays, &count) == .success else { return nil }
        return displays.prefix(Int(count)).first { CGDisplayIsBuiltin($0) != 0 }
    }
}
