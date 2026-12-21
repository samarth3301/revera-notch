import AppKit

/// Parks a window in its own private Space and welds it there, so a three-finger
/// Space swipe, Mission Control and App Exposé leave it fixed under the physical
/// notch instead of riding the transition. `.canJoinAllSpaces` only re-joins the
/// destination Space once a gesture ends, so on its own the panel slides for the
/// whole swipe; no public API prevents that.
/// ponytail: private SkyLight symbols, resolved at runtime and a no-op if they
/// ever vanish. Delete this if Apple ships a public way to pin to a Space.
final class NotchSpace {
    private typealias Connection = @convention(c) () -> Int32
    private typealias Create = @convention(c) (Int32, Int32, Int32) -> Int32
    private typealias Destroy = @convention(c) (Int32, Int32) -> Int32
    private typealias SetLevel = @convention(c) (Int32, Int32, Int32) -> Int32
    private typealias Spaces = @convention(c) (Int32, CFArray) -> Int32
    private typealias Claim = @convention(c) (Int32, Int32, CFArray, Int32) -> Int32

    /// Add to the private Space, remove from current | others | user: every Space the server animates.
    private let managedSpaces: Int32 = 7

    private let connection: Int32
    private let space: Int32
    private let setLevel: SetLevel?
    private let show: Spaces?
    private let hide: Spaces?
    private let destroy: Destroy?
    private let claim: Claim?
    private var windows: CFArray = [] as CFArray

    init?() {
        guard let sky = NotchSpace.skyLight,
              let mainConnection = NotchSpace.symbol(sky, "SLSMainConnectionID", Connection.self),
              let create = NotchSpace.symbol(sky, "SLSSpaceCreate", Create.self) else { return nil }
        connection = mainConnection()
        space = create(connection, 1, 0)
        guard space != 0 else { return nil }
        setLevel = NotchSpace.symbol(sky, "SLSSpaceSetAbsoluteLevel", SetLevel.self)
        show = NotchSpace.symbol(sky, "SLSShowSpaces", Spaces.self)
        hide = NotchSpace.symbol(sky, "SLSHideSpaces", Spaces.self)
        destroy = NotchSpace.symbol(sky, "SLSSpaceDestroy", Destroy.self)
        claim = NotchSpace.symbol(sky, "SLSSpaceAddWindowsAndRemoveFromSpaces", Claim.self)
        _ = setLevel?(connection, space, .max)
        _ = show?(connection, [NSNumber(value: space)] as CFArray)
    }

    deinit {
        _ = hide?(connection, [NSNumber(value: space)] as CFArray)
        _ = destroy?(connection, space)
    }

    func take(_ window: NSWindow) {
        guard window.windowNumber > 0 else { return }
        windows = [window.windowNumber] as CFArray
        stick()
    }

    /// Re-weld after every order-front and Space change; both re-add the window to the active desktop.
    func stick() {
        _ = claim?(connection, space, windows, managedSpaces)
    }

    private static let skyLight = CFBundleCreate(
        nil, URL(fileURLWithPath: "/System/Library/PrivateFrameworks/SkyLight.framework") as CFURL)

    private static func symbol<T>(_ bundle: CFBundle, _ name: String, _ type: T.Type) -> T? {
        guard let pointer = CFBundleGetFunctionPointerForName(bundle, name as CFString) else { return nil }
        return unsafeBitCast(pointer, to: type)
    }
}
