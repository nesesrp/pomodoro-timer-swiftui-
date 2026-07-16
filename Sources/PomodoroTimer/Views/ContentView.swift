import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PomodoroViewModel()
    @State private var showingSettings = false

    var body: some View {
        VStack(spacing: 24) {
            Text(viewModel.currentSessionType.title)
                .font(.title2)
                .foregroundStyle(.secondary)

            TimerView(progress: viewModel.progress, timeRemaining: viewModel.timeRemaining)

            ControlButtonsView(
                isRunning: viewModel.isRunning,
                onStart: viewModel.start,
                onPause: viewModel.pause,
                onReset: viewModel.reset,
                onSkip: viewModel.skip
            )

            Text("Tamamlanan Pomodoro: \(viewModel.completedWorkSessions)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(minWidth: 320, minHeight: 420)
        .toolbar {
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(settings: $viewModel.settings)
        }
        .task {
            viewModel.requestNotificationPermission()
        }
    }
}
