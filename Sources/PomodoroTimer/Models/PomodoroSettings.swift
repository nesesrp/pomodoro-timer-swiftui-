import Foundation

struct PomodoroSettings: Codable {
    var workDuration: TimeInterval = SessionType.work.defaultDuration
    var shortBreakDuration: TimeInterval = SessionType.shortBreak.defaultDuration
    var longBreakDuration: TimeInterval = SessionType.longBreak.defaultDuration
    var sessionsBeforeLongBreak: Int = 4
    var soundOption: SoundOption = .glass
    var autoStartNextSession: Bool = false
    var themePreference: ThemePreference = .system
    var languageOption: LanguageOption = .system
    var notificationsEnabled: Bool = true
    /// nil (or 0) means no goal was set.
    var dailyGoal: Int?

    init() {}

    /// Decodes each field independently so settings saved before newer fields existed
    /// still load instead of silently resetting to defaults.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        workDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .workDuration) ?? SessionType.work.defaultDuration
        shortBreakDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .shortBreakDuration) ?? SessionType.shortBreak.defaultDuration
        longBreakDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .longBreakDuration) ?? SessionType.longBreak.defaultDuration
        sessionsBeforeLongBreak = try container.decodeIfPresent(Int.self, forKey: .sessionsBeforeLongBreak) ?? 4
        soundOption = try container.decodeIfPresent(SoundOption.self, forKey: .soundOption) ?? .glass
        autoStartNextSession = try container.decodeIfPresent(Bool.self, forKey: .autoStartNextSession) ?? false
        themePreference = try container.decodeIfPresent(ThemePreference.self, forKey: .themePreference) ?? .system
        languageOption = try container.decodeIfPresent(LanguageOption.self, forKey: .languageOption) ?? .system
        notificationsEnabled = try container.decodeIfPresent(Bool.self, forKey: .notificationsEnabled) ?? true
        dailyGoal = try container.decodeIfPresent(Int.self, forKey: .dailyGoal)
    }

    func duration(for type: SessionType) -> TimeInterval {
        switch type {
        case .work: return workDuration
        case .shortBreak: return shortBreakDuration
        case .longBreak: return longBreakDuration
        }
    }
}

extension PomodoroSettings {
    private static let userDefaultsKey = "com.pomodorotimer.settings"

    static func loadFromDefaults(_ defaults: UserDefaults = .standard) -> PomodoroSettings {
        guard let data = defaults.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(PomodoroSettings.self, from: data) else {
            return PomodoroSettings()
        }
        return decoded
    }

    func saveToDefaults(_ defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.userDefaultsKey)
    }
}
