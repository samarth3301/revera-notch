import Carbon.HIToolbox

final class HotKey {
    private static var onPress: (() -> Void)?
    private static var handlerInstalled = false
    private var reference: EventHotKeyRef?

    func register(_ shortcut: Shortcut?, action: @escaping () -> Void) {
        if let reference { UnregisterEventHotKey(reference) }
        reference = nil
        guard let shortcut else { return }
        Self.onPress = action
        Self.installHandler()
        let modifiers = shortcut.modifiers.reduce(0) { $0 | $1.carbonFlag }
        let id = EventHotKeyID(signature: OSType(0x4252_494D), id: 1)
        RegisterEventHotKey(UInt32(shortcut.keyCode), UInt32(modifiers), id, GetApplicationEventTarget(), 0, &reference)
    }

    private static func installHandler() {
        guard !handlerInstalled else { return }
        handlerInstalled = true
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            MainActor.assumeIsolated { HotKey.onPress?() }
            return noErr
        }, 1, &pressed, nil, nil)
    }
}
