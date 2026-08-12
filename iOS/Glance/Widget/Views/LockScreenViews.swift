import SwiftUI
import WidgetKit

// MARK: - accessoryInline
//
// The single line above the Lock Screen clock. One string, no colour, no
// custom fonts — the system renders it in its own style, so anything fancy is
// silently discarded. Only the very next thing is worth showing here.

struct InlineAgendaView: View {
    let entry: GlanceEntry

    var body: some View {
        if let next = upcoming.first {
            switch next {
            case .event(let event):
                Label("\(event.startDate.shortTime) \(event.title)", systemImage: "calendar")
            case .task(let task):
                Label(task.title, systemImage: task.isOverdue ? "exclamationmark.circle" : "checklist")
            }
        } else {
            Label("Nothing scheduled", systemImage: "checkmark.circle")
        }
    }

    private var upcoming: [AgendaEntry] {
        AgendaBuilder.upcoming(
            from: entry.configuration.filtered(entry.snapshot),
            after: entry.date,
            limit: 1,
            includeOverdue: entry.configuration.includeOverdue
        )
    }
}

// MARK: - accessoryCircular
//
// A ~72pt circle. Renders in `.accessoryCircular` vibrancy, so it is
// effectively monochrome: shape and weight carry the meaning, never hue.

struct CircularAgendaView: View {
    let entry: GlanceEntry

    var body: some View {
        let progress = AgendaBuilder.todayProgress(from: snapshot)

        Gauge(value: fraction(of: progress)) {
            Image(systemName: "checklist")
        } currentValueLabel: {
            Text("\(progress.completed)")
                .font(.system(.title3, design: .rounded, weight: .semibold))
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .widgetAccessibilityLabel(
            "\(progress.completed) of \(progress.total) tasks done today"
        )
    }

    private var snapshot: WidgetSnapshot {
        entry.configuration.filtered(entry.snapshot)
    }

    private func fraction(of progress: (completed: Int, total: Int)) -> Double {
        guard progress.total > 0 else { return 0 }
        return Double(progress.completed) / Double(progress.total)
    }
}

/// Countdown to the next event, for people whose day is meetings.
struct CircularNextEventView: View {
    let entry: GlanceEntry

    var body: some View {
        VStack(spacing: 0) {
            if let event = nextEvent {
                Image(systemName: "calendar")
                    .font(.caption2)
                Text(event.startDate, style: .timer)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            } else {
                Image(systemName: "calendar.badge.checkmark")
                    .font(.title3)
            }
        }
        .widgetAccessibilityLabel(
            nextEvent.map { "Next: \($0.title) at \($0.startDate.shortTime)" } ?? "No more events today"
        )
    }

    private var nextEvent: CalendarEvent? {
        entry.snapshot.events
            .filter { $0.startDate > entry.date }
            .min { $0.startDate < $1.startDate }
    }
}

// MARK: - accessoryRectangular
//
// The workhorse: roughly 160×72pt under the clock. Three lines is the honest
// maximum before text starts truncating on the smaller devices.

struct RectangularAgendaView: View {
    let entry: GlanceEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if entries.isEmpty {
                Label("All clear", systemImage: "checkmark.circle")
                    .font(.headline)
                Text("Nothing left today")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(entries.prefix(3)) { item in
                    row(for: item)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .widgetAccessibilityLabel(accessibilitySummary)
    }

    private var entries: [AgendaEntry] {
        AgendaBuilder.upcoming(
            from: entry.configuration.filtered(entry.snapshot),
            after: entry.date,
            limit: 3,
            includeOverdue: entry.configuration.includeOverdue
        )
    }

    @ViewBuilder
    private func row(for item: AgendaEntry) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol(for: item))
                .font(.system(size: 10, weight: .semibold))
                // `.widgetAccentable` opts this glyph into the tint the user
                // picked for their Lock Screen; the rest stays neutral.
                .widgetAccentable()

            Text(item.title)
                .font(.system(size: 13, weight: item.isHappeningNow ? .semibold : .regular))
                .lineLimit(1)

            Spacer(minLength: 2)

            Text(timeLabel(for: item))
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private func symbol(for item: AgendaEntry) -> String {
        switch item {
        case .event(let event): event.isInProgress ? "record.circle" : "calendar"
        case .task(let task):
            if task.isOverdue { return "exclamationmark.circle.fill" }
            return task.priority == .high ? "flag.fill" : "circle"
        }
    }

    private func timeLabel(for item: AgendaEntry) -> String {
        switch item {
        case .event(let event):
            return event.isAllDay ? "all day" : event.startDate.shortTime
        case .task(let task):
            guard let due = task.dueDate else { return "" }
            if task.isOverdue { return "late" }
            return due.isToday ? due.shortTime : due.agendaDayLabel
        }
    }

    private var accessibilitySummary: String {
        guard !entries.isEmpty else { return "Nothing scheduled" }
        return entries.prefix(3)
            .map { "\($0.title) \(timeLabel(for: $0))" }
            .joined(separator: ", ")
    }
}

extension View {
    /// Lock Screen widgets are read at a glance and by VoiceOver users who
    /// never see them at all; a single coherent label beats VoiceOver reading
    /// out every fragment.
    func widgetAccessibilityLabel(_ label: String) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(label))
    }
}
