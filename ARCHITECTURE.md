# Architecture

This project is a simple Pomodoro timer written in SwiftUI, built on the **MVVM (Model-View-ViewModel)** pattern. The app is packaged as a Swift Package Manager (SPM) package and can be run directly on macOS with `swift run`.

## Layer Structure

```
Sources/PomodoroTimer/
├── PomodoroTimerApp.swift      # App entry point (App)
├── Models/
│   ├── SessionType.swift       # work / shortBreak / longBreak enum
│   └── PomodoroSettings.swift  # User-configurable durations
├── ViewModels/
│   └── PomodoroViewModel.swift # Timer state and business logic
├── Views/
│   ├── ContentView.swift       # Main screen, composes the sub-views
│   ├── TimerView.swift         # Circular progress indicator + time text
│   ├── ControlButtonsView.swift# Start/Pause/Reset/Skip buttons
│   └── SettingsView.swift      # Duration and session settings form
├── Services/
│   └── NotificationService.swift # Local notification delivery (UserNotifications)
└── Resources/
    └── Assets.xcassets/        # AppIcon and AccentColor asset catalog

Tests/PomodoroTimerTests/
└── PomodoroViewModelTests.swift  # Unit tests for PomodoroViewModel
```

`Assets.xcassets` is included in the build via `resources: [.process("Resources")]` in `Package.swift` and is accessible at runtime through `Bundle.module`.

## Layer Responsibilities

### Model
Data types that describe app state, with no (or minimal) behavior:
- `SessionType`: defines a session's kind (`work`, `shortBreak`, `longBreak`) and its default duration.
- `PomodoroSettings`: holds the user-customizable durations (focus, short break, long break) and how many sessions must pass before a long break.

Models have no dependency on any View or ViewModel and can be tested in isolation.

### ViewModel
`PomodoroViewModel` conforms to `ObservableObject` and is bound to the UI thread via `@MainActor`.

Responsibilities:
- Managing the countdown logic (`Timer.publish` + Combine)
- Managing transitions between sessions (work → shortBreak/longBreak → work)
- Exposing user actions such as `start`, `pause`, `reset`, `skip`
- Computing the progress fraction (`progress`) for Views to consume
- Triggering a notification via `NotificationService` when a session ends

The ViewModel carries no import dependency on SwiftUI at all (only `Foundation` and `Combine`), which makes it testable independently of the UI.

### View
All Views are a pure presentation layer; they contain no business logic, only read `@Published` values from the ViewModel and forward user actions to ViewModel methods.

- `ContentView`: owns `PomodoroViewModel` via `@StateObject`, composes `TimerView` and `ControlButtonsView`, and presents the settings screen as a sheet.
- `TimerView`: read-only; takes `progress` and `timeRemaining` and draws the circular indicator.
- `ControlButtonsView`: works entirely decoupled from the ViewModel via closure-based callbacks (`onStart`, `onPause`, ...), which makes it independently testable in a SwiftUI Preview.
- `SettingsView`: binds settings two-way via `@Binding var settings: PomodoroSettings`.

### Service
`NotificationService` is a singleton class wrapping the `UserNotifications` framework. The ViewModel depends on it through a **direct optional reference, not a protocol** (`NotificationService?`); passing `nil` in tests lets the ViewModel be tested without triggering notifications (see `PomodoroViewModelTests`).

## Data Flow

```
User action (button tap)
        │
        ▼
   View (closure call)
        │
        ▼
PomodoroViewModel (updates state, manages the Timer)
        │
        ▼
  @Published properties change
        │
        ▼
  SwiftUI re-renders automatically
```

When a session ends, the ViewModel determines the next `SessionType` inside `advanceToNextSession()` and notifies the user via `NotificationService`.

## Why This Structure?

- **Testability**: because the ViewModel is independent of SwiftUI, it can be tested with XCTest without launching the UI (see `Tests/`).
- **Unidirectional data flow**: Views only read the ViewModel and trigger actions; the ViewModel is the single source of truth for state.
- **Small, single-responsibility Views**: `TimerView` and `ControlButtonsView` are independent, reusable components.
- **SPM-based package**: runs directly with `swift build` / `swift test` in CI or the terminal without requiring an Xcode project file (`.xcodeproj`); it can still be opened in Xcode via `File > Open` if desired.

## Persistence and Permissions

- `PomodoroSettings` conforms to `Codable` and is read/written via `UserDefaults` (`loadFromDefaults`/`saveToDefaults`). `PomodoroViewModel` loads the settings on `init` and automatically saves them whenever `settings` changes.
- On launch, `ContentView.task` calls `viewModel.requestNotificationPermission()`, which requests notification permission through `NotificationService`; session-end notifications are not shown without this permission.

## Possible Extension Points

- Adding an iOS target (`platforms: [.iOS(.v16), .macOS(.v13)]`).
- A lightweight `Store`/`Repository` layer to persist session history.
