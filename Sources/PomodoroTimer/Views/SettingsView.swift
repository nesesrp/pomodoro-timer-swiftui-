import SwiftUI

struct SettingsView: View {
    @Binding var settings: PomodoroSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Stepper("Odak: \(Int(settings.workDuration / 60)) dk",
                    value: Binding(
                        get: { settings.workDuration / 60 },
                        set: { settings.workDuration = $0 * 60 }
                    ), in: 1...60)

            Stepper("Kısa Mola: \(Int(settings.shortBreakDuration / 60)) dk",
                    value: Binding(
                        get: { settings.shortBreakDuration / 60 },
                        set: { settings.shortBreakDuration = $0 * 60 }
                    ), in: 1...30)

            Stepper("Uzun Mola: \(Int(settings.longBreakDuration / 60)) dk",
                    value: Binding(
                        get: { settings.longBreakDuration / 60 },
                        set: { settings.longBreakDuration = $0 * 60 }
                    ), in: 1...60)

            Stepper("Uzun moladan önceki oturum: \(settings.sessionsBeforeLongBreak)",
                    value: $settings.sessionsBeforeLongBreak, in: 2...8)

            Button("Kapat") { dismiss() }
        }
        .padding()
        .frame(width: 320)
    }
}
