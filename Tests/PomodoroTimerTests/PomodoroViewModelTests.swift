import XCTest
@testable import PomodoroTimer

@MainActor
final class PomodoroViewModelTests: XCTestCase {
    func testInitialStateIsWorkSession() {
        let viewModel = PomodoroViewModel(notificationService: nil)
        XCTAssertEqual(viewModel.currentSessionType, .work)
        XCTAssertEqual(viewModel.timeRemaining, SessionType.work.defaultDuration)
    }

    func testSkipMovesToShortBreak() {
        let viewModel = PomodoroViewModel(notificationService: nil)
        viewModel.skip()
        XCTAssertEqual(viewModel.currentSessionType, .shortBreak)
    }

    func testFourthWorkSessionTriggersLongBreak() {
        let viewModel = PomodoroViewModel(notificationService: nil)
        for _ in 1...3 {
            viewModel.skip() // work -> break
            viewModel.skip() // break -> work
        }
        viewModel.skip() // 4th work -> long break
        XCTAssertEqual(viewModel.currentSessionType, .longBreak)
    }

    func testCompletingWorkSessionRecordsHistory() {
        let viewModel = PomodoroViewModel(history: PomodoroHistory(), notificationService: nil)
        viewModel.skip() // work -> break, should record one completion
        XCTAssertEqual(viewModel.history.completionDates.count, 1)
    }
}
