import Foundation

/// A flattened task, stripped of SwiftData relationships so it can be encoded
/// into the widget snapshot.
struct TaskSnapshot: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var title: String
    var dueDate: Date?
    var isCompleted: Bool
    var isFlagged: Bool
    var priorityRaw: Int
    var listName: String?
    var listColorHex: String?
    var hasReminder: Bool

    var priority: Priority { Priority(rawValue: priorityRaw) ?? .none }

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < .now
    }
}

/// Everything the widget needs to render, in one file.
///
/// The widget process deliberately does *not* query SwiftData to draw its
/// timeline: reads happen on a tight time budget, the extension gets a small
/// memory allowance, and a schema change would otherwise be able to break the
/// Lock Screen. Writing a plain JSON document on every change keeps the widget
/// cheap and decoupled. (Writes still go through SwiftData — see
/// `CompleteTaskIntent`.)
struct WidgetSnapshot: Codable, Sendable {
    var generatedAt: Date
    var tasks: [TaskSnapshot]
    var events: [CalendarEvent]
    /// Set when a sync failed, so the widget can show a subtle staleness hint.
    var lastSyncError: String?

    static let empty = WidgetSnapshot(generatedAt: .distantPast, tasks: [], events: [], lastSyncError: nil)

    /// Sample data for the widget gallery and SwiftUI previews.
    static var placeholder: WidgetSnapshot {
        let calendar = Calendar.current
        let now = Date.now
        func at(_ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
        }

        return WidgetSnapshot(
            generatedAt: now,
            tasks: [
                TaskSnapshot(
                    id: UUID(), title: "Submit assignment 4", dueDate: at(17),
                    isCompleted: false, isFlagged: true, priorityRaw: Priority.high.rawValue,
                    listName: "School", listColorHex: "3FA796", hasReminder: true
                ),
                TaskSnapshot(
                    id: UUID(), title: "Book dentist", dueDate: at(19, 30),
                    isCompleted: false, isFlagged: false, priorityRaw: Priority.low.rawValue,
                    listName: "Personal", listColorHex: "5A6FD9", hasReminder: false
                )
            ],
            events: [
                CalendarEvent(
                    providerEventID: "sample-1", title: "Design review",
                    startDate: at(10), endDate: at(11), isAllDay: false,
                    location: "Room 2A", calendarName: "Work", source: .microsoft
                ),
                CalendarEvent(
                    providerEventID: "sample-2", title: "Lunch with Sam",
                    startDate: at(12, 30), endDate: at(13, 30), isAllDay: false,
                    location: nil, calendarName: "Personal", source: .google
                )
            ],
            lastSyncError: nil
        )
    }
}
