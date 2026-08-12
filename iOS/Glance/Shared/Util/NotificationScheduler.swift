import Foundation
import UserNotifications

/// Local notifications for task reminders.
///
/// Lives in `Shared` rather than the app target because the widget's App
/// Intents also need to cancel and reschedule reminders when you tick a task
/// off or snooze it from the Lock Screen.
enum NotificationScheduler {
    /// Prefix so Glance's requests never collide with anything else and can be
    /// bulk-removed.
    private static let prefix = "glance.task."

    static func identifier(for taskID: UUID) -> String {
        prefix + taskID.uuidString
    }

    // MARK: - Authorisation

    @discardableResult
    static func requestAuthorization() async -> Bool {
        do {
            // Time Sensitive delivery is not an authorization option — it comes
            // from `interruptionLevel` plus the
            // `com.apple.developer.usernotifications.time-sensitive`
            // entitlement, both set below and in Config/App.entitlements.
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("[Glance] Notification authorisation failed: \(error)")
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // MARK: - Scheduling

    /// Cancels any existing reminder for the task and schedules a new one if it
    /// still has a future reminder date and is not done.
    static func reschedule(for task: TaskItem) {
        let id = task.id
        let title = task.title
        let listName = task.list?.name
        let reminderDate = task.reminderDate
        let isCompleted = task.isCompleted
        let isHighPriority = task.priority == .high

        cancel(for: id)

        guard !isCompleted, let fireDate = reminderDate, fireDate > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = listName.map { "in \($0)" } ?? "Tap to open Glance"
        content.sound = .default
        // High-priority reminders break through Focus modes; everything else
        // stays polite.
        content.interruptionLevel = isHighPriority ? .timeSensitive : .active
        content.userInfo = ["taskID": id.uuidString]
        content.threadIdentifier = "glance.tasks"

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: identifier(for: id),
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[Glance] Failed to schedule reminder: \(error)")
            }
        }
    }

    static func cancel(for taskID: UUID) {
        let id = identifier(for: taskID)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.removeDeliveredNotifications(withIdentifiers: [id])
    }

    /// Drops every Glance reminder — used when the user turns reminders off.
    static func cancelAll() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
