import CoreAudio
import AudioToolbox

/// Reads, changes and observes the default output device.
final class AudioOutput {
    struct Volume: Equatable {
        var level: Double
        var isMuted: Bool
    }

    var onVolumeChange: ((Volume) -> Void)?
    var onDeviceChange: ((_ name: String, _ isWireless: Bool) -> Void)?

    private var device = AudioObjectID(kAudioObjectUnknown)
    private var lastVolume: Volume?
    private lazy var deviceListener: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
        MainActor.assumeIsolated { self?.defaultDeviceChanged() }
    }
    private lazy var volumeListener: AudioObjectPropertyListenerBlock = { [weak self] _, _ in
        MainActor.assumeIsolated { self?.volumeChanged() }
    }

    private static var defaultDevice = address(kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal)
    private static var level = address(kAudioHardwareServiceDeviceProperty_VirtualMainVolume)
    private static var mute = address(kAudioDevicePropertyMute)
    private static var name = address(kAudioObjectPropertyName, kAudioObjectPropertyScopeGlobal)
    private static var transport = address(kAudioDevicePropertyTransportType, kAudioObjectPropertyScopeGlobal)

    func start() {
        AudioObjectAddPropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject), &Self.defaultDevice, .main, deviceListener)
        attachToDefaultDevice()
    }

    var volume: Volume? {
        guard let level = read(&Self.level, default: Float32(0)) else { return nil }
        let muted = read(&Self.mute, default: UInt32(0)) ?? 0
        return Volume(level: Double(level), isMuted: muted != 0)
    }

    /// False when the device has no software volume, such as most HDMI displays.
    func change(by step: Double) -> Bool {
        guard let volume, write(&Self.level, Float32((volume.level + step).clamped(to: 0...1))) else { return false }
        if volume.isMuted { _ = write(&Self.mute, UInt32(0)) }
        announce()
        return true
    }

    func toggleMute() -> Bool {
        guard let volume, write(&Self.mute, UInt32(volume.isMuted ? 0 : 1)) else { return false }
        announce()
        return true
    }

    private func attachToDefaultDevice() {
        for var address in [Self.level, Self.mute] where device != kAudioObjectUnknown {
            AudioObjectRemovePropertyListenerBlock(device, &address, .main, volumeListener)
        }
        let system = AudioObjectID(kAudioObjectSystemObject)
        device = read(&Self.defaultDevice, from: system, default: AudioObjectID(0)) ?? AudioObjectID(kAudioObjectUnknown)
        guard device != kAudioObjectUnknown else { return }
        for var address in [Self.level, Self.mute] {
            AudioObjectAddPropertyListenerBlock(device, &address, .main, volumeListener)
        }
        lastVolume = volume
    }

    private func defaultDeviceChanged() {
        let previous = device
        attachToDefaultDevice()
        guard device != previous, let name = read(&Self.name, default: "" as CFString) else { return }
        let transport = read(&Self.transport, default: UInt32(0))
        let isWireless = transport == kAudioDeviceTransportTypeBluetooth || transport == kAudioDeviceTransportTypeBluetoothLE
        onDeviceChange?(name as String, isWireless)
    }

    private func volumeChanged() {
        guard volume != lastVolume else { return }
        announce()
    }

    private func announce() {
        guard let volume else { return }
        lastVolume = volume
        onVolumeChange?(volume)
    }

    private static func address(
        _ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioDevicePropertyScopeOutput
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private func read<Value>(
        _ address: inout AudioObjectPropertyAddress, from object: AudioObjectID? = nil, default value: Value
    ) -> Value? {
        var value = value
        var size = UInt32(MemoryLayout<Value>.size)
        let status = withUnsafeMutablePointer(to: &value) {
            AudioObjectGetPropertyData(object ?? device, &address, 0, nil, &size, $0)
        }
        return status == noErr ? value : nil
    }

    private func write<Value>(_ address: inout AudioObjectPropertyAddress, _ value: Value) -> Bool {
        var settable = DarwinBoolean(false)
        guard AudioObjectIsPropertySettable(device, &address, &settable) == noErr, settable.boolValue else { return false }
        var value = value
        return withUnsafePointer(to: &value) {
            AudioObjectSetPropertyData(device, &address, 0, nil, UInt32(MemoryLayout<Value>.size), $0) == noErr
        }
    }
}
