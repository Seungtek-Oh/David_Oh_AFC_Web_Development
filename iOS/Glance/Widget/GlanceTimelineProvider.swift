import WidgetKit
import SwiftUI

/// One timeline entry: the snapshot, rendered as of `date`.
struct GlanceEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
    let configuration: AgendaConfigurationIntent

    static func placeholder(_ configuration: AgendaConfigurationIntent = AgendaConfigurationIntent()) -> GlanceEntry {
        GlanceEntry(date: .now, snapshot: .placeholder, configuration: configuration)
    }
}

/// Builds the widget timeline from the shared snapshot.
///
/// The interesting decision here is *when* to refresh. A fixed 15-minute
/// cadence wastes the system's refresh budget overnight and is still too slow
/// at 8:59 for a 9:00 meeting. Instead the provider generates entries at the
/// exact moments the display would change — each event's start and end, each
/// task's due time — and asks for a reload after that. Between those moments
/// nothing needs redrawing, so nothing is spent.
struct GlanceTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> GlanceEntry {
        .placeholder()
    }

    func snapshot(for configuration: AgendaConfigurationIntent, in context: Context) async -> GlanceEntry {
        // The widget gallery preview gets sample data; the real Lock Screen
        // gets real data.
        if context.isPreview {
            return .placeholder(configuration)
        }
        return GlanceEntry(date: .now, snapshot: SnapshotStore.load(), configuration: configuration)
    }

    func timeline(for configuration: AgendaConfigurationIntent, in context: Context) async -> Timeline<GlanceEntry> {
        let snapshot = SnapshotStore.load()
        let now = Date.now

        var dates = interestingDates(in: snapshot, after: now)
        // Always start with "right now" so the widget reflects the current state
        // the instant it reloads.
        dates.insert(now, at: 0)

        let entries = dates.map { date in
            GlanceEntry(date: date, snapshot: snapshot, configuration: configuration)
        }

        // Reload after the last entry, or in an hour if the day is empty. The
        // system treats this as a hint, not a promise.
        let reload = dates.last.map { $0.addingTimeInterval(60) }
            ?? now.addingTimeInterval(3600)

        return Timeline(entries: entries, policy: .after(reload))
    }

    /// The moments in the next 24 hours where the rendering actually changes.
    private func interestingDates(in snapshot: WidgetSnapshot, after now: Date) -> [Date] {
        let horizon = now.addingTimeInterval(24 * 3600)

        var dates: Set<Date> = []
        for event in snapshot.events {
            if event.startDate > now && event.startDate < horizon { dates.insert(event.startDate) }
            if event.endDate > now && event.endDate < horizon { dates.insert(event.endDate) }
        }
        for task in snapshot.tasks {
            guard let due = task.dueDate, due > now, due < horizon else { continue }
            dates.insert(due)
        }

        // WidgetKit caps how many entries it will hold; staying well under that
        // avoids silent truncation of the tail.
        return Array(dates.sorted().prefix(40))
    }
}
