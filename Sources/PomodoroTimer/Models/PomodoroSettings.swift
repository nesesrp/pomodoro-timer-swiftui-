import Foundation

struct PomodoroSettings: Codable {
    var workDuration: TimeInterval = SessionType.work.defaultDuration
    var shortBreakDuration: TimeInterval = SessionType.shortBreak.defaultDuration
    var longBreakDuration: TimeInterval = SessionType.longBreak.defaultDuration
    var sessionsBeforeLongBreak: Int = 4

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
