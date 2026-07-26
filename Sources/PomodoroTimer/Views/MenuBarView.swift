import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

/// Dropdown content shown when clicking the menu bar item — a compact view of the
/// current session with quick controls, so the timer can be run without the main window open.
struct MenuBarView: View {
    @ObservedObject var viewModel: PomodoroViewModel
    @Environment(\.openWindow) private var openWindow

    private var language: LanguageOption { viewModel.settings.languageOption }

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text(L10n.sessionTitle(viewModel.currentSessionType, language: language))
                    .font(.headline)
                    .foregroundStyle(.secondary)

                if let task = viewModel.selectedTask {
                    Text([task.title, viewModel.history.progressLabel(for: task)].compactMap { $0 }.joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }

                if let goal = viewModel.settings.dailyGoal, goal > 0 {
                    Text(L10n.string(.dailyGoalProgressFormat, language: language, viewModel.history.completedToday(), goal))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Text(viewModel.formattedTimeRemaining)
                .font(.system(size: 36, weight: .semibold, design: .rounded))
                .monospacedDigit()

            ControlButtonsView(
                isRunning: viewModel.isRunning,
                onStart: viewModel.start,
                onPause: viewModel.pause,
                onReset: viewModel.reset,
                onSkip: viewModel.skip
            )

            Divider()

            VStack(spacing: 8) {
                Button {
                    openWindow(id: "main")
                    #if canImport(AppKit)
                    NSApp.activate(ignoringOtherApps: true)
                    #endif
                } label: {
                    Label(L10n.string(.openMainWindow, language: language), systemImage: "macwindow")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                Button {
                    #if canImport(AppKit)
                    NSApp.terminate(nil)
                    #endif
                } label: {
                    Label(L10n.string(.quit, language: language), systemImage: "power")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(width: 240)
    }
}
