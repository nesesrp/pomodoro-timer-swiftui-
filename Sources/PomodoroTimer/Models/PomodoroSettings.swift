import Foundation

struct PomodoroSettings {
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
