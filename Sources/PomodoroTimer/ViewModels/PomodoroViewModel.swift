import Foundation
import Combine

@MainActor
final class PomodoroViewModel: ObservableObject {
    @Published private(set) var currentSessionType: SessionType = .work
    @Published private(set) var timeRemaining: TimeInterval
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var completedWorkSessions: Int = 0
    @Published private(set) var history: PomodoroHistory
    @Published var tasks: [PomodoroTask] {
        didSet { PomodoroTask.saveAllToDefaults(tasks) }
    }
    @Published var selectedTaskId: UUID?

    var settings: PomodoroSettings {
        didSet {
            if !isRunning { timeRemaining = settings.duration(for: currentSessionType) }
            settings.saveToDefaults()
        }
    }

    private var timerCancellable: AnyCancellable?
    private let notificationService: NotificationService?

    var progress: Double {
        let total = settings.duration(for: currentSessionType)
        guard total > 0 else { return 0 }
        return 1 - (timeRemaining / total)
    }

    var selectedTask: PomodoroTask? {
        tasks.first { $0.id == selectedTaskId }
    }

    init(
        settings: PomodoroSettings = .loadFromDefaults(),
        history: PomodoroHistory = .loadFromDefaults(),
        tasks: [PomodoroTask] = PomodoroTask.loadAllFromDefaults(),
        notificationService: NotificationService? = .shared
    ) {
        self.settings = settings
        self.history = history
        self.tasks = tasks
        self.timeRemaining = settings.duration(for: .work)
        self.notificationService = notificationService
    }

    func addTask(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let task = PomodoroTask(title: trimmed)
        tasks.append(task)
        if selectedTaskId == nil { selectedTaskId = task.id }
    }

    func deleteTasks(at offsets: IndexSet) {
        let removedIds = Set(offsets.map { tasks[$0].id })
        tasks.remove(atOffsets: offsets)
        if let selectedTaskId, removedIds.contains(selectedTaskId) {
            self.selectedTaskId = nil
        }
    }

    func requestNotificationPermission() {
        notificationService?.requestAuthorization()
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    func pause() {
        isRunning = false
        timerCancellable?.cancel()
    }

    func reset() {
        pause()
        timeRemaining = settings.duration(for: currentSessionType)
    }

    func skip() {
        pause()
        advanceToNextSession()
    }

    private func tick() {
        guard timeRemaining > 0 else {
            pause()
            advanceToNextSession()
            return
        }
        timeRemaining -= 1
    }

    private func advanceToNextSession() {
        if currentSessionType == .work {
            completedWorkSessions += 1
            history.recordCompletion(taskId: selectedTaskId)
            history.saveToDefaults()
            currentSessionType = completedWorkSessions % settings.sessionsBeforeLongBreak == 0 ? .longBreak : .shortBreak
        } else {
            currentSessionType = .work
        }
        timeRemaining = settings.duration(for: currentSessionType)
        notificationService?.notifySessionEnded(next: currentSessionType)
    }
}
