# pomodoro-timer-swiftui-

SwiftUI ile yazılmış, MVVM mimarili basit bir Pomodoro (odak süresi) zamanlayıcısı.

## Özellikler

- 25 dakikalık odak, 5 dakikalık kısa mola, 15 dakikalık uzun mola döngüsü
- Her 4 odak oturumundan sonra otomatik uzun mola
- Başlat / Duraklat / Sıfırla / Sıradakine Geç kontrolleri
- Dairesel ilerleme göstergesi ile kalan süre
- Ayarlar ekranından süre ve oturum sayısı özelleştirme
- Oturum bittiğinde yerel bildirim

## Gereksinimler

- macOS 13+
- Swift 5.9+ / Xcode 15+

## Çalıştırma

```bash
swift run
```

## Test

```bash
swift test
```

## Proje Yapısı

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

Mimari kararlar ve katmanların sorumlulukları için [ARCHITECTURE.md](ARCHITECTURE.md) dosyasına bakın.

## Xcode'da Açma

Proje bir Swift Package olduğundan `.xcodeproj` dosyası yoktur. Xcode'da açmak için:

```bash
open Package.swift
```
