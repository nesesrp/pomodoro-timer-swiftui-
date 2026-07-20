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
    @Published var selectedTaskId: UUID? {
        didSet { PomodoroTask.saveSelectedTaskId(selectedTaskId) }
    }

    var settings: PomodoroSettings {
        didSet {
            if !isRunning { timeRemaining = settings.duration(for: currentSessionType) }
            settings.saveToDefaults()
        }
    }

    private var timerCancellable: AnyCancellable?
    private let notificationService: NotificationService?
    private let soundPlayer: SoundPlayer?
    private let dockBadgeService: DockBadgeService?

    var progress: Double {
        let total = settings.duration(for: currentSessionType)
        guard total > 0 else { return 0 }
        return 1 - (timeRemaining / total)
    }

    var selectedTask: PomodoroTask? {
        tasks.first { $0.id == selectedTaskId }
    }

    var formattedTimeRemaining: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    init(
        settings: PomodoroSettings = .loadFromDefaults(),
        history: PomodoroHistory = .loadFromDefaults(),
        tasks: [PomodoroTask] = PomodoroTask.loadAllFromDefaults(),
        selectedTaskId: UUID? = PomodoroTask.loadSelectedTaskId(),
        notificationService: NotificationService? = .shared,
        soundPlayer: SoundPlayer? = .shared,
        dockBadgeService: DockBadgeService? = .shared
    ) {
        self.settings = settings
        self.history = history
        self.tasks = tasks
        self.timeRemaining = settings.duration(for: .work)
        self.notificationService = notificationService
        self.soundPlayer = soundPlayer
        self.dockBadgeService = dockBadgeService
        self.selectedTaskId = tasks.contains(where: { $0.id == selectedTaskId }) ? selectedTaskId : nil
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
        updateDockBadge()
    }

    func pause() {
        isRunning = false
        timerCancellable?.cancel()
        updateDockBadge()
    }

    func reset() {
        pause()
        timeRemaining = settings.duration(for: currentSessionType)
    }

    func skip() {
        pause()
        advanceToNextSession()
    }

    /// Internal (not private) so tests can drive session completion deterministically
    /// instead of relying on the real Combine Timer, which needs a spinning RunLoop.
    func tick() {
        guard timeRemaining > 0 else {
            pause()
            advanceToNextSession()
            if settings.autoStartNextSession {
                start()
            }
            return
        }
        timeRemaining -= 1
        updateDockBadge()
    }

    /// Shows remaining focus minutes on the Dock icon so progress is visible without the window open;
    /// cleared outside a running focus session to avoid a stale badge.
    private func updateDockBadge() {
        guard isRunning, currentSessionType == .work else {
            dockBadgeService?.update(minutesRemaining: nil)
            return
        }
        dockBadgeService?.update(minutesRemaining: max(1, Int(ceil(timeRemaining / 60))))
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
        if settings.notificationsEnabled {
            notificationService?.notifySessionEnded(next: currentSessionType, language: settings.languageOption)
        }
        soundPlayer?.play(settings.soundOption)
    }
}
