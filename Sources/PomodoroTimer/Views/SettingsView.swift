import SwiftUI

struct SettingsView: View {
    @Binding var settings: PomodoroSettings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language

    var body: some View {
        Form {
            Section(L10n.string(.durationsSection, language: language)) {
                Stepper(L10n.string(.focusMinutes, language: language, Int(settings.workDuration / 60)),
                        value: Binding(
                            get: { settings.workDuration / 60 },
                            set: { settings.workDuration = $0 * 60 }
                        ), in: 1...60)

                Stepper(L10n.string(.shortBreakMinutes, language: language, Int(settings.shortBreakDuration / 60)),
                        value: Binding(
                            get: { settings.shortBreakDuration / 60 },
                            set: { settings.shortBreakDuration = $0 * 60 }
                        ), in: 1...30)

                Stepper(L10n.string(.longBreakMinutes, language: language, Int(settings.longBreakDuration / 60)),
                        value: Binding(
                            get: { settings.longBreakDuration / 60 },
                            set: { settings.longBreakDuration = $0 * 60 }
                        ), in: 1...60)

                Stepper(L10n.string(.sessionsBeforeLongBreak, language: language, settings.sessionsBeforeLongBreak),
                        value: $settings.sessionsBeforeLongBreak, in: 2...8)
            }

            Section(L10n.string(.soundSection, language: language)) {
                Picker(L10n.string(.alertSound, language: language), selection: $settings.soundOption) {
                    ForEach(SoundOption.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }

                Button {
                    SoundPlayer.shared.play(settings.soundOption)
                } label: {
                    Label(L10n.string(.preview, language: language), systemImage: "speaker.wave.2")
                }
                .disabled(settings.soundOption == .none)
            }

            Section(L10n.string(.automationSection, language: language)) {
                Toggle(L10n.string(.autoStartNextSession, language: language), isOn: $settings.autoStartNextSession)
            }

            Section(L10n.string(.goalsSection, language: language)) {
                Stepper(value: Binding(
                    get: { settings.dailyGoal ?? 0 },
                    set: { settings.dailyGoal = $0 == 0 ? nil : $0 }
                ), in: 0...20) {
                    Text(settings.dailyGoal.map { L10n.string(.dailyGoalStepperFormat, language: language, $0) }
                         ?? L10n.string(.noGoal, language: language))
                }
            }

            Section(L10n.string(.appearanceSection, language: language)) {
                Picker(L10n.string(.theme, language: language), selection: $settings.themePreference) {
                    Text(L10n.string(.themeSystem, language: language)).tag(ThemePreference.system)
                    Text(L10n.string(.themeLight, language: language)).tag(ThemePreference.light)
                    Text(L10n.string(.themeDark, language: language)).tag(ThemePreference.dark)
                }
            }

            Section(L10n.string(.notificationsSection, language: language)) {
                Toggle(L10n.string(.enableNotifications, language: language), isOn: $settings.notificationsEnabled)
            }

            Section(L10n.string(.languageSection, language: language)) {
                Picker(L10n.string(.language, language: language), selection: $settings.languageOption) {
                    ForEach(LanguageOption.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            }

            Button(L10n.string(.close, language: language)) { dismiss() }
        }
        .padding()
        .frame(width: 320)
    }
}
