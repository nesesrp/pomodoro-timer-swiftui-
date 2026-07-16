# Mimari

Bu proje, SwiftUI ile yazılmış basit bir Pomodoro zamanlayıcısıdır ve **MVVM (Model-View-ViewModel)** deseni üzerine kuruludur. Uygulama Swift Package Manager (SPM) ile paketlenmiştir ve macOS'ta `swift run` ile doğrudan çalıştırılabilir.

## Katman Yapısı

```
Sources/PomodoroTimer/
├── PomodoroTimerApp.swift      # Uygulama giriş noktası (App)
├── Models/
│   ├── SessionType.swift       # work / shortBreak / longBreak enum'u
│   └── PomodoroSettings.swift  # Kullanıcı tarafından ayarlanabilen süreler
├── ViewModels/
│   └── PomodoroViewModel.swift # Zamanlayıcı durumu ve iş mantığı
├── Views/
│   ├── ContentView.swift       # Ana ekran, alt view'ları birleştirir
│   ├── TimerView.swift         # Dairesel ilerleme göstergesi + süre metni
│   ├── ControlButtonsView.swift# Başlat/Duraklat/Sıfırla/Atla butonları
│   └── SettingsView.swift      # Süre ve oturum ayarları formu
├── Services/
│   └── NotificationService.swift # Yerel bildirim gönderimi (UserNotifications)
└── Resources/
    └── Assets.xcassets/        # AppIcon ve AccentColor asset kataloğu

Tests/PomodoroTimerTests/
└── PomodoroViewModelTests.swift  # PomodoroViewModel için birim testler
```

`Assets.xcassets`, `Package.swift` içinde `resources: [.process("Resources")]` ile derleme sürecine dahil edilir ve çalışma zamanında `Bundle.module` üzerinden erişilebilir.

## Katmanların Sorumlulukları

### Model
Uygulama durumunu tanımlayan, davranışsız (veya minimal davranışlı) veri tipleri:
- `SessionType`: bir oturumun türünü (`work`, `shortBreak`, `longBreak`) ve varsayılan süresini tanımlar.
- `PomodoroSettings`: kullanıcının özelleştirebileceği süreleri (odak, kısa mola, uzun mola) ve uzun moladan önce kaç oturum geçmesi gerektiğini tutar.

Modeller herhangi bir View veya ViewModel'e bağımlı değildir; tek başlarına test edilebilirler.

### ViewModel
`PomodoroViewModel`, `ObservableObject` protokolüne uyar ve `@MainActor` ile UI thread'ine bağlanır.

Sorumlulukları:
- Geri sayım mantığını yönetmek (`Timer.publish` + Combine)
- Oturumlar arası geçişi yönetmek (work → shortBreak/longBreak → work)
- `start`, `pause`, `reset`, `skip` gibi kullanıcı eylemlerini dışa açmak
- İlerleme yüzdesini (`progress`) View'ların tüketebileceği şekilde hesaplamak
- Oturum bittiğinde `NotificationService` üzerinden bildirim tetiklemek

ViewModel, SwiftUI'a hiçbir şekilde import bağımlılığı taşımaz (yalnızca `Foundation` ve `Combine`), bu da onu UI'dan bağımsız test edilebilir kılar.

### View
Tüm View'lar salt sunum katmanıdır; iş mantığı içermezler, yalnızca ViewModel'den gelen `@Published` değerleri okur ve kullanıcı eylemlerini ViewModel metotlarına yönlendirirler.

- `ContentView`: `@StateObject` ile `PomodoroViewModel`'i sahiplenir, `TimerView` ve `ControlButtonsView`'ı birleştirir, ayarlar sayfasını sheet olarak açar.
- `TimerView`: salt-okunur, `progress` ve `timeRemaining` alıp dairesel gösterge çizer.
- `ControlButtonsView`: closure tabanlı callback'lerle (`onStart`, `onPause`, ...) ViewModel'den tamamen izole çalışır, bu da onu SwiftUI Preview'da bağımsız test edilebilir kılar.
- `SettingsView`: `@Binding var settings: PomodoroSettings` ile ayarları iki yönlü bağlar.

### Service
`NotificationService`, `UserNotifications` framework'ünü sarmalayan tekil (singleton) bir sınıftır. ViewModel bu servise **protokol değil doğrudan opsiyonel referans** üzerinden bağımlıdır (`NotificationService?`); test sırasında `nil` geçilerek bildirim tetiklenmeden ViewModel test edilebilir (bkz. `PomodoroViewModelTests`).

## Veri Akışı

```
Kullanıcı Eylemi (buton tıklama)
        │
        ▼
   View (closure çağrısı)
        │
        ▼
PomodoroViewModel (state günceller, Timer'ı yönetir)
        │
        ▼
  @Published alanlar değişir
        │
        ▼
  SwiftUI otomatik yeniden render eder
```

Oturum bittiğinde ViewModel `advanceToNextSession()` içinde bir sonraki `SessionType`'ı belirler ve `NotificationService` üzerinden kullanıcıyı bilgilendirir.

## Neden Bu Yapı?

- **Test edilebilirlik**: ViewModel, SwiftUI'dan bağımsız olduğu için XCTest ile UI açılmadan test edilebiliyor (bkz. `Tests/`).
- **Tek yönlü veri akışı**: View'lar sadece ViewModel'i okur ve eylem tetikler; state'in tek doğruluk kaynağı ViewModel'dir.
- **Küçük, tek sorumluluklu View'lar**: `TimerView` ve `ControlButtonsView` bağımsız, yeniden kullanılabilir bileşenlerdir.
- **SPM tabanlı paket**: Xcode proje dosyası (`.xcodeproj`) gerektirmeden `swift build` / `swift test` ile CI'da veya terminalde doğrudan çalıştırılabilir; istenirse `File > Open` ile Xcode'a da açılabilir.

## Kalıcılık ve İzinler

- `PomodoroSettings`, `Codable`'a uyar ve `UserDefaults` üzerinden okunur/yazılır (`loadFromDefaults`/`saveToDefaults`). `PomodoroViewModel`, ayarları `init` sırasında yükler ve `settings` her değiştiğinde otomatik olarak kaydeder.
- Uygulama açıldığında `ContentView.task` içinde `viewModel.requestNotificationPermission()` çağrılır ve `NotificationService` üzerinden bildirim izni istenir; izin verilmeden oturum bitiş bildirimleri gösterilmez.

## Olası Genişletme Noktaları

- iOS hedefi eklemek (`platforms: [.iOS(.v16), .macOS(.v13)]`).
- Oturum geçmişini kalıcı hale getirmek için basit bir `Store`/`Repository` katmanı.
