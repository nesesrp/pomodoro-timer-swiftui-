import Foundation
#if canImport(UserNotifications)
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func notifySessionEnded(next: SessionType) {
        let content = UNMutableNotificationContent()
        content.title = "Süre Doldu"
        content.body = "Sıradaki: \(next.title)"
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
#endif
