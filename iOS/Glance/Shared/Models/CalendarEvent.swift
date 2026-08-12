import SwiftUI

/// Which service an event came from. Every provider normalises into the same
/// `CalendarEvent`, so the rest of the app never branches on the source except
/// to draw a badge.
enum CalendarSource: String, Codable, CaseIterable, Identifiable, Sendable {
    case apple
    case google
    case microsoft

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .apple: "Apple Calendar"
        case .google: "Google Calendar"
        case .microsoft: "Outlook"
        }
    }

    var symbolName: String {
        switch self {
        case .apple: "calendar"
        case .google: "globe"
        case .microsoft: "envelope.fill"
        }
    }

    var tint: Color {
        switch self {
        case .apple: Color(red: 0.86, green: 0.24, blue: 0.24)
        case .google: Color(red: 0.26, green: 0.52, blue: 0.96)
        case .microsoft: Color(red: 0.00, green: 0.47, blue: 0.83)
        }
    }
}

/// A provider-agnostic calendar event. Value type, `Codable`, and safe to hand
/// straight to the widget snapshot.
struct CalendarEvent: Codable, Identifiable, Hashable, Sendable {
    /// `source.rawValue + ":" + providerEventID`, so IDs from two services can
    /// never collide in a merged agenda.
    var id: String
    var title: String
    var startDate: Date
    var endDate: Date
    var isAllDay: Bool
    var location: String?
    var calendarName: String
    var calendarColorHex: String?
    var source: CalendarSource
    var url: URL?

    init(
        providerEventID: String,
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool,
        location: String? = nil,
        calendarName: String,
        calendarColorHex: String? = nil,
        source: CalendarSource,
        url: URL? = nil
    ) {
        self.id = "\(source.rawValue):\(providerEventID)"
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.location = location
        self.calendarName = calendarName
        self.calendarColorHex = calendarColorHex
        self.source = source
        self.url = url
    }

    var isInProgress: Bool {
        let now = Date.now
        return startDate <= now && endDate > now
    }

    var duration: TimeInterval { endDate.timeIntervalSince(startDate) }
}
