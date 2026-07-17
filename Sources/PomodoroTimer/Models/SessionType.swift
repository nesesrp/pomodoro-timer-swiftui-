import Foundation

enum SessionType: Equatable {
    case work
    case shortBreak
    case longBreak

    var defaultDuration: TimeInterval {
        switch self {
        case .work: return 25 * 60
        case .shortBreak: return 5 * 60
        case .longBreak: return 15 * 60
        }
    }

}
