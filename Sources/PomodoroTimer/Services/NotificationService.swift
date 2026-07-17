import Foundation
#if canImport(UserNotifications)
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func notifySessionEnded(next: SessionType, language: LanguageOption) {
        let content = UNMutableNotificationContent()
        content.title = L10n.string(.notificationTimeUp, language: language)
        content.body = L10n.string(.notificationNextFormat, language: language, L10n.sessionTitle(next, language: language))
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
#endif
