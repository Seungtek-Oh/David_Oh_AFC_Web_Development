import AppIntents
import SwiftData
import WidgetKit

/// Ticks a task off directly from the widget.
///
/// This runs **inside the widget extension's process**, which is why the
/// SwiftData store lives in the App Group: the intent opens the same database
/// the app uses, writes, then regenerates the snapshot and reloads the
/// timeline. No app launch, no round trip.
struct CompleteTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Complete Task"
    static var description = IntentDescription("Marks a Glance task as done.")

    /// Widget buttons must not bring the app forward.
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Task ID")
    var taskID: String

    init() {}

    init(taskID: UUID) {
        self.taskID = taskID.uuidString
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: taskID) else {
            return .result()
        }

        let context = ModelContext(SharedModelContainer.shared)
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.id == uuid }
        )

        guard let task = try context.fetch(descriptor).first else {
            return .result()
        }

        if task.isCompleted {
            task.reopen()
        } else {
            let closed = task.complete()
            if closed {
                NotificationScheduler.cancel(for: task.id)
            }
        }

        try context.save()
        SnapshotStore.rebuild(using: context)
        return .result()
    }
}

/// Pushes a task's due date and reminder out by a fixed interval, from the
/// widget's snooze button.
struct SnoozeTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Snooze Task"
    static var description = IntentDescription("Pushes a Glance task's reminder back.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Task ID")
    var taskID: String

    @Parameter(title: "Minutes", default: 60)
    var minutes: Int

    init() {}

    init(taskID: UUID, minutes: Int = 60) {
        self.taskID = taskID.uuidString
        self.minutes = minutes
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: taskID) else { return .result() }

        let context = ModelContext(SharedModelContainer.shared)
        let descriptor = FetchDescriptor<TaskItem>(predicate: #Predicate { $0.id == uuid })
        guard let task = try context.fetch(descriptor).first else { return .result() }

        let interval = TimeInterval(minutes * 60)
        // Snoozing something already overdue should schedule it relative to
        // *now*, not to the missed time — otherwise "+1 hour" is still in the past.
        let base = max(task.dueDate ?? .now, .now)
        task.dueDate = base.addingTimeInterval(interval)
        if task.reminderDate != nil {
            task.reminderDate = task.dueDate
        }

        try context.save()
        NotificationScheduler.reschedule(for: task)
        SnapshotStore.rebuild(using: context)
        return .result()
    }
}
