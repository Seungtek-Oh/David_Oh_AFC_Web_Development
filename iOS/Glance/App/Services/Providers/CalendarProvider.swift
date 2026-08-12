import Foundation

/// One calendar backend. Every provider normalises its own wire format into
/// `[CalendarEvent]`, so `CalendarSyncCoordinator` never has to know whether an
/// event came from EventKit, Google or Graph.
@MainActor
protocol CalendarProvider: AnyObject {
    var source: CalendarSource { get }

    /// `false` when the client ID placeholder has not been replaced — used to
    /// grey the row out in Settings instead of failing at sign-in time.
    var isConfigured: Bool { get }

    /// Whether the user has connected this account.
    var isConnected: Bool { get }

    /// Presents whatever consent UI the provider needs.
    func connect() async throws

    func disconnect() async

    /// Events overlapping the half-open range `start ..< end`.
    func events(from start: Date, to end: Date) async throws -> [CalendarEvent]
}

extension CalendarProvider {
    var isConfigured: Bool { true }
}
