import Foundation

enum SoundOption: String, Codable, CaseIterable, Identifiable {
    case none
    case glass = "Glass"
    case ping = "Ping"
    case pop = "Pop"
    case purr = "Purr"
    case submarine = "Submarine"

    var id: String { rawValue }

    var displayName: String {
        self == .none ? "None" : rawValue
    }

    /// Matches a built-in macOS system sound name, or nil for silent.
    var systemSoundName: String? {
        self == .none ? nil : rawValue
    }
}
