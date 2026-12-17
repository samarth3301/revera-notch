import AppKit
import Carbon.HIToolbox

struct Shortcut: Codable, Equatable {
    var keyCode: UInt16
    var modifiers: [Modifier]

    enum Modifier: String, Codable, CaseIterable {
        case control, option, shift, command

        var symbol: String {
            switch self {
            case .control: "⌃"
            case .option: "⌥"
            case .shift: "⇧"
            case .command: "⌘"
            }
        }

        var flag: NSEvent.ModifierFlags {
            switch self {
            case .control: .control
            case .option: .option
            case .shift: .shift
            case .command: .command
            }
        }

        var carbonFlag: Int {
            switch self {
            case .control: controlKey
            case .option: optionKey
            case .shift: shiftKey
            case .command: cmdKey
            }
        }
    }

    init(keyCode: UInt16, modifiers: [Modifier]) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    /// A shortcut needs control, option or command, otherwise it would swallow normal typing.
    init?(event: NSEvent) {
        let modifiers = Modifier.allCases.filter { event.modifierFlags.contains($0.flag) }
        guard modifiers.contains(where: { $0 != .shift }) else { return nil }
        self.init(keyCode: event.keyCode, modifiers: modifiers)
    }

    var label: String {
        modifiers.map(\.symbol).joined() + keyName
    }

    private var keyName: String {
        switch Int(keyCode) {
        case kVK_Space: return "Space"
        case kVK_Return: return "↩"
        case kVK_Tab: return "⇥"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        default: break
        }
        guard let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return "Key \(keyCode)" }
        let layout = Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
        var deadKeys: UInt32 = 0
        var length = 0
        var characters = [UniChar](repeating: 0, count: 4)
        let status = layout.withUnsafeBytes { bytes in
            UCKeyTranslate(
                bytes.bindMemory(to: UCKeyboardLayout.self).baseAddress, keyCode, UInt16(kUCKeyActionDisplay), 0,
                UInt32(LMGetKbdType()), OptionBits(kUCKeyTranslateNoDeadKeysBit), &deadKeys,
                characters.count, &length, &characters)
        }
        guard status == noErr, length > 0 else { return "Key \(keyCode)" }
        return String(utf16CodeUnits: characters, count: length).uppercased()
    }
}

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
