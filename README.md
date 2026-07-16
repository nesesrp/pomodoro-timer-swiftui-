# pomodoro-timer-swiftui-

A simple Pomodoro (focus timer) app written in SwiftUI, built with an MVVM architecture.

## Features

- Work/short-break/long-break cycle (25 min focus, 5 min short break, 15 min long break)
- Automatic long break after every 4 focus sessions
- Start / Pause / Reset / Skip controls
- Circular progress indicator showing remaining time
- Customizable durations and session count from the settings screen
- Local notification when a session ends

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
├── Models/          # SessionType, PomodoroSettings
├── ViewModels/       # PomodoroViewModel
├── Views/            # ContentView, TimerView, ControlButtonsView, SettingsView
├── Services/          # NotificationService
└── Resources/         # Assets.xcassets (AppIcon, AccentColor)

Tests/PomodoroTimerTests/
└── PomodoroViewModelTests.swift
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for the architectural decisions and layer responsibilities.

## Opening in Xcode

The project is a Swift Package, so there is no `.xcodeproj` file. To open it in Xcode:

```bash
open Package.swift
```
