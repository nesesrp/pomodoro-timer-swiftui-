import Foundation

enum LanguageOption: String, Codable, CaseIterable, Identifiable, Hashable {
    case system
    case english = "en"
    case turkish = "tr"

    var id: String { rawValue }

    /// Language names are shown in their own script, matching how macOS's own
    /// Language & Region picker displays them (untranslated).
    var displayName: String {
        switch self {
        case .system: return "System"
        case .english: return "English"
        case .turkish: return "Türkçe"
        }
    }

    /// Resolves "system" to English or Turkish based on the device's preferred language.
    func resolved() -> LanguageOption {
        guard self == .system else { return self }
        let code = Locale.preferredLanguages.first.flatMap { Locale(identifier: $0).language.languageCode?.identifier }
        return code == "tr" ? .turkish : .english
    }
}
