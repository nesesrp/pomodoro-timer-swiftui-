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
        XCTAssertEqual(viewModel.history.completedSessions.count, 1)
    }

    func testAddTaskSelectsItAutomaticallyWhenNoneSelected() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil)
        viewModel.addTask(title: "Write report")
        XCTAssertEqual(viewModel.tasks.count, 1)
        XCTAssertEqual(viewModel.selectedTaskId, viewModel.tasks.first?.id)
    }

    func testCompletingWorkSessionRecordsSelectedTask() {
        let viewModel = PomodoroViewModel(history: PomodoroHistory(), tasks: [], notificationService: nil)
        viewModel.addTask(title: "Write report")
        let taskId = viewModel.selectedTaskId
        viewModel.skip() // work -> break
        XCTAssertEqual(viewModel.history.completedSessions.first?.taskId, taskId)
        XCTAssertEqual(viewModel.history.pomodoroCount(forTask: taskId!), 1)
    }

    func testDeletingSelectedTaskClearsSelection() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil)
        viewModel.addTask(title: "Write report")
        XCTAssertNotNil(viewModel.selectedTaskId)
        viewModel.deleteTasks(at: IndexSet(integer: 0))
        XCTAssertNil(viewModel.selectedTaskId)
        XCTAssertTrue(viewModel.tasks.isEmpty)
    }
}
