import EventKit
import Foundation
import SwiftUI

/// Reads the calendars the phone already knows about through EventKit.
///
/// This is the highest-value provider and the one to reach for first: any
/// Google, Outlook, Exchange or iCloud account added under
/// **Settings → Apps → Calendar → Accounts** shows up here automatically, with
/// no OAuth, no client registration and no refresh tokens. The dedicated
/// Google and Microsoft providers exist for accounts you would rather not add
/// to the system, and for the richer per-calendar data Graph and the Calendar
/// API expose.
@MainActor
final class AppleCalendarProvider: CalendarProvider {
    let source: CalendarSource = .apple

    private let store = EKEventStore()

    /// Calendar identifiers the user has switched off in Settings. Empty means
    /// "every calendar".
    private var excludedCalendarIDs: Set<String> {
        get {
            let raw = AppGroup.defaults.stringArray(forKey: Self.excludedKey) ?? []
            return Set(raw)
        }
        set {
            AppGroup.defaults.set(Array(newValue), forKey: Self.excludedKey)
        }
    }

    private static let excludedKey = "apple.excludedCalendarIDs"

    var isConnected: Bool {
        EKEventStore.authorizationStatus(for: .event) == .fullAccess
    }

    func connect() async throws {
        let granted = try await store.requestFullAccessToEvents()
        guard granted else {
            throw CalendarProviderError.accessDenied(source)
        }
    }

    func disconnect() async {
        // EventKit permission is revoked in Settings, not by the app. The best
        // we can do is stop reading, which the coordinator handles by checking
        // `isEnabled` before calling us.
    }

    func events(from start: Date, to end: Date) async throws -> [CalendarEvent] {
        guard isConnected else { throw CalendarProviderError.accessDenied(source) }

        let excluded = excludedCalendarIDs
        let calendars = store.calendars(for: .event)
            .filter { !excluded.contains($0.calendarIdentifier) }

        guard !calendars.isEmpty else { return [] }

        let predicate = store.predicateForEvents(
            withStart: start,
            end: end,
            calendars: calendars
        )

        return store.events(matching: predicate).map { event in
            CalendarEvent(
                providerEventID: event.eventIdentifier ?? UUID().uuidString,
                title: event.title ?? "(No title)",
                startDate: event.startDate,
                endDate: event.endDate,
                isAllDay: event.isAllDay,
                location: event.location,
                calendarName: event.calendar.title,
                calendarColorHex: Self.hex(from: event.calendar.cgColor),
                source: .apple,
                url: event.url
            )
        }
    }

    // MARK: - Calendar selection

    /// One row in the Settings list of Apple calendars.
    struct CalendarOption: Identifiable, Hashable {
        let id: String
        let title: String
        let colorHex: String?
        let isEnabled: Bool
    }

    /// Every calendar EventKit can see, for the Settings toggles.
    func availableCalendars() -> [CalendarOption] {
        let excluded = excludedCalendarIDs
        return store.calendars(for: .event)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .map {
                CalendarOption(
                    id: $0.calendarIdentifier,
                    title: $0.title,
                    colorHex: Self.hex(from: $0.cgColor),
                    isEnabled: !excluded.contains($0.calendarIdentifier)
                )
            }
    }

    func setCalendar(_ identifier: String, enabled: Bool) {
        var excluded = excludedCalendarIDs
        if enabled {
            excluded.remove(identifier)
        } else {
            excluded.insert(identifier)
        }
        excludedCalendarIDs = excluded
    }

    private static func hex(from color: CGColor?) -> String? {
        guard let components = color?.components, components.count >= 3 else { return nil }
        let r = Int((components[0] * 255).rounded())
        let g = Int((components[1] * 255).rounded())
        let b = Int((components[2] * 255).rounded())
        return String(format: "%02X%02X%02X", r, g, b)
    }
}

enum CalendarProviderError: LocalizedError {
    case accessDenied(CalendarSource)
    case requestFailed(CalendarSource, status: Int, body: String)

    var errorDescription: String? {
        switch self {
        case .accessDenied(let source):
            "Glance does not have permission to read \(source.displayName)."
        case .requestFailed(let source, let status, let body):
            "\(source.displayName) returned HTTP \(status). \(body.prefix(200))"
        }
    }
}
