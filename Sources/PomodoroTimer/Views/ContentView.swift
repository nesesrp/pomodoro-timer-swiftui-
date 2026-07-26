import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: PomodoroViewModel
    @State private var showingSettings = false
    @State private var showingStatistics = false
    @State private var showingTasks = false

    private var language: LanguageOption { viewModel.settings.languageOption }

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 4) {
                Text(L10n.sessionTitle(viewModel.currentSessionType, language: language))
                    .font(.title2)
                    .foregroundStyle(.secondary)

                if let task = viewModel.selectedTask {
                    Text([task.title, viewModel.history.progressLabel(for: task)].compactMap { $0 }.joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
            }

            TimerView(progress: viewModel.progress, timeRemaining: viewModel.timeRemaining)

            ControlButtonsView(
                isRunning: viewModel.isRunning,
                onStart: viewModel.start,
                onPause: viewModel.pause,
                onReset: viewModel.reset,
                onSkip: viewModel.skip
            )

            Text(L10n.string(.completedPomodoros, language: language, viewModel.completedWorkSessions))
                .font(.footnote)
                .foregroundStyle(.secondary)

            if let goal = viewModel.settings.dailyGoal, goal > 0 {
                Text(L10n.string(.dailyGoalProgressFormat, language: language, viewModel.history.completedToday(), goal))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(40)
        .frame(minWidth: 320, minHeight: 420)
        .toolbar {
            Button {
                showingTasks = true
            } label: {
                Image(systemName: "checklist")
            }

            Button {
                showingStatistics = true
            } label: {
                Image(systemName: "chart.bar")
            }

            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(settings: $viewModel.settings)
        }
        .sheet(isPresented: $showingStatistics) {
            StatisticsView(history: viewModel.history)
        }
        .sheet(isPresented: $showingTasks) {
            TaskListView(
                tasks: $viewModel.tasks,
                selectedTaskId: $viewModel.selectedTaskId,
                history: viewModel.history,
                onAddTask: viewModel.addTask,
                onDeleteTasks: viewModel.deleteTasks
            )
        }
        .task {
            viewModel.requestNotificationPermission()
        }
        .environment(\.appLanguage, language)
        .preferredColorScheme(viewModel.settings.themePreference.colorScheme)
    }
}
