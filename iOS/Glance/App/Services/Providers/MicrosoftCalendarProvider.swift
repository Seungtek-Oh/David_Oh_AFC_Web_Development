import Foundation

/// Outlook / Microsoft 365 calendars via Microsoft Graph.
///
/// Uses `/me/calendarView`, which — unlike `/me/events` — expands recurring
/// series into instances for the requested window, matching what the Google
/// provider does with `singleEvents=true`.
@MainActor
final class MicrosoftCalendarProvider: CalendarProvider {
    let source: CalendarSource = .microsoft

    private let oauth: OAuthClient
    private let configuration: OAuthConfiguration

    init() {
        let configuration = OAuthConfiguration.microsoft
        self.configuration = configuration
        self.oauth = OAuthClient(configuration: configuration, account: .microsoft)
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

        var components = URLComponents(string: "https://graph.microsoft.com/v1.0/me/calendarView")!
        components.queryItems = [
            URLQueryItem(name: "startDateTime", value: Self.graphFormatter.string(from: start)),
            URLQueryItem(name: "endDateTime", value: Self.graphFormatter.string(from: end)),
            URLQueryItem(name: "$select", value: "id,subject,start,end,isAllDay,location,webLink,isCancelled"),
            URLQueryItem(name: "$orderby", value: "start/dateTime"),
            URLQueryItem(name: "$top", value: "100")
        ]

        var results: [CalendarEvent] = []
        var nextURL: URL? = components.url
        var pagesRemaining = 5

        while let url = nextURL, pagesRemaining > 0 {
            let data = try await get(url, token: token)
            let decoded = try JSONDecoder().decode(CalendarViewResponse.self, from: data)

            for item in decoded.value where !(item.isCancelled ?? false) {
                guard let event = Self.makeEvent(from: item) else { continue }
                results.append(event)
            }

            nextURL = decoded.nextLink.flatMap(URL.init(string:))
            pagesRemaining -= 1
        }

        return results
    }

    // MARK: - Wire format

    private struct CalendarViewResponse: Decodable {
        struct Item: Decodable {
            struct GraphDateTime: Decodable {
                let dateTime: String
                let timeZone: String?
            }
            struct Location: Decodable {
                let displayName: String?
            }
            let id: String
            let subject: String?
            let start: GraphDateTime?
            let end: GraphDateTime?
            let isAllDay: Bool?
            let location: Location?
            let webLink: String?
            let isCancelled: Bool?
        }

        let value: [Item]
        let nextLink: String?

        enum CodingKeys: String, CodingKey {
            case value
            // Graph's paging key is `@odata.nextLink`, which is not a valid
            // Swift identifier.
            case nextLink = "@odata.nextLink"
        }
    }

    private static func makeEvent(from item: CalendarViewResponse.Item) -> CalendarEvent? {
        guard let start = parse(item.start), let end = parse(item.end) else { return nil }

        return CalendarEvent(
            providerEventID: item.id,
            title: item.subject ?? "(No title)",
            startDate: start,
            endDate: end,
            isAllDay: item.isAllDay ?? false,
            location: item.location?.displayName?.isEmpty == false ? item.location?.displayName : nil,
            calendarName: "Outlook",
            calendarColorHex: "0078D4",
            source: .microsoft,
            url: item.webLink.flatMap(URL.init(string:))
        )
    }

    /// Graph returns `2026-04-14T09:00:00.0000000` with the zone in a sibling
    /// field — by default UTC, since we do not send a `Prefer: outlook.timezone`
    /// header.
    private static func parse(_ value: CalendarViewResponse.Item.GraphDateTime?) -> Date? {
        guard let value else { return nil }

        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = value.timeZone.flatMap(TimeZone.init(identifier:)) ?? TimeZone(identifier: "UTC")

        for format in ["yyyy-MM-dd'T'HH:mm:ss.SSSSSSS", "yyyy-MM-dd'T'HH:mm:ss.SSS", "yyyy-MM-dd'T'HH:mm:ss"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: value.dateTime) {
                return date
            }
        }
        return nil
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
                .microsoft,
                status: status,
                body: String(data: data, encoding: .utf8) ?? ""
            )
        }
        return data
    }

    private static let graphFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()
}
