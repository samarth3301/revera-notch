import Foundation

enum LiveActivity: Equatable {
    case idle
    case media
    case timer
    case hud(HUDEvent)
}
