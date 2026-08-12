import SwiftUI
import WidgetKit

@main
struct GlanceWidgetBundle: WidgetBundle {
    var body: some Widget {
        AgendaWidget()
        NextEventWidget()
        TaskProgressWidget()
    }
}

/// The main widget: the merged task + calendar agenda.
///
/// One `Widget` declaration covers the Lock Screen and the Home Screen by
/// switching on `widgetFamily`. Keeping them together means the Lock Screen and
/// Home Screen can never drift out of sync — they are the same widget, drawn
/// at different sizes.
struct AgendaWidget: Widget {
    private let kind = "GlanceAgendaWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: AgendaConfigurationIntent.self,
            provider: GlanceTimelineProvider()
        ) { entry in
            AgendaWidgetView(entry: entry)
                // Required on iOS 17+: the system, not the widget, owns the
                // background so it can adapt to the Lock Screen, StandBy and
                // tinted Home Screen modes.
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Agenda")
        .description("Your next tasks and calendar events, together.")
        .supportedFamilies([
            .accessoryInline,
            .accessoryCircular,
            .accessoryRectangular,
            .systemSmall,
            .systemMedium,
            .systemLarge
        ])
    }
}

private struct AgendaWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: GlanceEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            InlineAgendaView(entry: entry)
        case .accessoryCircular:
            CircularAgendaView(entry: entry)
        case .accessoryRectangular:
            RectangularAgendaView(entry: entry)
        default:
            HomeAgendaView(entry: entry)
        }
    }
}

/// Lock Screen circle that counts down to the next meeting.
struct NextEventWidget: Widget {
    private let kind = "GlanceNextEventWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: AgendaConfigurationIntent.self,
            provider: GlanceTimelineProvider()
        ) { entry in
            CircularNextEventView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Next Event")
        .description("A countdown to your next calendar event.")
        .supportedFamilies([.accessoryCircular, .accessoryInline])
    }
}

/// Lock Screen ring showing how much of today is done.
struct TaskProgressWidget: Widget {
    private let kind = "GlanceTaskProgressWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: AgendaConfigurationIntent.self,
            provider: GlanceTimelineProvider()
        ) { entry in
            CircularAgendaView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Today's Progress")
        .description("How many of today's tasks you have finished.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Previews

#Preview("Lock Screen · Rectangular", as: .accessoryRectangular) {
    AgendaWidget()
} timeline: {
    GlanceEntry.placeholder()
}

#Preview("Lock Screen · Circular", as: .accessoryCircular) {
    TaskProgressWidget()
} timeline: {
    GlanceEntry.placeholder()
}

#Preview("Home Screen · Medium", as: .systemMedium) {
    AgendaWidget()
} timeline: {
    GlanceEntry.placeholder()
}
