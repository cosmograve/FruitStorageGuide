import Foundation
import UserNotifications

struct FruitReminderItem: Identifiable, Equatable {
    let id: UUID
    let name: String
    let stage: FruitRipeness
    let peakDate: Date
}

extension StoredFruit {
    var reminderItem: FruitReminderItem {
        FruitReminderItem(
            id: id,
            name: name,
            stage: stage,
            peakDate: selectedDate
        )
    }
}

enum FruitNotificationManager {
    static let notificationsEnabledKey = "fruit_notifications_enabled"

    private static let center = UNUserNotificationCenter.current()
    private static let calendar = Calendar.current
    private static let identifierPrefix = "fruit_peak_"

    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: notificationsEnabledKey)
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await withCheckedContinuation { continuation in
            center.getNotificationSettings { settings in
                continuation.resume(returning: settings.authorizationStatus)
            }
        }
    }

    static func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    static func refreshNotifications(for fruits: [FruitReminderItem]) async {
        let pendingIdentifiers = await pendingManagedIdentifiers()
        center.removePendingNotificationRequests(withIdentifiers: pendingIdentifiers)

        guard isEnabled else {
            return
        }

        let status = await authorizationStatus()
        guard status == .authorized || status == .provisional || status == .ephemeral else {
            return
        }

        for fruit in fruits {
            guard let request = makeRequest(for: fruit) else {
                continue
            }

            await add(request)
        }
    }

    private static func add(_ request: UNNotificationRequest) async {
        await withCheckedContinuation { continuation in
            center.add(request) { _ in
                continuation.resume()
            }
        }
    }

    private static func makeRequest(for fruit: FruitReminderItem) -> UNNotificationRequest? {
        guard fruit.stage == .firm else {
            return nil
        }

        guard let triggerDate = calendar.date(
            bySettingHour: 10,
            minute: 0,
            second: 0,
            of: fruit.peakDate
        ), triggerDate > .now else {
            return nil
        }

        let content = UNMutableNotificationContent()
        content.title = "\(fruit.name) is ready today"
        content.body = "Check your freezer and enjoy it at peak ripeness."
        content.sound = .default

        let dateComponents = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

        return UNNotificationRequest(
            identifier: identifier(for: fruit),
            content: content,
            trigger: trigger
        )
    }

    private static func pendingManagedIdentifiers() async -> [String] {
        await withCheckedContinuation { continuation in
            center.getPendingNotificationRequests { requests in
                continuation.resume(
                    returning: requests
                        .map(\.identifier)
                        .filter { $0.hasPrefix(identifierPrefix) }
                )
            }
        }
    }

    private static func identifier(for fruit: FruitReminderItem) -> String {
        "\(identifierPrefix)\(fruit.id.uuidString)"
    }
}
