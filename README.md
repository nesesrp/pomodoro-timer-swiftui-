# pomodoro-timer-swiftui-

A simple Pomodoro (focus timer) app written in SwiftUI, built with an MVVM architecture.

## Features

- Work/short-break/long-break cycle (25 min focus, 5 min short break, 15 min long break)
- Automatic long break after every 4 focus sessions
- Start / Pause / Reset / Skip controls
- Circular progress indicator showing remaining time
- Customizable durations, session count, and alert sound from the settings screen
- Auto-start next session, with remaining focus minutes shown as a Dock badge
- Menu bar mode with quick timer controls, so it can run without the main window open
- Task list with per-task pomodoro goals and progress tracking
- Configurable daily pomodoro goal with progress shown on the main window and menu bar
- Statistics screen with daily and weekly completed pomodoro counts
- Light / Dark / System theme, and English / Turkish localization
- Local notification when a session ends (toggleable)

## Requirements

- macOS 13+
- Swift 5.9+ / Xcode 15+

## Run

```bash
swift run
```

## Test

```bash
swift test
```

## Project Structure

```
Sources/PomodoroTimer/
├── PomodoroTimerApp.swift
├── Models/          # SessionType, PomodoroSettings, PomodoroTask, PomodoroHistory,
│                     # ThemePreference, LanguageOption, SoundOption
├── ViewModels/       # PomodoroViewModel
├── Views/            # ContentView, TimerView, ControlButtonsView, SettingsView,
│                     # TaskListView, StatisticsView, MenuBarView, MenuBarLabel
├── Services/          # NotificationService, SoundPlayer, DockBadgeService
├── Localization/      # L10n
└── Resources/         # Assets.xcassets (AppIcon, AccentColor)

Tests/PomodoroTimerTests/
├── PomodoroViewModelTests.swift
├── PomodoroSettingsTests.swift
├── PomodoroTaskTests.swift
├── PomodoroHistoryTests.swift
├── SessionTypeTests.swift
├── ThemePreferenceTests.swift
├── LanguageOptionTests.swift
├── SoundOptionTests.swift
└── L10nTests.swift
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for the architectural decisions and layer responsibilities.

## Opening in Xcode

The project is a Swift Package, so there is no `.xcodeproj` file. To open it in Xcode:

```bash
open Package.swift
```
