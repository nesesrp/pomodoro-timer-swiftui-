import XCTest
@testable import PomodoroTimer

@MainActor
final class PomodoroViewModelTests: XCTestCase {
    func testInitialStateIsWorkSession() {
        let viewModel = PomodoroViewModel(notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        XCTAssertEqual(viewModel.currentSessionType, .work)
        XCTAssertEqual(viewModel.timeRemaining, SessionType.work.defaultDuration)
    }

    func testSkipMovesToShortBreak() {
        let viewModel = PomodoroViewModel(notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.skip()
        XCTAssertEqual(viewModel.currentSessionType, .shortBreak)
    }

    func testFourthWorkSessionTriggersLongBreak() {
        let viewModel = PomodoroViewModel(notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        for _ in 1...3 {
            viewModel.skip() // work -> break
            viewModel.skip() // break -> work
        }
        viewModel.skip() // 4th work -> long break
        XCTAssertEqual(viewModel.currentSessionType, .longBreak)
    }

    func testCompletingWorkSessionRecordsHistory() {
        let viewModel = PomodoroViewModel(history: PomodoroHistory(), notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.skip() // work -> break, should record one completion
        XCTAssertEqual(viewModel.history.completedSessions.count, 1)
    }

    func testAddTaskSelectsItAutomaticallyWhenNoneSelected() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.addTask(title: "Write report")
        XCTAssertEqual(viewModel.tasks.count, 1)
        XCTAssertEqual(viewModel.selectedTaskId, viewModel.tasks.first?.id)
    }

    func testCompletingWorkSessionRecordsSelectedTask() {
        let viewModel = PomodoroViewModel(history: PomodoroHistory(), tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.addTask(title: "Write report")
        let taskId = viewModel.selectedTaskId
        viewModel.skip() // work -> break
        XCTAssertEqual(viewModel.history.completedSessions.first?.taskId, taskId)
        XCTAssertEqual(viewModel.history.pomodoroCount(forTask: taskId!), 1)
    }

    func testDeletingSelectedTaskClearsSelection() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.addTask(title: "Write report")
        XCTAssertNotNil(viewModel.selectedTaskId)
        viewModel.deleteTasks(at: IndexSet(integer: 0))
        XCTAssertNil(viewModel.selectedTaskId)
        XCTAssertTrue(viewModel.tasks.isEmpty)
    }

    func testAutoStartNextSessionContinuesTimerAfterNaturalCompletion() {
        var settings = PomodoroSettings()
        settings.workDuration = 1
        settings.autoStartNextSession = true
        let viewModel = PomodoroViewModel(settings: settings, history: PomodoroHistory(), tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)

        viewModel.tick() // 1 -> 0
        viewModel.tick() // 0 -> completes session

        XCTAssertEqual(viewModel.currentSessionType, .shortBreak)
        XCTAssertTrue(viewModel.isRunning)
    }

    func testWithoutAutoStartTimerPausesAfterNaturalCompletion() {
        var settings = PomodoroSettings()
        settings.workDuration = 1
        settings.autoStartNextSession = false
        let viewModel = PomodoroViewModel(settings: settings, history: PomodoroHistory(), tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)

        viewModel.tick() // 1 -> 0
        viewModel.tick() // 0 -> completes session

        XCTAssertEqual(viewModel.currentSessionType, .shortBreak)
        XCTAssertFalse(viewModel.isRunning)
    }

    func testInitRestoresPersistedSelectedTaskIdWhenTaskExists() {
        let task = PomodoroTask(title: "Write report")
        let viewModel = PomodoroViewModel(tasks: [task], selectedTaskId: task.id, notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        XCTAssertEqual(viewModel.selectedTaskId, task.id)
    }

    func testInitDropsPersistedSelectedTaskIdWhenTaskMissing() {
        let viewModel = PomodoroViewModel(tasks: [], selectedTaskId: UUID(), notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        XCTAssertNil(viewModel.selectedTaskId)
    }
}
