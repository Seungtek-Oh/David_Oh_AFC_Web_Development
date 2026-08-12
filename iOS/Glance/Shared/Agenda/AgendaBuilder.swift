import Foundation

/// Turns a `WidgetSnapshot` into the ordered views the UI and the widgets both
/// need. Pure functions over value types — no I/O, no SwiftData — so the same
/// code runs in the app, in the widget extension, and in tests.
enum AgendaBuilder {

    /// Everything scheduled for `date`, in the order it happens.
    ///
    /// Ordering rules, in priority order:
    ///   1. All-day events first — they are context for the whole day.
    ///   2. Then by time.
    ///   3. Ties broken by higher-priority task first, then title, so the list
    ///      is stable across rebuilds and the widget does not shuffle rows.
    static func entries(
        for date: Date,
        from snapshot: WidgetSnapshot,
        includeCompleted: Bool = false,
        calendar: Calendar = .current
    ) -> [AgendaEntry] {
        let taskEntries = snapshot.tasks
            .filter { task in
                guard includeCompleted || !task.isCompleted else { return false }
                guard let due = task.dueDate else { return false }
                return calendar.isDate(due, inSameDayAs: date)
            }
            .map(AgendaEntry.task)

        let eventEntries = snapshot.events
            .filter { event in
                // An event counts for the day if it overlaps it at all, which
                // matters for multi-day trips and overnight shifts.
                overlaps(event: event, day: date, calendar: calendar)
            }
            .map(AgendaEntry.event)

        return sorted(taskEntries + eventEntries)
    }

    /// Overdue tasks, oldest first. Surfaced separately because burying them in
    /// yesterday's section is how to-dos get missed.
    static func overdueTasks(from snapshot: WidgetSnapshot) -> [AgendaEntry] {
        snapshot.tasks
            .filter(\.isOverdue)
            .sorted { ($0.dueDate ?? .distantPast) < ($1.dueDate ?? .distantPast) }
            .map(AgendaEntry.task)
    }

    /// Open tasks with no due date.
    static func unscheduledTasks(from snapshot: WidgetSnapshot) -> [AgendaEntry] {
        snapshot.tasks
            .filter { !$0.isCompleted && $0.dueDate == nil }
            .sorted { $0.priorityRaw > $1.priorityRaw }
            .map(AgendaEntry.task)
    }

    /// The next `limit` things coming up from `reference` onward, ignoring day
    /// boundaries. This is what the compact Lock Screen widgets show: at 11pm
    /// you want tomorrow's 8am meeting, not "nothing left today".
    static func upcoming(
        from snapshot: WidgetSnapshot,
        after reference: Date = .now,
        limit: Int = 4,
        includeOverdue: Bool = true
    ) -> [AgendaEntry] {
        var result: [AgendaEntry] = []

        if includeOverdue {
            // Most recent overdue items first — they are the freshest misses.
            result += overdueTasks(from: snapshot).reversed()
        }

        let future = sorted(
            snapshot.tasks
                .filter { task in
                    guard !task.isCompleted, let due = task.dueDate else { return false }
                    return due >= reference
                }
                .map(AgendaEntry.task)
            + snapshot.events
                .filter { $0.endDate > reference }
                .map(AgendaEntry.event)
        )

        result += future
        return Array(result.prefix(limit))
    }

    /// Groups the snapshot into consecutive day sections, starting today.
    static func days(
        from snapshot: WidgetSnapshot,
        spanning dayCount: Int = 7,
        startingAt start: Date = .now,
        includeCompleted: Bool = false,
        calendar: Calendar = .current
    ) -> [AgendaDay] {
        let first = calendar.startOfDay(for: start)
        return (0..<dayCount).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: first) else { return nil }
            let entries = entries(
                for: date,
                from: snapshot,
                includeCompleted: includeCompleted,
                calendar: calendar
            )
            guard !entries.isEmpty else { return nil }
            return AgendaDay(date: date, entries: entries)
        }
    }

    /// Completed-today count over total-for-today, for progress rings.
    static func todayProgress(
        from snapshot: WidgetSnapshot,
        calendar: Calendar = .current
    ) -> (completed: Int, total: Int) {
        let todayTasks = snapshot.tasks.filter { task in
            guard let due = task.dueDate else { return false }
            return calendar.isDateInToday(due)
        }
        let completed = todayTasks.filter(\.isCompleted).count
        return (completed, todayTasks.count)
    }

    // MARK: - Helpers

    private static func overlaps(event: CalendarEvent, day: Date, calendar: Calendar) -> Bool {
        let dayStart = calendar.startOfDay(for: day)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return false }
        return event.startDate < dayEnd && event.endDate > dayStart
    }

    private static func sorted(_ entries: [AgendaEntry]) -> [AgendaEntry] {
        entries.sorted { lhs, rhs in
            if lhs.isAllDay != rhs.isAllDay { return lhs.isAllDay }
            if lhs.sortDate != rhs.sortDate { return lhs.sortDate < rhs.sortDate }
            if case .task(let l) = lhs, case .task(let r) = rhs, l.priorityRaw != r.priorityRaw {
                return l.priorityRaw > r.priorityRaw
            }
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}
