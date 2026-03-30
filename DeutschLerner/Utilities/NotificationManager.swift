import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()
    private let identifierPrefix = "flashcard-reminder-"

    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("[LexiLingo] Notification permission error: \(error)")
            return false
        }
    }

    func checkPermissionStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func scheduleReminders(enabled: Bool, time: Date, frequency: ReminderFrequency) {
        // Always clear existing reminders first
        center.removePendingNotificationRequests(withIdentifiers:
            (0..<64).map { "\(identifierPrefix)\($0)" }
        )

        guard enabled else { return }

        let calendar = Calendar.current
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)

        let content = UNMutableNotificationContent()
        content.title = "LexiLingo"
        content.body = "Time to review your flashcards!"
        content.sound = .default

        switch frequency {
        case .everyDay:
            // Single repeating daily trigger
            var dateComponents = DateComponents()
            dateComponents.hour = timeComponents.hour
            dateComponents.minute = timeComponents.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "\(identifierPrefix)0",
                content: content,
                trigger: trigger
            )
            center.add(request)

        case .weekly:
            // Single repeating weekly trigger
            var dateComponents = DateComponents()
            dateComponents.hour = timeComponents.hour
            dateComponents.minute = timeComponents.minute
            dateComponents.weekday = calendar.component(.weekday, from: .now)
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "\(identifierPrefix)0",
                content: content,
                trigger: trigger
            )
            center.add(request)

        case .every2Days, .every3Days:
            // Schedule individual notifications for the next 30 occurrences
            let interval = frequency.dayInterval
            var baseDate = calendar.date(
                bySettingHour: timeComponents.hour ?? 9,
                minute: timeComponents.minute ?? 0,
                second: 0,
                of: .now
            ) ?? .now

            // If today's time has passed, start from tomorrow
            if baseDate <= .now {
                baseDate = calendar.date(byAdding: .day, value: 1, to: baseDate) ?? baseDate
            }

            for i in 0..<30 {
                guard let fireDate = calendar.date(byAdding: .day, value: i * interval, to: baseDate) else { continue }
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(identifierPrefix)\(i)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }
}
