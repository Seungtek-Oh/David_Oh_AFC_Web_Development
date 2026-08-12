import Foundation
import SwiftData
import WidgetKit

/// Reads and writes the shared `WidgetSnapshot`, and rebuilds it from the
/// SwiftData store plus the most recent calendar sync.
enum SnapshotStore {
    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    // MARK: - Reading

    /// Called from the widget's timeline provider. Never throws: a widget that
    /// renders an empty state beats a widget that fails to render.
    static func load() -> WidgetSnapshot {
        guard let data = try? Data(contentsOf: AppGroup.snapshotURL),
              let snapshot = try? decoder.decode(WidgetSnapshot.self, from: data) else {
            return .empty
        }
        return snapshot
    }

    // MARK: - Writing

    static func write(_ snapshot: WidgetSnapshot) {
        do {
            let data = try encoder.encode(snapshot)
            // `.atomic` keeps the widget from ever reading a half-written file.
            try data.write(to: AppGroup.snapshotURL, options: .atomic)
        } catch {
            print("[Glance] Failed to write widget snapshot: \(error)")
        }
    }

    /// The cached events from the last successful calendar sync. Kept separate
    /// from the task rebuild so that toggling a checkbox does not require a
    /// network round trip to redraw the widget.
    private static var cachedEvents: [CalendarEvent] {
        get { load().events }
    }

    /// Rebuilds the snapshot from the store. Pass `events` after a calendar
    /// sync; omit it to reuse the events already on disk.
    ///
    /// Safe to call from either process.
    @discardableResult
    static func rebuild(
        using context: ModelContext,
        events: [CalendarEvent]? = nil,
        syncError: String? = nil,
        reloadWidgets: Bool = true
    ) -> WidgetSnapshot {
        let calendar = Calendar.current
        let horizon = calendar.date(byAdding: .day, value: 14, to: .now) ?? .now
        let startOfToday = calendar.startOfDay(for: .now)

        // Fetch sorted, then narrow in Swift. The set of live tasks is small
        // enough that this costs nothing, and it keeps the date arithmetic out
        // of `#Predicate`, where optional comparisons are awkward to express.
        let descriptor = FetchDescriptor<TaskItem>(
            sortBy: [
                SortDescriptor(\TaskItem.dueDate),
                SortDescriptor(\TaskItem.priorityRaw, order: .reverse),
                SortDescriptor(\TaskItem.sortIndex)
            ]
        )

        let tasks = (try? context.fetch(descriptor)) ?? []
        let snapshots = tasks
            .filter { task in
                // Completed tasks are only interesting if they were finished
                // today — that is what feeds the "3 of 5 done" progress ring.
                if task.isCompleted {
                    return (task.completedAt ?? .distantPast) >= startOfToday
                }
                // Undated tasks always travel with the snapshot; dated ones
                // only matter for the next two weeks.
                guard let due = task.dueDate else { return true }
                return due <= horizon
            }
            .prefix(60)
            .map { task in
                TaskSnapshot(
                    id: task.id,
                    title: task.title,
                    dueDate: task.dueDate,
                    isCompleted: task.isCompleted,
                    isFlagged: task.isFlagged,
                    priorityRaw: task.priorityRaw,
                    listName: task.list?.name,
                    listColorHex: task.list?.colorHex,
                    hasReminder: task.reminderDate != nil
                )
            }

        let snapshot = WidgetSnapshot(
            generatedAt: .now,
            tasks: Array(snapshots),
            events: events ?? cachedEvents,
            lastSyncError: syncError
        )

        write(snapshot)
        if reloadWidgets {
            WidgetCenter.shared.reloadAllTimelines()
        }
        return snapshot
    }
}
