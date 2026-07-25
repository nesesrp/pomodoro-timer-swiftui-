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

    func testAddTaskIgnoresBlankTitle() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.addTask(title: "   ")
        XCTAssertTrue(viewModel.tasks.isEmpty)
        XCTAssertNil(viewModel.selectedTaskId)
    }

    func testAddTaskDoesNotChangeExistingSelection() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.addTask(title: "First task")
        let firstId = viewModel.selectedTaskId
        viewModel.addTask(title: "Second task")
        XCTAssertEqual(viewModel.selectedTaskId, firstId)
    }

    func testSelectedTaskReturnsMatchingTask() {
        let task = PomodoroTask(title: "Write report")
        let viewModel = PomodoroViewModel(tasks: [task], selectedTaskId: task.id, notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        XCTAssertEqual(viewModel.selectedTask, task)
    }

    func testResetRestoresFullDurationAndPauses() {
        var settings = PomodoroSettings()
        settings.workDuration = 100
        let viewModel = PomodoroViewModel(settings: settings, tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)

        viewModel.tick()
        viewModel.start()
        viewModel.reset()

        XCTAssertEqual(viewModel.timeRemaining, 100)
        XCTAssertFalse(viewModel.isRunning)
    }

    func testStartAndPauseToggleIsRunning() {
        let viewModel = PomodoroViewModel(tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        viewModel.start()
        XCTAssertTrue(viewModel.isRunning)
        viewModel.pause()
        XCTAssertFalse(viewModel.isRunning)
    }

    func testProgressReflectsElapsedFractionOfDuration() {
        var settings = PomodoroSettings()
        settings.workDuration = 100
        let viewModel = PomodoroViewModel(settings: settings, tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)

        XCTAssertEqual(viewModel.progress, 0)
        for _ in 0..<25 { viewModel.tick() }
        XCTAssertEqual(viewModel.progress, 0.25, accuracy: 0.0001)
    }

    func testFormattedTimeRemaining() {
        var settings = PomodoroSettings()
        settings.workDuration = 90
        let viewModel = PomodoroViewModel(settings: settings, tasks: [], notificationService: nil, soundPlayer: nil, dockBadgeService: nil)
        XCTAssertEqual(viewModel.formattedTimeRemaining, "01:30")
    }
}
