import SwiftUI

struct SettingsView: View {
    @Binding var settings: PomodoroSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Durations") {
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
            }

            Section("Sound") {
                Picker("Alert Sound", selection: $settings.soundOption) {
                    ForEach(SoundOption.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }

                Button {
                    SoundPlayer.shared.play(settings.soundOption)
                } label: {
                    Label("Preview", systemImage: "speaker.wave.2")
                }
                .disabled(settings.soundOption == .none)
            }

            Section("Automation") {
                Toggle("Auto-start next session", isOn: $settings.autoStartNextSession)
            }

            Button("Close") { dismiss() }
        }
        .padding()
        .frame(width: 320)
    }
}
