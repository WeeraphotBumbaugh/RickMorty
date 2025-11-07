import Foundation
import UserNotifications
import WatchKit

final class Notifier {
    static let shared = Notifier()
    private init() {}

    func requestAuth() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// Always plays a haptic. Tries to post a local notification too.
    func notify(title: String, body: String) {
        WKInterfaceDevice.current().play(.success)

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body

        // On watchOS, banners may be suppressed while foreground.
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }
}
