import Foundation
#if canImport(AppKit)
import AppKit

final class SoundPlayer {
    static let shared = SoundPlayer()

    private init() {}

    func play(_ sound: SoundOption) {
        guard let name = sound.systemSoundName else { return }
        NSSound(named: name)?.play()
    }
}
#endif
