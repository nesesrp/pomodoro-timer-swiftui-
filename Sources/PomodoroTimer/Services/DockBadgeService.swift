import Foundation
#if canImport(AppKit)
import AppKit

final class DockBadgeService {
    static let shared = DockBadgeService()

    private init() {}

    func update(minutesRemaining: Int?) {
        let tile = NSApplication.shared.dockTile
        tile.badgeLabel = minutesRemaining.map(String.init)
        tile.display()
    }
}
#endif
