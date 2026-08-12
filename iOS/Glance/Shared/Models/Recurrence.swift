import Foundation

/// How a task repeats after it is completed. Deliberately small: the four
/// intervals cover the overwhelming majority of personal to-dos, and each one
/// maps cleanly onto a single `Calendar` component so the next due date is a
/// one-line calculation.
enum Recurrence: Int, Codable, CaseIterable, Identifiable, Sendable {
    case never = 0
    case daily = 1
    case weekdays = 2
    case weekly = 3
    case monthly = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .never: "Never"
        case .daily: "Every day"
        case .weekdays: "Every weekday"
        case .weekly: "Every week"
        case .monthly: "Every month"
        }
    }

    /// The due date of the occurrence that follows `date`, or `nil` when the
    /// task does not repeat.
    func nextDate(after date: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .never:
            return nil
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: date)
        case .weekdays:
            var candidate = date
            repeat {
                guard let next = calendar.date(byAdding: .day, value: 1, to: candidate) else { return nil }
                candidate = next
            } while calendar.isDateInWeekend(candidate)
            return candidate
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date)
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date)
        }
    }
}
