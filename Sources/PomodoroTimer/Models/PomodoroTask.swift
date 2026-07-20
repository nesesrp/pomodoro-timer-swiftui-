import Foundation

struct PomodoroTask: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    /// nil (or 0) means no goal was set. Optional, so tasks saved before this field
    /// existed still decode via the compiler-synthesized `decodeIfPresent`.
    var targetPomodoros: Int?

    init(id: UUID = UUID(), title: String, targetPomodoros: Int? = nil) {
        self.id = id
        self.title = title
        self.targetPomodoros = targetPomodoros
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

extension PomodoroTask {
    private static let selectedTaskIdDefaultsKey = "com.pomodorotimer.selectedTaskId"

    static func loadSelectedTaskId(_ defaults: UserDefaults = .standard) -> UUID? {
        defaults.string(forKey: selectedTaskIdDefaultsKey).flatMap(UUID.init)
    }

    static func saveSelectedTaskId(_ id: UUID?, to defaults: UserDefaults = .standard) {
        if let id {
            defaults.set(id.uuidString, forKey: selectedTaskIdDefaultsKey)
        } else {
            defaults.removeObject(forKey: selectedTaskIdDefaultsKey)
        }
    }
}
