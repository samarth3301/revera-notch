import Foundation

enum SettingsCodec {
    static func encode(_ settings: AppSettings) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(settings)
    }

    /// Missing keys fall back to defaults, so partial files and files from older versions still load.
    static func decode(_ data: Data) throws -> AppSettings {
        let defaults = try JSONSerialization.jsonObject(with: encode(AppSettings()))
        let overrides = try JSONSerialization.jsonObject(with: data)
        let merged = try JSONSerialization.data(withJSONObject: merge(defaults, with: overrides))
        return try JSONDecoder().decode(AppSettings.self, from: merged).clamped()
    }

    private static func merge(_ base: Any, with override: Any) -> Any {
        guard let base = base as? [String: Any], let override = override as? [String: Any] else { return override }
        return base.merging(override) { merge($0, with: $1) }
    }
}

extension AppSettings {
    enum Limits {
        static let openDelay = 0.0...2.0
        static let closeDelay = 0.0...3.0
        static let edgeThickness = 1.0...5.0
        static let openWidth = 480.0...900.0
        static let openHeight = 170.0...320.0
        static let openCornerRadius = 8.0...48.0
        static let closedCornerRadius = 4.0...18.0
        static let simulatedNotchWidth = 120.0...300.0
        static let hideWhenPausedAfter = 0.0...600.0
        static let hudDuration = 0.5...6.0
        static let lowBatteryLevel = 5...50
        static let daysAhead = 1...14
        static let timerMinutes = 1...600
    }

    func clamped() -> AppSettings {
        var copy = self
        copy.general.openDelay.clamp(to: Limits.openDelay)
        copy.general.closeDelay.clamp(to: Limits.closeDelay)
        copy.appearance.edgeThickness.clamp(to: Limits.edgeThickness)
        copy.appearance.openWidth.clamp(to: Limits.openWidth)
        copy.appearance.openHeight.clamp(to: Limits.openHeight)
        copy.appearance.openCornerRadius.clamp(to: Limits.openCornerRadius)
        copy.appearance.closedCornerRadius.clamp(to: Limits.closedCornerRadius)
        copy.appearance.simulatedNotchWidth.clamp(to: Limits.simulatedNotchWidth)
        copy.media.hideWhenPausedAfter.clamp(to: Limits.hideWhenPausedAfter)
        copy.hud.duration.clamp(to: Limits.hudDuration)
        copy.hud.lowBatteryLevel.clamp(to: Limits.lowBatteryLevel)
        copy.calendar.daysAhead.clamp(to: Limits.daysAhead)
        copy.timer.presetMinutes = timer.presetMinutes.map { $0.clamped(to: Limits.timerMinutes) }.uniqued()
        copy.layout.tabs = layout.tabs.uniqued()
        copy.layout.homeWidgets = layout.homeWidgets.uniqued()
        copy.media.controls = media.controls.uniqued()
        if copy.layout.tabs.isEmpty { copy.layout.tabs = [.home] }
        return copy
    }
}

/// Writes `null` instead of leaving the key out, so a removed value isn't mistaken for a missing one.
@propertyWrapper
struct ExplicitNull<Value: Codable & Equatable>: Codable, Equatable {
    var wrappedValue: Value?

    init(wrappedValue: Value?) {
        self.wrappedValue = wrappedValue
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        wrappedValue = container.decodeNil() ? nil : try container.decode(Value.self)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let wrappedValue { try container.encode(wrappedValue) } else { try container.encodeNil() }
    }
}
