import Foundation

struct HUDEvent: Equatable {
    enum Tone { case normal, positive, critical }

    /// Shows the album artwork when nil.
    var symbol: String?
    var level: Double?
    var message: String?
    var tone = Tone.normal
}
