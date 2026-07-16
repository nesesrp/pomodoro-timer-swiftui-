import SwiftUI

struct ControlButtonsView: View {
    let isRunning: Bool
    let onStart: () -> Void
    let onPause: () -> Void
    let onReset: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack(spacing: 20) {
            Button(action: onReset) {
                Image(systemName: "arrow.counterclockwise")
            }

            Button(action: isRunning ? onPause : onStart) {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.title)
            }
            .keyboardShortcut(.space, modifiers: [])

            Button(action: onSkip) {
                Image(systemName: "forward.end.fill")
            }
        }
        .buttonStyle(.borderless)
        .font(.title2)
    }
}
