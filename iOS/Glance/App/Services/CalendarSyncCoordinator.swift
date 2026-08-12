import Foundation
import SwiftData
import SwiftUI

/// Owns every calendar provider, merges their events, and writes the result
/// into the widget snapshot.
///
/// One partial failure must not blank the Lock Screen, so each provider is
/// fetched independently: successful sources are kept, failures are recorded
/// and surfaced in Settings.
@MainActor
@Observable
final class CalendarSyncCoordinator {
    let apple = AppleCalendarProvider()
    let google = GoogleCalendarProvider()
    let microsoft = MicrosoftCalendarProvider()

    private(set) var isSyncing = false
    private(set) var lastSyncDate: Date?
    private(set) var lastError: String?
    private(set) var events: [CalendarEvent] = []

    /// How far ahead to pull. Two weeks keeps the payload small while covering
    /// every widget family and the in-app agenda.
    private let horizonDays = 14

    var providers: [any CalendarProvider] { [apple, google, microsoft] }

    // MARK: - Per-source enablement

    func isEnabled(_ source: CalendarSource) -> Bool {
        // Default on, so connecting an account is enough to see it.
        AppGroup.defaults.object(forKey: Self.enabledKey(source)) as? Bool ?? true
    }

    func setEnabled(_ enabled: Bool, for source: CalendarSource) {
        AppGroup.defaults.set(enabled, forKey: Self.enabledKey(source))
    }

    private static func enabledKey(_ source: CalendarSource) -> String {
        "calendar.enabled.\(source.rawValue)"
    }

    // MARK: - Sync

    /// Pulls from every connected, enabled provider and rebuilds the snapshot.
    ///
    /// - Parameter context: the SwiftData context used to re-read tasks. Pass
    ///   the app's main context from the UI, or a fresh one from a background
    ///   refresh task.
    func sync(context: ModelContext) async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        let start = Calendar.current.startOfDay(for: .now)
        let end = Calendar.current.date(byAdding: .day, value: horizonDays, to: start) ?? start

        var collected: [CalendarEvent] = []
        var failures: [String] = []

        for provider in providers {
            guard provider.isConnected, isEnabled(provider.source) else { continue }
            do {
                collected += try await provider.events(from: start, to: end)
            } catch {
                failures.append("\(provider.source.displayName): \(error.localizedDescription)")
            }
        }

        events = deduplicated(collected).sorted { $0.startDate < $1.startDate }
        lastSyncDate = .now
        lastError = failures.isEmpty ? nil : failures.joined(separator: "\n")

        SnapshotStore.rebuild(using: context, events: events, syncError: lastError)
    }

    /// Rebuilds the widget snapshot from tasks alone, reusing cached events.
    /// Called after every local edit — cheap, no network.
    func refreshSnapshot(context: ModelContext) {
        SnapshotStore.rebuild(using: context, syncError: lastError)
    }

    // MARK: - Connecting

    func connect(_ source: CalendarSource, context: ModelContext) async throws {
        guard let provider = providers.first(where: { $0.source == source }) else { return }
        try await provider.connect()
        setEnabled(true, for: source)
        await sync(context: context)
    }

    func disconnect(_ source: CalendarSource, context: ModelContext) async {
        guard let provider = providers.first(where: { $0.source == source }) else { return }
        await provider.disconnect()
        await sync(context: context)
    }

    // MARK: - Deduplication

    /// The same meeting often lands twice: once from EventKit (because the
    /// Google account is also added to iOS) and once from the direct provider.
    /// Identical title + start + end is treated as one event, and the direct
    /// provider wins because it carries better calendar metadata.
    private func deduplicated(_ events: [CalendarEvent]) -> [CalendarEvent] {
        struct Key: Hashable {
            let title: String
            let start: Date
            let end: Date
        }

        var byKey: [Key: CalendarEvent] = [:]

        for event in events {
            let key = Key(
                title: event.title.lowercased().trimmingCharacters(in: .whitespaces),
                start: event.startDate,
                end: event.endDate
            )
            guard let existing = byKey[key] else {
                byKey[key] = event
                continue
            }
            if existing.source == .apple && event.source != .apple {
                byKey[key] = event
            }
        }

        return Array(byKey.values)
    }
}
