import AppKit

/// Catches the volume and brightness keys before macOS does. Needs Accessibility permission.
final class MediaKeyTap {
    enum Key: Int {
        case volumeUp = 0, volumeDown = 1, brightnessUp = 2, brightnessDown = 3, mute = 7
    }

    /// Return true when handled, which hides the system's own HUD.
    private let onPress: (Key, _ isFineStep: Bool) -> Bool
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var handledKeys = Set<Key>()

    init(onPress: @escaping (Key, _ isFineStep: Bool) -> Bool) {
        self.onPress = onPress
    }

    static var isPermitted: Bool { AXIsProcessTrusted() }

    static func requestPermission() {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    func start() {
        guard Self.isPermitted else { return stop() }
        guard tap == nil else { return }
        let systemDefined = NSEvent.EventType.systemDefined.rawValue
        tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: CGEventMask(1 << systemDefined),
            callback: { _, type, event, context in
                let pass = Unmanaged.passUnretained(event)
                guard let context else { return pass }
                let keyTap = Unmanaged<MediaKeyTap>.fromOpaque(context).takeUnretainedValue()
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    MainActor.assumeIsolated { keyTap.enable() }
                    return pass
                }
                guard let nsEvent = NSEvent(cgEvent: event), nsEvent.type == .systemDefined,
                      nsEvent.subtype.rawValue == 8 else { return pass }
                let data = nsEvent.data1
                let modifiers = nsEvent.modifierFlags
                let isHandled = MainActor.assumeIsolated { keyTap.handle(data: data, modifiers: modifiers) }
                return isHandled ? nil : pass
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque())
        guard let tap else { return }
        source = CFMachPortCreateRunLoopSource(nil, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        enable()
    }

    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        source = nil
        tap = nil
    }

    private func enable() {
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
    }

    private func handle(data: Int, modifiers: NSEvent.ModifierFlags) -> Bool {
        guard let key = Key(rawValue: (data & 0xFFFF_0000) >> 16) else { return false }
        let isDown = (data & 0xFF00) >> 8 == 0x0A
        guard isDown else { return handledKeys.remove(key) != nil }

        let held = modifiers.intersection([.shift, .option, .control, .command])
        // Option alone opens System Settings, so leave it to macOS.
        guard held.isEmpty || held == [.shift, .option] else { return false }
        guard onPress(key, !held.isEmpty) else { return false }
        handledKeys.insert(key)
        return true
    }
}
