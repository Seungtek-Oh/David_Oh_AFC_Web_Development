import Foundation

/// One row in the merged timeline: either a task or a calendar event.
///
/// The whole point of the app is that these two things share a single sorted
/// list, so the Lock Screen can say "next up: Design review, then submit
/// assignment 4" without the user thinking about which app owns what.
enum AgendaEntry: Identifiable, Hashable, Sendable {
    case task(TaskSnapshot)
    case event(CalendarEvent)

    var id: String {
        switch self {
        case .task(let task): "task:\(task.id.uuidString)"
        case .event(let event): "event:\(event.id)"
        }
    }

    var title: String {
        switch self {
        case .task(let task): task.title
        case .event(let event): event.title
        }
    }

    /// The moment used for sorting. Undated tasks sort to the end of the day.
    var sortDate: Date {
        switch self {
        case .task(let task): task.dueDate ?? .distantFuture
        case .event(let event): event.startDate
        }
    }

    var isAllDay: Bool {
        if case .event(let event) = self { return event.isAllDay }
        return false
    }

    var isCompleted: Bool {
        if case .task(let task) = self { return task.isCompleted }
        return false
    }

    var isOverdue: Bool {
        if case .task(let task) = self { return task.isOverdue }
        return false
    }

    /// `true` while an event is happening right now — used to highlight the
    /// current row on the Lock Screen.
    var isHappeningNow: Bool {
        if case .event(let event) = self { return event.isInProgress }
        return false
    }
}

/// A day's worth of entries, ready to render as a section.
struct AgendaDay: Identifiable, Hashable, Sendable {
    var date: Date
    var entries: [AgendaEntry]

    var id: Date { date }

    var isToday: Bool { Calendar.current.isDateInToday(date) }
}
