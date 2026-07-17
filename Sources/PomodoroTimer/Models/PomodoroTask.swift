import Foundation

struct PomodoroTask: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String

    init(id: UUID = UUID(), title: String) {
        self.id = id
        self.title = title
    }
}

extension PomodoroTask {
    private static let userDefaultsKey = "com.pomodorotimer.tasks"

    static func loadAllFromDefaults(_ defaults: UserDefaults = .standard) -> [PomodoroTask] {
        guard let data = defaults.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode([PomodoroTask].self, from: data) else {
            return []
        }
        return decoded
    }

    static func saveAllToDefaults(_ tasks: [PomodoroTask], to defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        defaults.set(data, forKey: userDefaultsKey)
    }
}
