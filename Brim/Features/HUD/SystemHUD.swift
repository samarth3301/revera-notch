import Foundation

/// Turns volume, brightness and audio device changes into HUD events.
final class SystemHUD {
    private let hud: HUDCenter
    private let settings: SettingsStore
    private let audio = AudioOutput()
    /// Without a notch on screen there is nowhere to show a level, so macOS keeps its own display.
    var canShowHUD: () -> Bool = { true }
    private lazy var keys = MediaKeyTap { [weak self] key, isFineStep in
        self?.handle(key, isFineStep: isFineStep) ?? false
    }

    init(hud: HUDCenter, settings: SettingsStore) {
        self.hud = hud
        self.settings = settings
    }

    func start() {
        audio.onVolumeChange = { [weak self] in self?.showVolume($0) }
        audio.onDeviceChange = { [weak self] name, isWireless in
            guard let self, settings.current.hud.audioDevices else { return }
            hud.show(HUDEvent(symbol: isWireless ? "headphones" : "hifispeaker.fill", message: name))
        }
        audio.start()
    }

    func applySettings() {
        settings.current.hud.replaceSystemHUD ? keys.start() : keys.stop()
    }

    private func handle(_ key: MediaKeyTap.Key, isFineStep: Bool) -> Bool {
        guard canShowHUD() else { return false }
        let isVolumeKey = key != .brightnessUp && key != .brightnessDown
        if isVolumeKey, !settings.current.hud.volume { return false }
        let step = isFineStep ? 1.0 / 64 : 1.0 / 16
        switch key {
        case .volumeUp: return audio.change(by: step)
        case .volumeDown: return audio.change(by: -step)
        case .mute: return audio.toggleMute()
        case .brightnessUp: return changeBrightness(by: step)
        case .brightnessDown: return changeBrightness(by: -step)
        }
    }

    private func changeBrightness(by step: Double) -> Bool {
        guard let level = DisplayBrightness.change(by: step) else { return false }
        hud.show(HUDEvent(symbol: level < 0.4 ? "sun.min.fill" : "sun.max.fill", level: level))
        return true
    }

    private func showVolume(_ volume: AudioOutput.Volume) {
        guard settings.current.hud.volume else { return }
        let level = volume.isMuted ? 0 : volume.level
        let symbol = switch level {
        case 0: "speaker.slash.fill"
        case ..<0.34: "speaker.wave.1.fill"
        case ..<0.67: "speaker.wave.2.fill"
        default: "speaker.wave.3.fill"
        }
        hud.show(HUDEvent(symbol: symbol, level: level))
    }
}
