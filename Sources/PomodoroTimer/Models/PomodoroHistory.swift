import Foundation

struct PomodoroHistory: Codable {
    struct CompletedSession: Codable {
        let date: Date
        var taskId: UUID?
    }

    private(set) var completedSessions: [CompletedSession] = []

    mutating func recordCompletion(taskId: UUID? = nil, at date: Date = Date()) {
        completedSessions.append(CompletedSession(date: date, taskId: taskId))
        prune()
    }

    func pomodoroCount(forTask taskId: UUID) -> Int {
        completedSessions.filter { $0.taskId == taskId }.count
    }

    /// "completed/target" for tasks with a goal set, nil otherwise.
    func progressLabel(for task: PomodoroTask) -> String? {
        guard let target = task.targetPomodoros, target > 0 else { return nil }
        return "\(pomodoroCount(forTask: task.id))/\(target)"
    }

    func completedToday(calendar: Calendar = .current) -> Int {
        completedSessions.filter { calendar.isDateInToday($0.date) }.count
    }

    /// Keeps stored history bounded since entries are never explicitly deleted by the user.
    private mutating func prune(retentionDays: Int = 90, calendar: Calendar = .current) {
        guard let cutoff = calendar.date(byAdding: .day, value: -retentionDays, to: Date()) else { return }
        completedSessions.removeAll { $0.date < cutoff }
    }
}

extension PomodoroHistory {
    struct DailyCount: Identifiable {
        var id: Date { date }
        let date: Date
        let count: Int
    }

    struct WeeklyCount: Identifiable {
        var id: Date { weekStart }
        let weekStart: Date
        let count: Int
    }

    func dailyCounts(lastDays: Int, calendar: Calendar = .current) -> [DailyCount] {
        let today = calendar.startOfDay(for: Date())
        let days = (0..<lastDays).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        return days.map { day in
            let count = completedSessions.filter { calendar.isDate($0.date, inSameDayAs: day) }.count
            return DailyCount(date: day, count: count)
        }
    }

    func weeklyCounts(lastWeeks: Int, calendar: Calendar = .current) -> [WeeklyCount] {
        guard let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return [] }
        let weekStarts = (0..<lastWeeks).reversed().compactMap { calendar.date(byAdding: .weekOfYear, value: -$0, to: currentWeekStart) }
        return weekStarts.map { weekStart in
            let count: Int
            if let interval = calendar.dateInterval(of: .weekOfYear, for: weekStart) {
                count = completedSessions.filter { interval.contains($0.date) }.count
            } else {
                count = 0
            }
            return WeeklyCount(weekStart: weekStart, count: count)
        }
    }
}

extension PomodoroHistory {
    private static let userDefaultsKey = "com.pomodorotimer.history"

    static func loadFromDefaults(_ defaults: UserDefaults = .standard) -> PomodoroHistory {
        guard let data = defaults.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(PomodoroHistory.self, from: data) else {
            return PomodoroHistory()
        }
        return decoded
    }

    func saveToDefaults(_ defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.userDefaultsKey)
    }
}
