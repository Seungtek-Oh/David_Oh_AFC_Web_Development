import Foundation
import SwiftData

/// A single to-do. Lives in the App Group store so the widget extension's
/// App Intents can toggle completion without launching the app.
@Model
final class TaskItem {
    /// Stable identity used by widgets, notifications and App Intents.
    /// (`persistentModelID` is not stable across store migrations, so we keep
    /// our own UUID.)
    @Attribute(.unique) var id: UUID

    var title: String
    var notes: String
    var dueDate: Date?
    var reminderDate: Date?
    var isCompleted: Bool
    var completedAt: Date?
    var createdAt: Date
    var sortIndex: Int
    var isFlagged: Bool

    /// Backing storage for `priority` / `recurrence`. SwiftData handles raw
    /// integers more predictably than enums during lightweight migration.
    var priorityRaw: Int
    var recurrenceRaw: Int

    var list: TaskList?

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        reminderDate: Date? = nil,
        priority: Priority = .none,
        recurrence: Recurrence = .never,
        isFlagged: Bool = false,
        list: TaskList? = nil,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.reminderDate = reminderDate
        self.isCompleted = false
        self.completedAt = nil
        self.createdAt = .now
        self.sortIndex = sortIndex
        self.isFlagged = isFlagged
        self.priorityRaw = priority.rawValue
        self.recurrenceRaw = recurrence.rawValue
        self.list = list
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .none }
        set { priorityRaw = newValue.rawValue }
    }

    var recurrence: Recurrence {
        get { Recurrence(rawValue: recurrenceRaw) ?? .never }
        set { recurrenceRaw = newValue.rawValue }
    }

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < .now
    }

    /// Marks the task done. Repeating tasks roll their dates forward and stay
    /// open instead, which is what "every weekday" is supposed to mean.
    ///
    /// - Returns: `true` when the task is now closed, `false` when it rolled
    ///   forward to its next occurrence.
    @discardableResult
    func complete(on date: Date = .now) -> Bool {
        guard let due = dueDate,
              let nextDue = recurrence.nextDate(after: due) else {
            isCompleted = true
            completedAt = date
            return true
        }

        // Shift the reminder by the same amount so it keeps its offset.
        if let reminder = reminderDate {
            let offset = reminder.timeIntervalSince(due)
            reminderDate = nextDue.addingTimeInterval(offset)
        }
        dueDate = nextDue
        return false
    }

    func reopen() {
        isCompleted = false
        completedAt = nil
    }
}
