import SwiftUI

struct SettingsView: View {
    @Binding var settings: PomodoroSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Stepper("Focus: \(Int(settings.workDuration / 60)) min",
                    value: Binding(
                        get: { settings.workDuration / 60 },
                        set: { settings.workDuration = $0 * 60 }
                    ), in: 1...60)

            Stepper("Short Break: \(Int(settings.shortBreakDuration / 60)) min",
                    value: Binding(
                        get: { settings.shortBreakDuration / 60 },
                        set: { settings.shortBreakDuration = $0 * 60 }
                    ), in: 1...30)

            Stepper("Long Break: \(Int(settings.longBreakDuration / 60)) min",
                    value: Binding(
                        get: { settings.longBreakDuration / 60 },
                        set: { settings.longBreakDuration = $0 * 60 }
                    ), in: 1...60)

            Stepper("Sessions before long break: \(settings.sessionsBeforeLongBreak)",
                    value: $settings.sessionsBeforeLongBreak, in: 2...8)

            Button("Close") { dismiss() }
        }
        .padding()
        .frame(width: 320)
    }
}
