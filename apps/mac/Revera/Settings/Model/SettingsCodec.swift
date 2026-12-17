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
