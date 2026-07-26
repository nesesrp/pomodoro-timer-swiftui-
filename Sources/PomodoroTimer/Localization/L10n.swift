import SwiftUI

/// SPM executable targets don't run inside an .app bundle, so `Bundle.main`-based
/// Localizable.strings lookup (the default for Text(LocalizedStringKey)) doesn't work here.
/// This in-code table sidesteps that and works identically under `swift run` and a real .app.
enum L10n {
    enum Key: Hashable {
        case focusTitle, shortBreakTitle, longBreakTitle
        case completedPomodoros
        case durationsSection, focusMinutes, shortBreakMinutes, longBreakMinutes, sessionsBeforeLongBreak
        case soundSection, alertSound, preview
        case automationSection, autoStartNextSession
        case appearanceSection, theme, themeSystem, themeLight, themeDark
        case notificationsSection, enableNotifications
        case languageSection, language
        case close
        case statisticsTitle, dailyRange, weeklyRange
        case tasksTitle, newTaskPlaceholder, add, noTasksYet
        case notificationTimeUp, notificationNextFormat
        case openMainWindow, quit
        case pomodoroGoal, noGoal
        case goalsSection, dailyGoalStepperFormat, dailyGoalProgressFormat
    }

    private static let table: [Key: [LanguageOption: String]] = [
        .focusTitle: [.english: "Focus", .turkish: "Odak"],
        .shortBreakTitle: [.english: "Short Break", .turkish: "Kısa Mola"],
        .longBreakTitle: [.english: "Long Break", .turkish: "Uzun Mola"],
        .completedPomodoros: [.english: "Completed Pomodoros: %d", .turkish: "Tamamlanan Pomodoro: %d"],
        .durationsSection: [.english: "Durations", .turkish: "Süreler"],
        .focusMinutes: [.english: "Focus: %d min", .turkish: "Odak: %d dk"],
        .shortBreakMinutes: [.english: "Short Break: %d min", .turkish: "Kısa Mola: %d dk"],
        .longBreakMinutes: [.english: "Long Break: %d min", .turkish: "Uzun Mola: %d dk"],
        .sessionsBeforeLongBreak: [.english: "Sessions before long break: %d", .turkish: "Uzun moladan önceki tur sayısı: %d"],
        .soundSection: [.english: "Sound", .turkish: "Ses"],
        .alertSound: [.english: "Alert Sound", .turkish: "Uyarı Sesi"],
        .preview: [.english: "Preview", .turkish: "Önizle"],
        .automationSection: [.english: "Automation", .turkish: "Otomasyon"],
        .autoStartNextSession: [.english: "Auto-start next session", .turkish: "Sonraki turu otomatik başlat"],
        .appearanceSection: [.english: "Appearance", .turkish: "Görünüm"],
        .theme: [.english: "Theme", .turkish: "Tema"],
        .themeSystem: [.english: "System", .turkish: "Sistem"],
        .themeLight: [.english: "Light", .turkish: "Açık"],
        .themeDark: [.english: "Dark", .turkish: "Koyu"],
        .notificationsSection: [.english: "Notifications", .turkish: "Bildirimler"],
        .enableNotifications: [.english: "Enable notifications", .turkish: "Bildirimleri etkinleştir"],
        .languageSection: [.english: "Language", .turkish: "Dil"],
        .language: [.english: "Language", .turkish: "Dil"],
        .close: [.english: "Close", .turkish: "Kapat"],
        .statisticsTitle: [.english: "Statistics", .turkish: "İstatistikler"],
        .dailyRange: [.english: "Daily", .turkish: "Günlük"],
        .weeklyRange: [.english: "Weekly", .turkish: "Haftalık"],
        .tasksTitle: [.english: "Tasks", .turkish: "Görevler"],
        .newTaskPlaceholder: [.english: "New task", .turkish: "Yeni görev"],
        .add: [.english: "Add", .turkish: "Ekle"],
        .noTasksYet: [.english: "No tasks yet", .turkish: "Henüz görev yok"],
        .notificationTimeUp: [.english: "Time's Up", .turkish: "Süre Doldu"],
        .notificationNextFormat: [.english: "Next: %@", .turkish: "Sıradaki: %@"],
        .openMainWindow: [.english: "Open Main Window", .turkish: "Ana Pencereyi Aç"],
        .quit: [.english: "Quit", .turkish: "Çıkış"],
        .pomodoroGoal: [.english: "Goal: %d", .turkish: "Hedef: %d"],
        .noGoal: [.english: "No goal", .turkish: "Hedef yok"],
        .goalsSection: [.english: "Goals", .turkish: "Hedefler"],
        .dailyGoalStepperFormat: [.english: "Daily goal: %d", .turkish: "Günlük hedef: %d"],
        .dailyGoalProgressFormat: [.english: "Today: %d/%d", .turkish: "Bugün: %d/%d"]
    ]

    static func string(_ key: Key, language: LanguageOption) -> String {
        table[key]?[language.resolved()] ?? table[key]?[.english] ?? ""
    }

    static func string(_ key: Key, language: LanguageOption, _ args: CVarArg...) -> String {
        String(format: string(key, language: language), arguments: args)
    }

    static func sessionTitle(_ type: SessionType, language: LanguageOption) -> String {
        switch type {
        case .work: return string(.focusTitle, language: language)
        case .shortBreak: return string(.shortBreakTitle, language: language)
        case .longBreak: return string(.longBreakTitle, language: language)
        }
    }
}

private struct AppLanguageKey: EnvironmentKey {
    static let defaultValue: LanguageOption = .system
}

extension EnvironmentValues {
    var appLanguage: LanguageOption {
        get { self[AppLanguageKey.self] }
        set { self[AppLanguageKey.self] = newValue }
    }
}
