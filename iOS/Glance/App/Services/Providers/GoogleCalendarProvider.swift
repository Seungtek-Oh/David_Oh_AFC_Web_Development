import Foundation

/// Google Calendar over the v3 REST API.
///
/// Fetches the calendar list once per sync, then pulls events per calendar with
/// `singleEvents=true` so recurring series arrive already expanded into
/// individual instances — we do not want to reimplement RRULE.
@MainActor
final class GoogleCalendarProvider: CalendarProvider {
    let source: CalendarSource = .google

    private let oauth: OAuthClient
    private let configuration: OAuthConfiguration

    init() {
        let configuration = OAuthConfiguration.google
        self.configuration = configuration
        self.oauth = OAuthClient(configuration: configuration, account: .google)
    }

    var isConfigured: Bool { configuration.isConfigured }
    var isConnected: Bool { oauth.isSignedIn }

    func connect() async throws {
        try await oauth.signIn()
    }

    func disconnect() async {
        oauth.signOut()
    }

    func events(from start: Date, to end: Date) async throws -> [CalendarEvent] {
        let token = try await oauth.validAccessToken()
        let calendars = try await calendarList(token: token)

        var all: [CalendarEvent] = []
        for calendar in calendars {
            // Sequential rather than a task group: the requests are small, a
            // typical account has a handful of calendars, and Google rate-limits
            // per user — a burst of parallel requests is the thing most likely
            // to earn a 429 on a background refresh.
            all += try await events(in: calendar, from: start, to: end, token: token)
        }
        return all
    }

    // MARK: - Calendar list

    private struct CalendarListResponse: Decodable {
        struct Item: Decodable {
            let id: String
            let summary: String?
            let backgroundColor: String?
            let selected: Bool?
            let primary: Bool?
        }
        let items: [Item]
    }

    private struct GoogleCalendar {
        let id: String
        let name: String
        let colorHex: String?
    }

    private func calendarList(token: String) async throws -> [GoogleCalendar] {
        let url = URL(string: "https://www.googleapis.com/calendar/v3/users/me/calendarList")!
        let data = try await get(url, token: token)
        let decoded = try JSONDecoder().decode(CalendarListResponse.self, from: data)

        return decoded.items
            // Respect the checkbox state the user already set in Google
            // Calendar; `selected` is absent for the primary calendar.
            .filter { $0.selected ?? ($0.primary ?? false) }
            .map {
                GoogleCalendar(
                    id: $0.id,
                    name: $0.summary ?? "Calendar",
                    colorHex: $0.backgroundColor?.replacingOccurrences(of: "#", with: "")
                )
            }
    }

    // MARK: - Events

    private struct EventsResponse: Decodable {
        struct Item: Decodable {
            struct Timestamp: Decodable {
                let date: String?
                let dateTime: String?
            }
            let id: String
            let status: String?
            let summary: String?
            let location: String?
            let start: Timestamp?
            let end: Timestamp?
            let htmlLink: String?
        }
        let items: [Item]
        let nextPageToken: String?
    }

    private func events(
        in calendar: GoogleCalendar,
        from start: Date,
        to end: Date,
        token: String
    ) async throws -> [CalendarEvent] {
        var results: [CalendarEvent] = []
        var pageToken: String?
        // Hard page cap: a runaway calendar should not spin forever on a
        // background refresh budget.
        var pagesRemaining = 5

        repeat {
            guard let encodedID = calendar.id.addingPercentEncoding(
                withAllowedCharacters: .urlPathAllowed
            ) else { break }

            var components = URLComponents(
                string: "https://www.googleapis.com/calendar/v3/calendars/\(encodedID)/events"
            )!
            var query = [
                URLQueryItem(name: "timeMin", value: Self.rfc3339.string(from: start)),
                URLQueryItem(name: "timeMax", value: Self.rfc3339.string(from: end)),
                URLQueryItem(name: "singleEvents", value: "true"),
                URLQueryItem(name: "orderBy", value: "startTime"),
                URLQueryItem(name: "maxResults", value: "100")
            ]
            if let pageToken {
                query.append(URLQueryItem(name: "pageToken", value: pageToken))
            }
            components.queryItems = query

            let data = try await get(components.url!, token: token)
            let decoded = try JSONDecoder().decode(EventsResponse.self, from: data)

            for item in decoded.items where item.status != "cancelled" {
                guard let event = Self.makeEvent(from: item, calendar: calendar) else { continue }
                results.append(event)
            }

            pageToken = decoded.nextPageToken
            pagesRemaining -= 1
        } while pageToken != nil && pagesRemaining > 0

        return results
    }

    private static func makeEvent(
        from item: EventsResponse.Item,
        calendar: GoogleCalendar
    ) -> CalendarEvent? {
        // Google sends `date` for all-day events and `dateTime` for timed ones.
        let isAllDay = item.start?.dateTime == nil

        guard let start = parse(item.start, allDay: isAllDay),
              let end = parse(item.end, allDay: isAllDay) else {
            return nil
        }

        return CalendarEvent(
            providerEventID: item.id,
            title: item.summary ?? "(No title)",
            startDate: start,
            endDate: end,
            isAllDay: isAllDay,
            location: item.location,
            calendarName: calendar.name,
            calendarColorHex: calendar.colorHex,
            source: .google,
            url: item.htmlLink.flatMap(URL.init(string:))
        )
    }

    private static func parse(_ timestamp: EventsResponse.Item.Timestamp?, allDay: Bool) -> Date? {
        guard let timestamp else { return nil }
        if allDay, let date = timestamp.date {
            return dayOnly.date(from: date)
        }
        guard let dateTime = timestamp.dateTime else { return nil }
        return rfc3339.date(from: dateTime) ?? rfc3339NoFraction.date(from: dateTime)
    }

    // MARK: - HTTP

    private func get(_ url: URL, token: String) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw CalendarProviderError.requestFailed(
                .google,
                status: status,
                body: String(data: data, encoding: .utf8) ?? ""
            )
        }
        return data
    }

    // MARK: - Formatters

    private static let rfc3339: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let rfc3339NoFraction: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    /// All-day dates arrive as `2026-04-14` with no zone; they are meant to be
    /// read in the user's local calendar.
    private static let dayOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter
    }()
}
