import SwiftUI

/// The compact icon + time shown directly in the menu bar (not the dropdown content).
struct MenuBarLabel: View {
    @ObservedObject var viewModel: PomodoroViewModel

    private var systemImage: String {
        viewModel.currentSessionType == .work ? "timer" : "cup.and.saucer.fill"
    }

    var body: some View {
        Label(viewModel.formattedTimeRemaining, systemImage: systemImage)
            .monospacedDigit()
    }
}
